#!/bin/bash

check_service() {
    local service=$1

    if systemctl is-active --quiet "$service"; then
        echo "$service is RUNNING"
    else
        echo "$service is NOT RUNNING"
    fi
}

check_service nginx
check_service docker
check_service ssh