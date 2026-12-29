#!/bin/bash

set -o pipefail

false | cat   # false means failure and cat will execute means it is success so the overall pipeline normally returns success.

echo "Exit status: $?"    # $? - this will record the error



# pipefail makes a pipeline fail if any command in it fails.