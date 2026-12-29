#!/bin/bash

error_exit() {
    echo "ERROR: $1" >&2
    exit 1
}

mkdir -p /tmp/myapp || error_exit "Directory creation failed"

echo "Directory is ready"

# error_exit() is a reusable function.
# $1 contains the error message.
# >&2 sends the message to standard error.
# exit 1 terminates the script.
# we can reuse error_exit throughout a larger script.