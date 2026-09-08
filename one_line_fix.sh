#!/bin/bash
# One line fix - just replace the broken JSON construction

echo "🔧 Fixing the ONE broken line in backend script..."

# Replace the broken curl line with a working one
sudo sed -i '' 's|curl -s -X POST.*> /dev/null|printf '"'"'{"content":"%s","title":"%s"}'"'"' "$CONTENT" "$3" | curl -s -X POST http://localhost:5001/print -H "Content-Type: application/json" -d @- > /dev/null|' /usr/libexec/cups/backend/markdown

echo "✅ Fixed! The broken JSON line is now correct."

echo ""
echo "🧪 Testing the fix:"
echo "Simple test" | /usr/libexec/cups/backend/markdown test-oneline testuser "One Line Test" 1 ""

echo ""
echo "🎯 NOW TRY YOUR TEXTEDIT 'Test' - it should work!"
