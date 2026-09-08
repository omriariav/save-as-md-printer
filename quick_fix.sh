#!/bin/bash
# Quick fix for printer not processing jobs from applications

echo "🔧 Quick Fix: Enabling printer job processing..."

# Enable the printer and make it accept jobs
sudo cupsenable "Save-as-Markdown-file"
sudo cupsaccept "Save-as-Markdown-file"

# Set additional options that might be missing
sudo lpadmin -p "Save-as-Markdown-file" -o job-hold-until=no-hold
sudo lpadmin -p "Save-as-Markdown-file" -o printer-error-policy=retry-current-job

echo "✅ Printer configuration updated"

# Test immediately
echo "🧪 Testing with a print job..."
echo '<h1>Quick Fix Test</h1><p>Testing after enabling printer properly.</p>' | lp -d "Save-as-Markdown-file" -t "Quick Fix Test" -

sleep 3

# Check if it worked
if grep -q "Quick Fix Test" /tmp/markdown_printer.log 2>/dev/null; then
    echo "✅ SUCCESS! Printer is now working"
    echo "📋 Try printing from Edge again"
else
    echo "⚠️  Still not working - need full reinstall"
    echo "📋 Run: sudo ./setup_printer.sh"
fi

echo ""
echo "📊 Current status:"
lpstat -p "Save-as-Markdown-file"
