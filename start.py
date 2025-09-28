#!/usr/bin/env python3
"""
Startup script for Save as Markdown Printer
Checks dependencies and starts the service with proper error handling.
"""

import sys
import subprocess
import importlib
import os
from pathlib import Path

def check_dependencies():
    """Check if all required Python packages are installed."""
    required_packages = [
        'flask',
        'markdownify', 
        'beautifulsoup4',
        'lxml',
        'html2text',
        'watchdog',
        'requests'
    ]
    
    missing = []
    for package in required_packages:
        try:
            importlib.import_module(package.replace('-', '_'))
        except ImportError:
            missing.append(package)
    
    return missing

def install_dependencies():
    """Install missing dependencies."""
    print("📦 Installing dependencies...")
    try:
        subprocess.check_call([sys.executable, '-m', 'pip', 'install', '-r', 'requirements.txt'])
        return True
    except subprocess.CalledProcessError as e:
        print(f"❌ Failed to install dependencies: {e}")
        return False

def check_printer_setup():
    """Check if the virtual printer is set up."""
    try:
        result = subprocess.run(['lpstat', '-p', 'Save-as-Markdown'], 
                              capture_output=True, text=True)
        return result.returncode == 0
    except FileNotFoundError:
        print("⚠️  CUPS not available (lpstat command not found)")
        return False

def main():
    print("🚀 Save as Markdown Printer - Starting up...")
    print("=" * 50)
    
    # Check Python version
    if sys.version_info < (3, 7):
        print("❌ Python 3.7 or higher is required")
        sys.exit(1)
    
    # Check dependencies
    missing = check_dependencies()
    if missing:
        print(f"📦 Missing packages: {', '.join(missing)}")
        if input("Install automatically? (y/N): ").lower().startswith('y'):
            if not install_dependencies():
                sys.exit(1)
        else:
            print("Please install dependencies manually:")
            print("pip install -r requirements.txt")
            sys.exit(1)
    
    # Check printer setup
    printer_setup = check_printer_setup()
    if not printer_setup:
        print("🖨️  Virtual printer not detected")
        print("To set up the printer, run: ./setup_printer.sh")
        print("(This requires admin privileges)")
        print()
    
    # Create save directory
    save_dir = Path.home() / "Documents" / "SavedAsMarkdown"
    save_dir.mkdir(exist_ok=True)
    
    print(f"✅ Dependencies: OK")
    print(f"🖨️  Virtual Printer: {'✅ OK' if printer_setup else '⚠️  Not set up'}")
    print(f"📁 Save Directory: {save_dir}")
    print()
    print("🌐 Starting web service...")
    print("   • Web Interface: http://localhost:5000")
    print("   • API Endpoint: http://localhost:5000/print")
    print()
    
    if not printer_setup:
        print("💡 To complete setup:")
        print("   1. Run: ./setup_printer.sh (requires sudo)")
        print("   2. Print from any app using 'Save-as-Markdown' printer")
        print()
    
    # Start the Flask server
    try:
        from print_server import app
        app.run(host='0.0.0.0', port=5000, debug=False)
    except KeyboardInterrupt:
        print("\n👋 Service stopped")
    except Exception as e:
        print(f"❌ Error starting service: {e}")
        sys.exit(1)

if __name__ == '__main__':
    main()
