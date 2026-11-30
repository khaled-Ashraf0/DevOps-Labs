#!/usr/bin/env bash
set -Eeuo pipefail

read -r -p "Enter first integer: " num1
read -r -p "Enter second integer: " num2

integer_re='^-?[0-9]+$'
if [[ ! "$num1" =~ $integer_re || ! "$num2" =~ $integer_re ]]; then
    printf 'Error: both values must be integers.\n' >&2
    exit 1
fi

multiply() {
    local result
    result=$(( $1 * $2 ))
    printf 'The product of %s and %s is: %s\n' "$1" "$2" "$result"
}

multiply "$num1" "$num2"
