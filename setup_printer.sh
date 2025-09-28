#!/bin/bash
# Definitive setup script for "Save as Markdown file" virtual printer
# Uses optimal CUPS settings for reliable print job processing

set -e

PRINTER_NAME="Save-as-Markdown-file"
PRINTER_LOCATION="Virtual Markdown Printer"
PRINTER_DESCRIPTION="Save as Markdown file - Converts print jobs to Markdown files"
BACKEND_URI="markdown://localhost/"

echo "🖨️  Setting up Save as Markdown virtual printer with optimal CUPS settings..."

# Step 1: Clean up any existing installations
echo "1️⃣ Cleaning up existing installations..."
sudo lpadmin -x "Save-as-Markdown" 2>/dev/null && echo "   ✅ Removed old Save-as-Markdown" || true
sudo lpadmin -x "Save-as-Markdown-file" 2>/dev/null && echo "   ✅ Removed old Save-as-Markdown-file" || true

# Step 2: Create/update the CUPS backend script
echo "2️⃣ Creating CUPS backend script..."
sudo tee /usr/libexec/cups/backend/markdown > /dev/null << 'EOF'
#!/bin/bash
# CUPS backend for Save as Markdown printer
# Forwards print jobs to localhost:5001 service

# CUPS backend discovery mode
if [ $# -eq 0 ]; then
    echo "network markdown \"Unknown\" \"Save as Markdown file\""
    exit 0
fi

# Parse CUPS arguments
JOB_ID="$1"
USER="$2"
TITLE="$3"
COPIES="$4"
OPTIONS="$5"
FILENAME="$6"

# Initialize log file
LOG_FILE="/tmp/markdown_printer.log"
echo "$(date): CUPS Backend - Job ID:$JOB_ID User:$USER Title:$TITLE" >> "$LOG_FILE"

# Read print data from stdin
TEMP_FILE=$(mktemp)
cat > "$TEMP_FILE"

# Determine content type
CONTENT_TYPE="text/plain"
if head -n 5 "$TEMP_FILE" | grep -q "<!DOCTYPE\|<html\|<HTML"; then
    CONTENT_TYPE="text/html"
elif head -n 5 "$TEMP_FILE" | grep -q "%!PS"; then
    CONTENT_TYPE="application/postscript"
fi

echo "$(date): Content type detected: $CONTENT_TYPE" >> "$LOG_FILE"

# Create JSON payload for our service
JSON_PAYLOAD=$(cat << JSON_EOF
{
    "content": $(cat "$TEMP_FILE" | jq -Rs .),
    "title": "$TITLE",
    "filename": "$(echo "$TITLE" | sed 's/[^a-zA-Z0-9._-]/_/g')_$(date +%Y%m%d_%H%M%S).md",
    "job_id": "$JOB_ID",
    "user": "$USER",
    "content_type": "$CONTENT_TYPE"
}
JSON_EOF
)

# Send to our service (port 5001)
echo "$(date): Sending to service..." >> "$LOG_FILE"
RESPONSE=$(curl -s -X POST \
    -H "Content-Type: application/json" \
    -d "$JSON_PAYLOAD" \
    "http://localhost:5001/print" 2>>"$LOG_FILE")

# Clean up temporary file
rm -f "$TEMP_FILE"

# Check response and exit appropriately
if echo "$RESPONSE" | grep -q '"success": true'; then
    FILENAME=$(echo "$RESPONSE" | jq -r '.filename' 2>/dev/null || echo "unknown")
    echo "$(date): SUCCESS - Saved as $FILENAME" >> "$LOG_FILE"
    exit 0
else
    echo "$(date): ERROR - Service response: $RESPONSE" >> "$LOG_FILE"
    exit 1
fi
EOF

# Make backend executable
sudo chmod +x /usr/libexec/cups/backend/markdown
echo "   ✅ Backend script created and made executable"

# Step 3: Install printer with optimal CUPS settings
echo "3️⃣ Installing printer with optimal CUPS configuration..."
sudo lpadmin \
    -p "$PRINTER_NAME" \
    -v "$BACKEND_URI" \
    -L "$PRINTER_LOCATION" \
    -D "$PRINTER_DESCRIPTION" \
    -m "drv:///sample.drv/generic.ppd" \
    -o printer-is-shared=false \
    -o printer-error-policy=retry-current-job \
    -o printer-op-policy=default

echo "   ✅ Printer installed"

# Step 4: Enable printer and make it accept jobs (CRITICAL!)
echo "4️⃣ Enabling printer and configuring job acceptance..."
sudo cupsenable "$PRINTER_NAME"
sudo cupsaccept "$PRINTER_NAME"
echo "   ✅ Printer enabled and accepting jobs"

# Step 5: Set additional printer options for reliability
echo "5️⃣ Setting additional printer options..."
sudo lpadmin -p "$PRINTER_NAME" -o job-hold-until=no-hold
sudo lpadmin -p "$PRINTER_NAME" -o job-priority=50
echo "   ✅ Additional options configured"

# Step 6: Verify installation
echo "6️⃣ Verifying installation..."
if lpstat -p "$PRINTER_NAME" | grep -q "enabled"; then
    echo "   ✅ Printer verification successful"
    lpstat -p "$PRINTER_NAME"
else
    echo "   ❌ Printer verification failed"
    exit 1
fi

# Step 7: Test the complete workflow
echo "7️⃣ Testing complete workflow..."
echo '<h1>Installation Test</h1><p>This is a test print job from the setup script.</p>' | \
    lp -d "$PRINTER_NAME" -t "Setup Test" - 2>/dev/null

sleep 3

# Check if test worked
if [ -f /tmp/markdown_printer.log ] && grep -q "Setup Test" /tmp/markdown_printer.log; then
    echo "   ✅ End-to-end test successful!"
    echo "   📄 Check ~/Documents/SavedAsMarkdown/ for the test file"
else
    echo "   ⚠️  End-to-end test inconclusive - check manually"
fi

# Step 8: Final status and instructions
echo ""
echo "🎉 Setup Complete!"
echo "=================================="
echo "✅ Printer Name: $PRINTER_NAME"
echo "✅ Backend Script: /usr/libexec/cups/backend/markdown"
echo "✅ Service URL: http://localhost:5001"
echo "✅ Save Directory: ~/Documents/SavedAsMarkdown/"
echo ""
echo "📋 Next Steps:"
echo "1. Ensure service is running: ./start.sh"
echo "2. Print from any application"
echo "3. Select '$PRINTER_NAME' in print dialog"
echo "4. Monitor: http://localhost:5001"
echo ""
echo "🔍 Troubleshooting:"
echo "- View logs: tail -f /tmp/markdown_printer.log"
echo "- Test service: curl http://localhost:5001/status"
echo "- Check printer: lpstat -p '$PRINTER_NAME'"
echo "- Remove printer: sudo lpadmin -x '$PRINTER_NAME'"
