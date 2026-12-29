#!/bin/bash

mkdir /tmp/project || {      # The || operator executes the next command when the previous command fails.
    echo "ERROR: Failed to create directory"
    exit 1
}

# If mkdir succeeds, the error block is skipped.
# If mkdir fails, the error block executes.
# exit 1 stops the script.