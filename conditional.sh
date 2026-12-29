#!/bin/bash

read -p "Give name of service:" service

if systemctl is-active --quiet "$service"; then
    echo "$service is running"
else
    echo "$service is not running"
fi