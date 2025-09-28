#!/usr/bin/env python3
"""
Save as Markdown Printer Service
A localhost service that receives print jobs and converts them to Markdown files.
"""

import os
import json
import uuid
import datetime
from pathlib import Path
from flask import Flask, request, jsonify, render_template_string, send_file, redirect
import html2text
from bs4 import BeautifulSoup
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = Flask(__name__)

# Configuration
SAVE_DIRECTORY = Path.home() / "Documents" / "SavedAsMarkdown"
SAVE_DIRECTORY.mkdir(exist_ok=True)

# HTML to Markdown converter configuration
h = html2text.HTML2Text()
h.ignore_links = False
h.ignore_images = False
h.ignore_emphasis = False
h.body_width = 0  # Don't wrap lines
h.unicode_snob = True
h.escape_snob = True

def clean_html_content(html_content):
    """Clean and prepare HTML content for conversion."""
    if not html_content:
        return ""
    
    # Parse with BeautifulSoup to clean up
    soup = BeautifulSoup(html_content, 'html.parser')
    
    # Remove script and style elements
    for script in soup(["script", "style"]):
        script.decompose()
    
    # Get text and clean it up
    return str(soup)

def convert_to_markdown(content, content_type="text/html"):
    """Convert various content types to Markdown."""
    try:
        if content_type == "text/html" or "html" in content_type.lower():
            # HTML content
            cleaned_html = clean_html_content(content)
            markdown = h.handle(cleaned_html)
            return markdown.strip()
        
        elif content_type == "text/plain":
            # Plain text - just return as is with proper formatting
            return f"```\n{content}\n```"
        
        elif "postscript" in content_type.lower() or content_type == "application/postscript":
            # PostScript content - extract text portions
            # This is a simplified approach - for full PS parsing, we'd need ghostscript
            lines = content.split('\n')
            text_lines = []
            for line in lines:
                if line.strip().startswith('(') and line.strip().endswith(')'):
                    # Extract text from PostScript strings
                    text = line.strip()[1:-1]
                    text_lines.append(text)
            
            if text_lines:
                return '\n'.join(text_lines)
            else:
                return f"```postscript\n{content}\n```"
        
        else:
            # Unknown content type - wrap in code block
            return f"```\n{content}\n```"
    
    except Exception as e:
        logger.error(f"Error converting content: {e}")
        return f"```\nError converting content: {e}\n\n{content}\n```"

@app.route('/')
def index():
    """Main page showing saved files and printer status."""
    saved_files = []
    if SAVE_DIRECTORY.exists():
        for file_path in SAVE_DIRECTORY.glob("*.md"):
            stat = file_path.stat()
            saved_files.append({
                'name': file_path.name,
                'size': stat.st_size,
                'modified': datetime.datetime.fromtimestamp(stat.st_mtime).strftime('%Y-%m-%d %H:%M:%S'),
                'path': str(file_path)
            })
    
    saved_files.sort(key=lambda x: x['modified'], reverse=True)
    
    return render_template_string("""
<!DOCTYPE html>
<html>
<head>
    <title>Save as Markdown Printer</title>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style>
        body { 
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            max-width: 1200px; margin: 0 auto; padding: 20px;
            background: #f5f5f5;
        }
        .header { 
            background: white; padding: 30px; border-radius: 10px; 
            box-shadow: 0 2px 10px rgba(0,0,0,0.1); margin-bottom: 30px;
        }
        .status { 
            display: inline-block; padding: 8px 16px; border-radius: 20px;
            background: #28a745; color: white; font-weight: 500;
        }
        .files-section {
            background: white; padding: 30px; border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .file-item { 
            display: flex; justify-content: space-between; align-items: center;
            padding: 15px; border-bottom: 1px solid #eee;
            transition: background 0.2s;
        }
        .file-item:hover { background: #f8f9fa; }
        .file-item:last-child { border-bottom: none; }
        .file-name { font-weight: 500; color: #333; }
        .file-meta { color: #666; font-size: 0.9em; }
        .file-actions { display: flex; gap: 10px; }
        .btn { 
            padding: 6px 12px; border-radius: 6px; text-decoration: none;
            font-size: 0.9em; font-weight: 500; transition: all 0.2s;
        }
        .btn-primary { background: #007bff; color: white; }
        .btn-primary:hover { background: #0056b3; }
        .btn-danger { background: #dc3545; color: white; }
        .btn-danger:hover { background: #c82333; }
        .empty-state { 
            text-align: center; padding: 60px 20px; color: #666;
        }
        .instructions {
            background: #e3f2fd; padding: 20px; border-radius: 8px;
            margin-top: 20px; border-left: 4px solid #2196f3;
        }
        h1 { margin: 0 0 10px 0; color: #333; }
        h2 { color: #333; margin-bottom: 20px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>📄 Save as Markdown Printer</h1>
        <span class="status">🟢 Service Running on localhost:5001</span>
        
        <div class="instructions">
            <h3>How to use:</h3>
            <ol>
                <li><strong>Print from any application</strong> and select "Save-as-Markdown-file" printer</li>
                <li><strong>Or send HTTP POST</strong> to <code>http://localhost:5001/print</code></li>
                <li><strong>Files are saved</strong> to <code>{{ save_dir }}</code></li>
            </ol>
        </div>
    </div>

    <div class="files-section">
        <h2>Saved Markdown Files ({{ files|length }})</h2>
        
        {% if files %}
            {% for file in files %}
            <div class="file-item">
                <div>
                    <div class="file-name">{{ file.name }}</div>
                    <div class="file-meta">{{ file.size }} bytes • {{ file.modified }}</div>
                </div>
                <div class="file-actions">
                    <a href="/download/{{ file.name }}" class="btn btn-primary">Download</a>
                    <a href="/delete/{{ file.name }}" class="btn btn-danger" 
                       onclick="return confirm('Delete {{ file.name }}?')">Delete</a>
                </div>
            </div>
            {% endfor %}
        {% else %}
            <div class="empty-state">
                <h3>No files saved yet</h3>
                <p>Print something using the "Save as Markdown" printer to get started!</p>
            </div>
        {% endif %}
    </div>

    <script>
        // Auto-refresh every 30 seconds to show new files
        setTimeout(() => location.reload(), 30000);
    </script>
</body>
</html>
    """, files=saved_files, save_dir=str(SAVE_DIRECTORY))

