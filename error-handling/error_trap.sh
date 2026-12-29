#!/bin/bash

set -Eeuo pipefail

trap 'echo "ERROR: Command failed at line $LINENO" >&2' ERR  
 # The trap command lets you execute commands when a specified signal or shell event occurs.
 # It is particularly useful for cleanup and error reporting.

echo "Starting script"

ls /directory-does-not-exist

echo "Script completed"

# trap registers an error handler.
# ERR is triggered for eligible command failures.
# LINENO provides the current line number.
# set -E helps propagate the ERR trap into functions and command substitutions.
# Like set -e, the ERR trap has exceptions for certain conditional commands and pipelines.