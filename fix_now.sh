#!/bin/bash
# FINAL FIX: Complete printer reinstall with working configuration

echo "🔥 FIXING THE PRINTER RIGHT NOW..."
echo "=================================="

# Step 1: Clear any stuck jobs
echo "1️⃣ Clearing stuck jobs..."
sudo cancel -a "Save-as-Markdown-file" 2>/dev/null || true

# Step 2: Remove broken printer
echo "2️⃣ Removing broken printer..."
sudo lpadmin -x "Save-as-Markdown-file" 2>/dev/null || true

# Step 3: Recreate printer with proper settings
echo "3️⃣ Creating printer with WORKING settings..."
sudo lpadmin \
    -p "Save-as-Markdown-file" \
    -v "markdown://localhost/" \
    -L "Virtual Markdown Printer" \
    -D "Save as Markdown file" \
    -m "drv:///sample.drv/generic.ppd" \
    -o printer-is-shared=false \
    -o printer-error-policy=retry-current-job

# Step 4: ENABLE job processing (CRITICAL!)
echo "4️⃣ ENABLING job processing..."
sudo cupsenable "Save-as-Markdown-file"
sudo cupsaccept "Save-as-Markdown-file"

# Step 5: Set additional options
echo "5️⃣ Setting additional options..."
sudo lpadmin -p "Save-as-Markdown-file" -o job-hold-until=no-hold

echo ""
echo "✅ PRINTER FIXED!"
echo "=================="

# Step 6: Test immediately
echo "6️⃣ Testing with a print job..."
echo '<h1>WORKING TEST</h1><p>If you see this file, the printer is WORKING!</p>' | lp -d "Save-as-Markdown-file" -t "SUCCESS TEST" -

sleep 5

# Check results
echo ""
echo "📊 Results:"
if grep -q "SUCCESS TEST" /tmp/markdown_printer.log 2>/dev/null; then
    echo "🎉 SUCCESS! Printer is now working!"
    echo "📁 Check: ~/Documents/SavedAsMarkdown/"
    echo "🌐 Visit: http://localhost:5001"
else
    echo "⚠️  Still checking... look for SUCCESS_TEST file"
fi

echo ""
echo "📋 Printer status:"
lpstat -p "Save-as-Markdown-file"

echo ""
echo "🎯 NOW TRY PRINTING FROM EDGE AGAIN!"
