#!/bin/bash

OUTPUT_FILE="bot_architecture_map.md"

echo "# ThePress Bot Ultimate - Architecture Map" > $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

echo "## Directory Structure" >> $OUTPUT_FILE
echo '```text' >> $OUTPUT_FILE
tree -a -I '.git|bot.exe|test_build.exe|bot_ultimate.db*|bot_state.db|*.jpg|uploads|*~' >> $OUTPUT_FILE
echo '```' >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

echo "## Database Schema (bot_ultimate.db)" >> $OUTPUT_FILE
echo '```sql' >> $OUTPUT_FILE
sqlite3 bot_ultimate.db ".schema" >> $OUTPUT_FILE
echo '```' >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

echo "## Key Interfaces & Models" >> $OUTPUT_FILE
for file in $(find internal -name "*.go" | grep -v "_test.go"); do
    echo "### ${file}" >> $OUTPUT_FILE
    echo '```go' >> $OUTPUT_FILE
    grep -E '^(type|func) [A-Z]' "$file" | grep -v '($' >> $OUTPUT_FILE
    echo '```' >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
done

echo "Map generation complete."