@app.route('/print', methods=['POST'])
def handle_print_job():
    """Handle incoming print jobs and convert to Markdown."""
    try:
        # Get content from request
        content_type = request.content_type or 'text/plain'
        
        if request.is_json:
            data = request.get_json()
            content = data.get('content', '')
            filename = data.get('filename', f'print_{uuid.uuid4().hex[:8]}.md')
            title = data.get('title', 'Printed Document')
        else:
            content = request.get_data(as_text=True)
            filename = f'print_{datetime.datetime.now().strftime("%Y%m%d_%H%M%S")}.md'
            title = f'Printed Document - {datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")}'
        
        if not content:
            return jsonify({'error': 'No content provided'}), 400
        
        # Convert to Markdown
        markdown_content = convert_to_markdown(content, content_type)
        
        # Add metadata header
        full_content = f"""# {title}

**Printed:** {datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')}  
**Source:** {content_type}

---

{markdown_content}
"""
        
        # Save to file
        file_path = SAVE_DIRECTORY / filename
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(full_content)
        
        logger.info(f"Saved print job to {file_path}")
        
        return jsonify({
            'success': True,
            'filename': filename,
            'path': str(file_path),
            'size': len(full_content)
        })
    
    except Exception as e:
        logger.error(f"Error handling print job: {e}")
        return jsonify({'error': str(e)}), 500

@app.route('/download/<filename>')
def download_file(filename):
    """Download a saved Markdown file."""
    file_path = SAVE_DIRECTORY / filename
    if file_path.exists() and file_path.suffix == '.md':
        return send_file(file_path, as_attachment=True)
    else:
        return "File not found", 404

@app.route('/delete/<filename>')
def delete_file(filename):
    """Delete a saved Markdown file."""
    file_path = SAVE_DIRECTORY / filename
    if file_path.exists() and file_path.suffix == '.md':
        file_path.unlink()
        logger.info(f"Deleted file: {file_path}")
    return redirect('/')

@app.route('/status')
def status():
    """API endpoint for service status."""
    return jsonify({
        'status': 'running',
        'save_directory': str(SAVE_DIRECTORY),
        'files_count': len(list(SAVE_DIRECTORY.glob("*.md")))
    })

if __name__ == '__main__':
    print(f"🚀 Starting Save as Markdown Printer Service")
    print(f"📁 Files will be saved to: {SAVE_DIRECTORY}")
    print(f"🌐 Web interface: http://localhost:5001")
    print(f"📡 Print endpoint: http://localhost:5001/print")
    
    app.run(host='0.0.0.0', port=5001, debug=True)
