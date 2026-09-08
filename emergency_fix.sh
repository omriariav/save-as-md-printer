#!/bin/bash
# Emergency fix - enable printer job processing immediately

echo "🚨 EMERGENCY FIX: Enabling printer job processing..."

# Enable the printer and make it accept jobs
sudo cupsenable "Save-as-Markdown-file"
sudo cupsaccept "Save-as-Markdown-file"

# Set critical options
sudo lpadmin -p "Save-as-Markdown-file" -o job-hold-until=no-hold
sudo lpadmin -p "Save-as-Markdown-file" -o printer-error-policy=retry-current-job

echo "✅ Printer enabled - jobs should start processing NOW"

# Show immediate status
echo ""
echo "📊 Queue status:"
lpstat -o

echo ""
echo "📋 Printer status:"
lpstat -p "Save-as-Markdown-file"

echo ""
echo "🎯 Your Edge print jobs should process within 30 seconds!"
echo "📁 Check: ~/Documents/SavedAsMarkdown/"
echo "🌐 Or visit: http://localhost:5001"
