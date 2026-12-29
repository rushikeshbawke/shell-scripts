#!/bin/bash

password="admin123"
input=""

while [ "$input" != "$password" ]
do
    read -r -s -p "Enter password: " input
    echo

    if [ "$input" != "$password" ]; then
        echo "Incorrect password. Try again."
    fi
done

echo "Access Granted!"