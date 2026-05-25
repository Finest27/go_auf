#!/bin/bash

MAP_FILE="complete_map.md"

echo "# Complete Architecture Map" > $MAP_FILE
echo "" >> $MAP_FILE

echo "## Directory Tree" >> $MAP_FILE
echo '```' >> $MAP_FILE
find . -type f -not -path "*/\.git/*" -not -name "*.exe" -not -name "*.db*" -not -name "*~" | sort >> $MAP_FILE
echo '```' >> $MAP_FILE
echo "" >> $MAP_FILE

echo "## SQLite Schema" >> $MAP_FILE
echo '```sql' >> $MAP_FILE
sqlite3 bot_ultimate.db ".schema" >> $MAP_FILE
echo '```' >> $MAP_FILE
echo "" >> $MAP_FILE

echo "## Go Types and Functions" >> $MAP_FILE
echo '```go' >> $MAP_FILE
find . -name "*.go" | sort | while read -r file; do
    echo "--- $file ---" >> $MAP_FILE
    grep -E "^(func|type) " "$file" >> $MAP_FILE
    echo "" >> $MAP_FILE
done
echo '```' >> $MAP_FILE
echo "" >> $MAP_FILE

echo "Map generated successfully at $MAP_FILE"
