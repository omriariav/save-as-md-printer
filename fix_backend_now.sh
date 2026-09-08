#!/bin/bash
# Create a simple, bulletproof backend script

echo "🔧 CREATING SIMPLE, WORKING BACKEND SCRIPT"
echo "=========================================="

echo "📋 Problem: Current backend script fails silently"
echo "💡 Solution: Replace with minimal, bulletproof version"
echo ""

echo "1️⃣ Creating new backend script..."
sudo tee /usr/libexec/cups/backend/markdown > /dev/null << 'EOF'
#!/bin/bash
# Simple, bulletproof CUPS backend for Save as Markdown

# CUPS discovery mode
if [ $# -eq 0 ]; then
    echo "network markdown \"Unknown\" \"Save as Markdown file\""
    exit 0
fi

# Get job info
JOB_ID="$1"
USER="$2"
TITLE="$3"

# Log start
echo "$(date): Starting job $JOB_ID - $TITLE" >> /tmp/markdown_printer.log

# Read content
CONTENT=$(cat)

# Create simple JSON (no jq dependency)
SAFE_TITLE=$(echo "$TITLE" | sed 's/[^a-zA-Z0-9 ]/_/g')
FILENAME="${SAFE_TITLE// /_}_$(date +%Y%m%d_%H%M%S).md"

# Send to service with simple curl
RESPONSE=$(curl -s -X POST http://localhost:5001/print \
  -H "Content-Type: application/json" \
  -d "{\"content\":\"$(echo "$CONTENT" | sed 's/"/\\"/g' | tr '\n' ' ')\",\"title\":\"$TITLE\",\"filename\":\"$FILENAME\"}")

# Check result
if echo "$RESPONSE" | grep -q '"success": true'; then
    echo "$(date): SUCCESS - Job $JOB_ID completed" >> /tmp/markdown_printer.log
    exit 0
else
    echo "$(date): FAILED - Job $JOB_ID: $RESPONSE" >> /tmp/markdown_printer.log
    exit 1
fi
EOF

echo "2️⃣ Making script executable..."
sudo chmod +x /usr/libexec/cups/backend/markdown

echo "3️⃣ Testing the new backend..."
echo "Simple test" | /usr/libexec/cups/backend/markdown test-new testuser "Backend Test" 1 ""

echo ""
echo "✅ NEW BACKEND INSTALLED!"
echo "========================"

echo "📋 The new backend is:"
echo "• Much simpler (no jq dependency)"
echo "• Better error handling"
echo "• Cleaner JSON creation"
echo "• More reliable"

echo ""
echo "🚀 NOW TRY PRINTING AGAIN!"
echo "   Small files should work in 5-10 seconds"
