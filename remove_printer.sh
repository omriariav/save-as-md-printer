#!/bin/bash
# Remove the "Save as Markdown" virtual printer

PRINTER_NAME="Save-as-Markdown-file"
BACKEND_SCRIPT="/usr/libexec/cups/backend/markdown"

echo "🗑️  Removing Save as Markdown virtual printer..."

# Remove the printer
if lpstat -p "$PRINTER_NAME" &>/dev/null; then
    sudo lpadmin -x "$PRINTER_NAME"
    echo "✅ Removed printer '$PRINTER_NAME'"
else
    echo "ℹ️  Printer '$PRINTER_NAME' not found"
fi

# Remove the backend script
if [ -f "$BACKEND_SCRIPT" ]; then
    sudo rm -f "$BACKEND_SCRIPT"
    echo "✅ Removed backend script"
else
    echo "ℹ️  Backend script not found"
fi

# Clean up log file
if [ -f "/tmp/markdown_printer.log" ]; then
    rm -f "/tmp/markdown_printer.log"
    echo "✅ Cleaned up log file"
fi

echo "🎉 Cleanup complete!"
