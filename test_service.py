#!/usr/bin/env python3
"""
Test script for the Save as Markdown Printer service
"""

import requests
import json
import time
import sys

def test_service():
    """Test the print service with sample content."""
    base_url = "http://localhost:5001"
    
    print("🧪 Testing Save as Markdown Printer Service")
    print("=" * 50)
    
    # Test 1: Check service status
    print("1️⃣ Testing service status...")
    try:
        response = requests.get(f"{base_url}/status", timeout=5)
        if response.status_code == 200:
            print("✅ Service is running")
            status = response.json()
            print(f"   📁 Save directory: {status['save_directory']}")
            print(f"   📄 Files count: {status['files_count']}")
        else:
            print(f"❌ Service returned status {response.status_code}")
            return False
    except requests.exceptions.ConnectionError:
        print("❌ Service is not running. Start it with: ./start.sh")
        return False
    except Exception as e:
        print(f"❌ Error connecting to service: {e}")
        return False
    
    # Test 2: Send HTML content
    print("\n2️⃣ Testing HTML content conversion...")
    html_content = """
    <html>
    <head><title>Test Document</title></head>
    <body>
        <h1>Test Document</h1>
        <p>This is a <strong>test</strong> document with <em>formatting</em>.</p>
        <ul>
            <li>List item 1</li>
            <li>List item 2</li>
        </ul>
        <p>Link: <a href="https://example.com">Example</a></p>
    </body>
    </html>
    """
    
    payload = {
        "content": html_content,
        "title": "Test HTML Document",
        "filename": "test_html.md"
    }
    
    try:
        response = requests.post(f"{base_url}/print", 
                               json=payload, 
                               headers={"Content-Type": "application/json"},
                               timeout=10)
        if response.status_code == 200:
            result = response.json()
            print("✅ HTML conversion successful")
            print(f"   📄 Filename: {result['filename']}")
            print(f"   📊 Size: {result['size']} bytes")
        else:
            print(f"❌ HTML conversion failed: {response.status_code}")
            print(f"   Response: {response.text}")
    except Exception as e:
        print(f"❌ Error sending HTML content: {e}")
    
    # Test 3: Send plain text content
    print("\n3️⃣ Testing plain text conversion...")
    text_content = "This is a plain text document.\nWith multiple lines.\nAnd some content."
    
    try:
        response = requests.post(f"{base_url}/print",
                               data=text_content,
                               headers={"Content-Type": "text/plain"},
                               timeout=10)
        if response.status_code == 200:
            result = response.json()
            print("✅ Plain text conversion successful")
            print(f"   📄 Filename: {result['filename']}")
            print(f"   📊 Size: {result['size']} bytes")
        else:
            print(f"❌ Plain text conversion failed: {response.status_code}")
    except Exception as e:
        print(f"❌ Error sending plain text: {e}")
    
    # Test 4: Check web interface
    print("\n4️⃣ Testing web interface...")
    try:
        response = requests.get(base_url, timeout=5)
        if response.status_code == 200:
            print("✅ Web interface accessible")
            print(f"   🌐 Visit: {base_url}")
        else:
            print(f"❌ Web interface error: {response.status_code}")
    except Exception as e:
        print(f"❌ Error accessing web interface: {e}")
    
    print("\n🎉 Testing complete!")
    print(f"📁 Check saved files in ~/Documents/SavedAsMarkdown/")
    return True

if __name__ == "__main__":
    success = test_service()
    sys.exit(0 if success else 1)
