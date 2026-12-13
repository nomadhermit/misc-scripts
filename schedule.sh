#!/bin/bash

# Usage: ./scheduler.sh <command> <iterations> <interval_minutes> <start_time>
# Example: ./scheduler.sh "echo hello" 5 3 "10:30"

if [ "$#" -ne 4 ]; then
    echo "Usage: $0 <command> <iterations> <interval_minutes> <start_time>"
    echo "Example: $0 \"echo hello\" 5 3 \"10:30\""
    exit 1
fi

COMMAND="$1"
ITERATIONS="$2"
INTERVAL_MINUTES="$3"
START_TIME="$4"

# Validate inputs
if [ -z "$COMMAND" ] || [ -z "$ITERATIONS" ] || [ -z "$INTERVAL_MINUTES" ] || [ -z "$START_TIME" ]; then
    echo "Error: All parameters must be provided."
    exit 1
fi

# Check if 'at' command is available
if ! command -v at &> /dev/null; then
    echo "Error: The 'at' command is not found in your PATH."
    exit 1
fi

echo "Scheduling $ITERATIONS iterations of '$COMMAND'..."

# We will store the jobs in a temporary file or execute them directly.
# Since 'at' jobs are unique per time, we execute the loop to submit each job.

for i in $(seq 1 $ITERATIONS); do
    if [ $i -eq 1 ]; then
        # First iteration uses the start time
        TIME="$START_TIME"
    else
        # Subsequent iterations add interval minutes
        HOURS=$(echo "$START_TIME" | cut -d: -f1)
        MINS=$(echo "$START_TIME" | cut -d: -f2)

        TOTAL_ADD_MINUTES=$(( (i - 1) * INTERVAL_MINUTES ))
        NEW_MINS=$(( MINS + TOTAL_ADD_MINUTES ))
       if [ $NEW_MINS -ge 60 ]; then
            CARRY_OVER=$(( NEW_MINS - 60 ))
            NEW_HOURS=$(( HOURS + 1 + $CARRY_OVER / 60 ))
            NEW_MINS=$(( NEW_MINS % 60 ))
        else
            NEW_HOURS=$HOURS
            CARRY_OVER=0
        fi

        # Handle 24-hour wrap-around (optional, depends on your server config)
        if [ $NEW_HOURS -ge 24 ]; then
            NEW_HOURS=$(( NEW_HOURS - 24 ))
        fi

        TIME=$(printf "%02d:%02d" $NEW_HOURS $NEW_MINS)
    fi

    # Escape double quotes in command for shell safety
    ESCAPED_COMMAND="${COMMAND//\"/\\\"}"

    # Execute the AT command immediately
    # Note: If you want to schedule these for the "now" + delay, use 'now' instead of TIME
    # But based on your request, we use the calculated TIME.
    at "$TIME" << EOF
$ESCAPED_COMMAND
EOF

    echo "Scheduled iteration $i for $TIME"
done

echo "All jobs scheduled. Run 'at -l' to verify."


