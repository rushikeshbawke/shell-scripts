# Bash Error Handling

This directory contains practical examples of how Bash detects, reports, and stops failures. Reliable DevOps automation depends on commands returning the correct status, including deployment, backup, package installation, and infrastructure tasks.

## Table of Contents

- [Exit Status](#exit-status)
- [Strict Bash Mode](#strict-bash-mode)
- [Exit on Failure: `set -e`](#exit-on-failure-set--e)
- [Reject Unset Variables: `set -u`](#reject-unset-variables-set--u)
- [Catch Pipeline Failures: `pipefail`](#catch-pipeline-failures-pipefail)
- [Error Traps](#error-traps)
- [Error Functions](#error-functions)
- [The `||` Operator](#the--operator)
- [Safe Deployment Pattern](#safe-deployment-pattern)
- [Script Structure](#script-structure)
- [Common Pitfalls](#common-pitfalls)
- [CI/CD and Production Guidance](#cicd-and-production-guidance)
- [Files in This Directory](#files-in-this-directory)

## Exit Status

Every process returns an exit status:

- `0` means success
- `1` through `255` means failure or an application-specific error

```bash
false
echo "$?"
```

Output:

```text
1
```

Use `$?` immediately after the command that produced the status:

```bash
mkdir /tmp/myapp
status=$?

if [ "$status" -ne 0 ]; then
    echo "Directory creation failed" >&2
    exit "$status"
fi
```

In CI/CD systems, the final script exit status determines whether the pipeline step succeeded or failed.

## Strict Bash Mode

The recommended production configuration is:

```bash
#!/bin/bash

set -Eeuo pipefail
```

| Option | Purpose |
|---|---|
| `-e` or `set -e` | Exit on an unhandled command failure |
| `-E` or `set -E` | Propagate `ERR` traps into functions and substitutions |
| `-u` or `set -u` | Exit when an unset or typoed variable is used |
| `-o pipefail` | Fail a pipeline if any pipeline command fails |

This configuration exposes failures early instead of allowing a script to continue with invalid state.

## Exit on Failure: `set -e`

Example:

```bash
set -e

mkdir /tmp/demo-folder
ls /directory-does-not-exist
echo "Script completed"
```

Run:

```bash
bash set-e.sh
```

When `ls` fails, Bash exits because `set -e` is enabled. The final `echo` is not executed.

Important: `set -e` is not a universal guarantee that every command failure stops the script. Commands used in `if`, `while`, `until`, `&&`, or `||` expressions have special Bash behavior. Use explicit checks for critical operations.

### Safe Explicit Pattern

```bash
mkdir -p /opt/myapp || {
    echo "ERROR: Cannot create /opt/myapp" >&2
    exit 1
}
```

Prefer this pattern for operations that absolutely must succeed.

## Reject Unset Variables: `set -u`

Example:

```bash
set -u

name="Rushikesh"
echo "$name"
echo "$username"
```

Run:

```bash
bash unset-variables.sh
```

The script exits when it reaches `$username` because that variable was never defined.

This catches:

- Variable name typos
- Missing CI/CD environment variables
- Missing deployment arguments
- Incorrect configuration names

### Required Variables

Check required values explicitly:

```bash
: "${DEPLOY_ENV:?DEPLOY_ENV is required}"
: "${IMAGE_TAG:?IMAGE_TAG is required}"
```

The script stops and prints a clear error if a required variable is unset or empty.

### Optional Values

Use a default only for a genuinely optional setting:

```bash
APP_ENV="${APP_ENV:-production}"
IMAGE_TAG="${IMAGE_TAG:-latest}"
```

Do not use defaults for secrets or values that could create an unintended deployment.

## Catch Pipeline Failures: `pipefail`

A normal pipeline returns the exit status of its final command:

```bash
false | cat
echo "$?"
```

The example can appear successful even though `false` failed.

Enable pipeline failure detection:

```bash
set -o pipefail

false | cat
echo "Exit status: $?"
```

Or use the combined strict mode:

```bash
set -Eeuo pipefail
```

With `pipefail`, the pipeline fails if any command in it fails. Bash normally uses the status of the rightmost failed command.

Run:

```bash
bash pipefail.sh
```

This is essential in CI/CD scripts because pipelines commonly include `grep`, `awk`, `sed`, `tar`, `curl`, or `kubectl`.

## Error Traps

An `ERR` trap runs when Bash detects an eligible command failure:

```bash
set -Eeuo pipefail

trap 'echo "ERROR: Command failed at line $LINENO" >&2' ERR

ls /directory-does-not-exist
```

Run:

```bash
bash error_trap.sh
```

Key parts:

- `trap` registers an error handler
- `ERR` identifies an eligible command failure
- `$LINENO` contains the source line number
- `>&2` sends the message to standard error
- `-E` allows the trap to work in functions and substitutions

Trap messages improve observability, but `ERR` is not a universal replacement for validation. The trap is skipped by some expected conditional contexts. Log the failure and then use `exit 1` if the script cannot continue.

### Cleanup Trap

Use `EXIT` for cleanup that must run when the script finishes:

```bash
TEMP_DIR=$(mktemp -d)

cleanup() {
    rm -rf -- "$TEMP_DIR"
}

trap cleanup EXIT
```

Avoid broad recursive deletion. Store the exact temporary path and validate it before deletion.

## Error Functions

Create a reusable function for consistent error reporting:

```bash
error_exit() {
    echo "ERROR: $1" >&2
    exit 1
}

mkdir -p /tmp/myapp || error_exit "Directory creation failed"
```

Run:

```bash
bash functions.sh
```

A useful function should:

- Accept a clear error message
- Print to standard error
- Return or exit with a meaningful status
- Avoid continuing after the failure

For function-level error handling, return a status instead of always terminating:

```bash
check_directory() {
    local directory=$1

    if [ ! -d "$directory" ]; then
        echo "Directory not found: $directory" >&2
        return 1
    fi

    return 0
}

check_directory /opt/myapp || exit 1
```

Use `local` so helper variables do not overwrite variables in the calling script.

## The `||` Operator

`||` runs the following command only when the preceding command fails:

```bash
mkdir /tmp/project || {
    echo "ERROR: Failed to create directory" >&2
    exit 1
}
```

Run:

```bash
bash pipe-operator.sh
```

Use it for a direct, readable failure check.

Use `&&` for commands that must only run after success:

```bash
mkdir -p /tmp/myapp &&
    echo "Directory ready"
```

For complex logic, prefer an explicit `if` statement:

```bash
if mkdir -p /tmp/myapp; then
    echo "Directory ready"
else
    echo "Directory creation failed" >&2
    exit 1
fi
```

## Safe Deployment Pattern

The deployment example demonstrates:

```bash
set -Eeuo pipefail
```

1. Validate the application directory
2. Change into the directory
3. Pull the latest Git changes
4. Build a Docker image
5. Create a Docker container
6. Print success only after commands pass

Run:

```bash
bash safe-deployment-example.sh
```

Before running it, ensure:

- `/opt/myapp` exists
- It is a valid Git repository
- Docker is installed and running
- The application has a valid Dockerfile
- The Docker registry and deployment environment are configured correctly
- The `myapp-new` container name is not already in use

Expected status:

- `0`: all deployment commands completed
- `1`: a validation or deployment command failed

This example is a learning base, not a complete production deployment. A production deployment should also:

- Pin the Git commit or release tag
- Tag the image with an immutable build version
- Push and verify the image
- Back up or preserve the previous release
- Run health checks
- Roll back on failure
- Stop or remove failed containers
- Use secrets through a secret manager or CI/CD secret store
- Record timestamps and structured logs

## Script Structure

A reliable Bash script should follow this order:

```bash
#!/bin/bash

set -Eeuo pipefail

# 1. Constants and defaults
APP_ENV="${APP_ENV:-production}"
APP_DIR="/opt/myapp"

# 2. Functions
error_exit() {
    echo "ERROR: $1" >&2
    exit 1
}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

# 3. Required variable and argument validation
: "${DEPLOY_TOKEN:?DEPLOY_TOKEN is required}"

# 4. Dependency and directory checks
command -v git >/dev/null 2>&1 || error_exit "git is required"
[ -d "$APP_DIR" ] || error_exit "Application directory not found"

# 5. Traps
trap 'echo "ERROR: Command failed at line $LINENO" >&2' ERR

# 6. Main execution
cd "$APP_DIR" || error_exit "Cannot access application directory"
git pull --ff-only || error_exit "Git pull failed"

# 7. Verification
echo "Deployment completed"
exit 0
```

Keep long scripts modular, but avoid overengineering a small task.

## Common Pitfalls

### 1. Not checking command availability

```bash
if ! command -v docker >/dev/null 2>&1; then
    echo "Docker is not installed" >&2
    exit 1
fi
```

### 2. Losing exit status

Capture the status immediately:

```bash
command
status=$?
```

Do not run another command first.

### 3. Using an unset variable

Use `set -u` and quote variables:

```bash
echo "$DEPLOY_ENV"
```

### 4. Ignoring pipeline failures

Enable `pipefail` or explicitly test pipeline commands.

### 5. Assuming `set -e` is sufficient

`set -e` is helpful but not a substitute for validation and explicit checks.

### 6. Using `$*` instead of `"$@"`

Use:

```bash
for argument in "$@"; do
    echo "$argument"
done
```

This preserves arguments containing spaces.

### 7. Ignoring standard error

Send errors to `>&2` so automation systems can distinguish them from normal output.

### 8. Continuing after partial deployment

Stop on critical failures and begin rollback or cleanup only after the script is in a defined state.

### 9. Printing secrets

Never print tokens, passwords, private keys, or full authorization headers in logs or trace output.

### 10. Using `rm -rf` with unvalidated paths

Validate the exact path, confirm it is a temporary or application directory, and prefer narrow cleanup operations.

## CI/CD and Production Guidance

For automation:

- Run scripts non-interactively
- Validate required environment variables before execution
- Pin tools and dependency versions
- Use `set -Eeuo pipefail`
- Use absolute paths
- Send errors to standard error
- Add timestamps and operation context to logs
- Fail with a meaningful, non-zero status
- Capture enough output to diagnose failures
- Never print secrets
- Add bounded retries and health checks
- Separate validation, build, deployment, and verification
- Design scripts to be repeatable and safe to retry
- Use artifacts and immutable image tags
- Have a tested rollback process

Recommended commands for local validation:

```bash
bash -n script.sh
bash -x script.sh
shellcheck script.sh
```

| Command | Purpose |
|---|---|
| `bash -n` | Check syntax without running |
| `bash -x` | Trace command execution and variable expansion |
| `shellcheck` | Detect common quoting and Bash issues |

Be careful with `bash -x`: it may expose environment variables and secrets through expanded command output.

## Files in This Directory

| File | Demonstrates |
|---|---|
| [`set-e.sh`](./set-e.sh) | `set -e` and exit on failure |
| [`unset-variables.sh`](./unset-variables.sh) | `set -u` and missing variables |
| [`error_trap.sh`](./error_trap.sh) | Strict mode and `ERR` traps |
| [`functions.sh`](./functions.sh) | Reusable error functions |
| [`pipe-operator.sh`](./pipe-operator.sh) | `||` failure handling |
| [`safe-deployment-example.sh`](./safe-deployment-example.sh) | Combining validation and strict error handling |

Run syntax checks before execution:

```bash
bash -n error-handling/*.sh
shellcheck error-handling/*.sh
```
