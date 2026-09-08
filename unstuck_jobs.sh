#!/bin/bash
# Fix stuck print jobs immediately

echo "🚨 FIXING STUCK PRINT JOBS"
echo "=========================="

echo "📋 Current stuck jobs:"
lpstat -o

echo ""
echo "1️⃣ Clearing all stuck jobs..."
sudo cancel -a "Save-as-Markdown-file"

echo "2️⃣ Enabling printer to accept jobs..."
sudo cupsenable "Save-as-Markdown-file"
sudo cupsaccept "Save-as-Markdown-file"

echo "3️⃣ Setting proper job handling..."
sudo lpadmin -p "Save-as-Markdown-file" -o job-hold-until=no-hold
sudo lpadmin -p "Save-as-Markdown-file" -o printer-error-policy=retry-current-job

echo ""
echo "✅ FIXED! Queue cleared and printer enabled"
echo ""
echo "📋 Queue status now:"
lpstat -o

echo ""
echo "🎯 NOW TRY PRINTING FROM EDGE AGAIN!"
echo "   The jobs should process immediately"
