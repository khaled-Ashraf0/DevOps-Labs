#!/usr/bin/env bash
set -Eeuo pipefail

read -r -p "Enter your name: " name
read -r -p "Enter your city: " city

if [[ -z "$name" || -z "$city" ]]; then
    printf 'Error: name and city must not be empty.\n' >&2
    exit 1
fi

printf 'Hello %s, welcome to %s!\n' "$name" "$city"
