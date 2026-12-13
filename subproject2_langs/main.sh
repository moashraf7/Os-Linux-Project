#!/bin/bash

echo "==== Simple Calculator ===="

read -p "Enter first number: " num1
read -p "Enter second number: " num2

echo
echo  "1. Addition "
echo  "2. Subtraction "
echo  "3. Multiplication "
echo  "4. Division "
echo

read -p "Choose operation: " choice

if [ "$choice" -eq 1 ]; then
    echo "Result: $((num1 + num2))"
elif [ "$choice" -eq 2 ]; then
    echo "Result: $((num1 - num2))"
elif [ "$choice" -eq 3 ]; then
    echo "Result: $((num1 * num2))"
elif [ "$choice" -eq 4 ]; then
    if [ "$num2" -ne 0 ]; then
        echo "Result: $((num1 / num2))"
    else
        echo "Error: Cannot divide by zero."
    fi

else
    echo "Invalid choice."
fi
