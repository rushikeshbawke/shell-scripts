#!/bin/bash

# Function 1: Check disk usage
check_disk() {
    local usage

    usage=$(df -P / | awk 'NR==2 {gsub(/%/,"",$5); print $5}')

    if [ "$usage" -ge 80 ]; then
        echo "WARNING: Disk usage is ${usage}%"
    else
        echo "Disk usage is normal: ${usage}%"
    fi
}

# Function 2: Check memory usage
check_memory() {
    free -h
}

# Function 3: Check services
check_services() {
    for service in "$@"
    do
        if systemctl is-active --quiet "$service"; then
            echo "$service is running"
        else
            echo "$service is not running"
        fi
    done
}

# Main execution
echo "===== SERVER HEALTH CHECK ====="

echo "Checking disk..."
check_disk

echo "Checking memory..."
check_memory

echo "Checking services..."
check_services nginx docker ssh

echo "===== CHECK COMPLETED ====="