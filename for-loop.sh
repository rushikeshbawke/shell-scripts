#!/bin/bash

# For loop Through a List of Numbers

for i in 1 2 3 4 5
do
    echo "Number: $i"
done


# for loop with string list

for cloud in AWS Azure GCP
do
    echo "Cloud Provider: $cloud"
done


# For loop using range

for i in {1..10}
do
    echo "$i"
done


# For loop like coding

for ((i=1; i<=5; i++))
do
    echo "Iteration: $i"
done


# For Loop Using an Array

servers=("web-server" "app-server" "db-server")

for server in "${servers[@]}"
do
    echo "Checking $server"
done


# For Loop with If-Else

for num in 1 2 3 4 5 6
do
    if (( num % 2 == 0 )); then
        echo "$num is Even"
    else
        echo "$num is Odd"
    fi
done