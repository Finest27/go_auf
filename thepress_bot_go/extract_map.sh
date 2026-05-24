#!/bin/bash
echo "# ThePressUSA Auto-Journalist Bot - Complete Map" > complete_map.md
echo "## 1. Directory Structure" >> complete_map.md
tree -I "node_modules|.git|bot_ultimate.db*|*.exe|*.db" >> complete_map.md

echo -e "\n## 2. Database Schema (SQLite: bot_ultimate.db)" >> complete_map.md
echo "\`\`\`sql" >> complete_map.md
sqlite3 bot_ultimate.db ".schema" >> complete_map.md
echo "\`\`\`" >> complete_map.md

echo -e "\n## 3. Code Files and Functions" >> complete_map.md

for file in $(find . -type f -name "*.go" | sort); do
    echo -e "\n### File: $file" >> complete_map.md
    echo "\`\`\`go" >> complete_map.md
    grep -E "^(func|type [A-Za-z0-9_]+ struct|type [A-Za-z0-9_]+ interface)" "$file" | sed 's/ {.*//' >> complete_map.md
    echo "\`\`\`" >> complete_map.md
done
