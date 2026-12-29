#!/bin/bash

# set -e tells Bash to exit when an unhandled command failure occurs.
set -e

echo "Starting script"

mkdir /tmp/demo-folder

ls /directory-does-not-exist

echo "Script completed"

# The script starts.
# It creates the directory.
# The ls command fails.
# Bash exits because of set -e.
# The final message is not printed.