#!/bin/bash
# Reset the locked-up printer completely

echo "🔄 RESETTING LOCKED PRINTER"
echo "==========================="

echo "📋 Problem: Printer shows 'In use' but jobs are stuck"
echo "💡 Solution: Complete printer reset"
echo ""

echo "1️⃣ Stopping CUPS to unlock the printer..."
sudo launchctl stop org.cups.cupsd

echo "2️⃣ Clearing all stuck jobs..."
sudo cancel -a "Save-as-Markdown-file" 2>/dev/null || true

echo "3️⃣ Restarting CUPS..."
sudo launchctl start org.cups.cupsd

echo "4️⃣ Waiting for CUPS to initialize..."
sleep 3

echo "5️⃣ Re-enabling the printer..."
sudo cupsenable "Save-as-Markdown-file"
sudo cupsaccept "Save-as-Markdown-file"

echo "6️⃣ Setting proper job handling..."
sudo lpadmin -p "Save-as-Markdown-file" -o job-hold-until=no-hold
sudo lpadmin -p "Save-as-Markdown-file" -o printer-error-policy=retry-current-job

echo ""
echo "✅ PRINTER RESET COMPLETE!"
echo "=========================="

echo "📋 Printer status:"
lpstat -p "Save-as-Markdown-file"

echo ""
echo "📋 Queue status:"
lpstat -o

echo ""
echo "🎯 The printer should now show 'idle' instead of 'in use'"
echo "🚀 TRY PRINTING FROM EDGE NOW - it should work immediately!"
