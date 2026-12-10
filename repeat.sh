#!/bin/bash

# Usage: ./script.sh "COMMAND" ITERATIONS DELAY_SECONDS
# Example: ./script.sh "echo hello" 5 2

if [ $# -ne 3 ]; then
    echo "Usage: $0 \"COMMAND\" ITERATIONS DELAY_SECONDS"
    exit 1
fi

COMMAND="$1"
ITERATIONS="$2"
DELAY="$3"

echo "Starting loop: $COMMAND for $ITERATIONS iterations with $DELAY seconds delay."

for ((i=1; i<=ITERATIONS; i++)); do
    echo "[Iteration $i of $ITERATIONS] Executing: $COMMAND"
    eval "$COMMAND"
    if [ "$i" -lt "$ITERATIONS" ]; then
        echo "Waiting $DELAY seconds..."
        sleep "$DELAY"
    fi
done

echo "Loop completed."
