# Save as Markdown Printer 📄➡️📝

A virtual printer service that converts any printable content to Markdown files. Print from any application on macOS and get clean, formatted Markdown output!

## ✨ Features

- 🖨️ **Virtual Printer**: Appears as "Save-as-Markdown-file" in your printer list
- 🌐 **Web Interface**: Manage saved files at `http://localhost:5001`
- 📝 **Smart Conversion**: Converts HTML, PostScript, and plain text to Markdown
- 📁 **Auto-Organization**: Files saved to `~/Documents/SavedAsMarkdown/`
- 🎯 **Universal**: Works with any application that can print
- 🚀 **Fast**: Localhost service for instant conversion

## 🚀 Quick Start

### 1. Start the Service (auto-creates venv)
```bash
./start.sh
```

Or manually with virtual environment:
```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python print_server.py
```

### 2. Set Up Virtual Printer (requires admin)
```bash
sudo ./setup_printer.sh
```

### 3. Print Something!
- Open any application (Safari, Chrome, Word, etc.)
- Print (⌘+P) and select "Save-as-Markdown"
- Check `http://localhost:5001` to see your saved files

## 📋 How It Works

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Any App       │    │  Virtual Printer │    │  Print Server   │
│   (Safari,      │───▶│  "Save-as-       │───▶│  localhost:5001 │
│    Word, etc.)  │    │   Markdown"      │    │                 │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                                                         │
                                                         ▼
                                               ┌─────────────────┐
                                               │  Markdown File  │
                                               │  ~/Documents/   │
                                               │  SavedAsMarkdown│
                                               └─────────────────┘
```

## 🛠️ Architecture

- **Flask Web Server**: Receives print jobs and serves management UI
- **CUPS Backend**: Custom printer backend that forwards jobs to Flask
- **HTML2Text**: Converts HTML content to clean Markdown
- **BeautifulSoup**: Cleans and parses HTML content
- **File Management**: Organized storage with metadata

## 📖 Usage Examples

### Print a Web Page
1. Open Safari/Chrome
2. Navigate to any webpage
3. Press ⌘+P → Select "Save-as-Markdown-file"
4. Get clean Markdown with proper formatting!

### Print an Email
1. Open Mail app
2. Select an email → Print
3. Choose "Save-as-Markdown-file"
4. Email content saved as readable Markdown

### Print a Document
1. Open Pages, Word, or any document
2. Print → "Save-as-Markdown-file"
3. Document converted to Markdown format

## 🌐 Web Interface

Visit `http://localhost:5001` to:
- 📋 View all saved Markdown files
- ⬇️ Download files
- 🗑️ Delete unwanted files
- 📊 See file statistics
- ✅ Check service status

## 🔧 API Usage

Send content directly via HTTP:

```bash
# Send HTML content
curl -X POST http://localhost:5001/print \
  -H "Content-Type: application/json" \
  -d '{
    "content": "<h1>Hello World</h1><p>This is a test.</p>",
    "title": "My Document",
    "filename": "test.md"
  }'

# Send plain text
curl -X POST http://localhost:5001/print \
  -H "Content-Type: text/plain" \
  -d "This is plain text content"
```

## 📁 File Organization

Files are saved to `~/Documents/SavedAsMarkdown/` with:
- 📅 Timestamp in filename
- 📋 Metadata header (print date, source type)
- 🏷️ Clean, readable Markdown content

Example output:
```markdown
# My Document

**Printed:** 2025-09-28 14:30:15  
**Source:** text/html

---

# Hello World

This is a test paragraph with **bold** and *italic* text.

- List item 1
- List item 2
```

## 🔍 Troubleshooting

### Service Won't Start
```bash
# Check if port 5000 is available
lsof -i :5001

# Check Python dependencies
python3 -c "import flask, html2text, bs4; print('Dependencies OK')"
```

### Printer Not Appearing
```bash
# Check if printer is installed
lpstat -p "Save-as-Markdown-file"

# Check CUPS backend
ls -la /usr/libexec/cups/backend/markdown

# View printer logs
tail -f /tmp/markdown_printer.log
```

### Print Jobs Not Converting
```bash
# Test service directly
curl http://localhost:5001/status

# Check service logs
python3 print_server.py  # Run in foreground to see logs
```

## 🗑️ Uninstall

```bash
# Remove virtual printer
sudo ./remove_printer.sh

# Remove files (optional)
rm -rf ~/Documents/SavedAsMarkdown/
```

## 🔒 Security Notes

- Service runs on localhost only (not accessible from network)
- No authentication required (local use only)
- Files saved to user's Documents folder
- CUPS backend runs with printer user privileges

## 🤝 Contributing

This is a focused tool for converting print jobs to Markdown. Feel free to:
- Report bugs or issues
- Suggest improvements
- Add support for additional content types
- Improve the conversion quality

## 📄 License

MIT License - Use freely for personal and commercial projects.

---

**Made with ❤️ for developers who love Markdown**