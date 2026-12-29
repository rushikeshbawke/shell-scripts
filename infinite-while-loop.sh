#!/bin/bash

while true
do
    if systemctl is-active --quiet nginx; then
        echo "Nginx is running"
    else
        echo "WARNING: Nginx is not running"
    fi

    sleep 5
done

# To stop press crl+c