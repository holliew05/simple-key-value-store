
#!/usr/bin/env bash
set -euo pipefail

rm -f data.db

echo "Running database tests..."

# Test basic commands
output=$(printf 'SET fruit apple\nGET fruit\nEXISTS fruit\nEXIT\n' | ./database)

grep -Fxq "apple" <<< "$output"
grep -Fxq "1" <<< "$output"

# Test deletion
output=$(printf 'DEL fruit\nEXISTS fruit\nEXIT\n' | ./database)
grep -Fxq "0" <<< "$output"

# Test hashes and lists
output=$(printf 'HSET user:1 name Alice\nHGET user:1 name\nRPUSH colors blue\nLRANGE colors 0 -1\nEXIT\n' | ./database)

grep -Fxq "Alice" <<< "$output"
grep -Fxq "blue" <<< "$output"

# Test persistence after restarting
output=$(printf 'GET fruit\nHGET user:1 name\nLRANGE colors 0 -1\nEXIT\n' | ./database)

grep -Fxq "Alice" <<< "$output"
grep -Fxq "blue" <<< "$output"

echo "All tests passed!"
