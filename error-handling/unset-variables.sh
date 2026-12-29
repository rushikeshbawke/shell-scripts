#!/bin/bash

# set -u treats references to unset variables as errors.

set -u

name="Rushikesh"

echo "$name"

echo "$username"

# Because username was never defined, the script exits.

# This helps catch variable-name mistakes.