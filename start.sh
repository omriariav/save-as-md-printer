#!/bin/bash
# Startup script for Save as Markdown Printer with virtual environment

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="$SCRIPT_DIR/venv"

echo "🚀 Save as Markdown Printer - Starting up..."
echo "=" * 50

# Check if virtual environment exists
if [ ! -d "$VENV_DIR" ]; then
    echo "📦 Creating virtual environment..."
    python3 -m venv "$VENV_DIR"
fi

# Activate virtual environment
echo "🔧 Activating virtual environment..."
source "$VENV_DIR/bin/activate"

# Check if dependencies are installed
echo "📋 Checking dependencies..."
if ! python -c "import flask, html2text, bs4" 2>/dev/null; then
    echo "📦 Installing dependencies..."
    pip install -r requirements.txt
fi

# Create save directory
SAVE_DIR="$HOME/Documents/SavedAsMarkdown"
mkdir -p "$SAVE_DIR"

# Check printer setup
PRINTER_SETUP=false
if lpstat -p "Save-as-Markdown-file" &>/dev/null; then
    PRINTER_SETUP=true
fi

echo "✅ Dependencies: OK"
echo "🖨️  Virtual Printer: $([ "$PRINTER_SETUP" = true ] && echo "✅ OK" || echo "⚠️  Not set up")"
echo "📁 Save Directory: $SAVE_DIR"
echo ""

if [ "$PRINTER_SETUP" = false ]; then
    echo "💡 To complete setup:"
    echo "   1. Run: ./setup_printer.sh (requires sudo)"
    echo "   2. Print from any app using 'Save-as-Markdown-file' printer"
    echo ""
fi

echo "🌐 Starting web service..."
echo "   • Web Interface: http://localhost:5001"
echo "   • API Endpoint: http://localhost:5001/print"
echo ""
echo "Press Ctrl+C to stop the service"
echo ""

# Start the Flask server
python print_server.py
