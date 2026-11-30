#!/usr/bin/env bash
set -Eeuo pipefail

read -r -p "Enter your age: " age

if [[ ! "$age" =~ ^[0-9]+$ ]]; then
    printf 'Error: enter a non-negative whole number for age.\n' >&2
    exit 1
fi

if (( age >= 18 )); then
    printf 'You are eligible to vote.\n'
else
    printf 'You are not eligible to vote yet.\n'
fi
