#!/usr/bin/env bash
set -Eeuo pipefail

if [[ ! -r /etc/os-release ]]; then
    printf 'Error: cannot identify the operating system.\n' >&2
    exit 1
fi

. /etc/os-release
if [[ "${ID:-}" != "ubuntu" && "${ID:-}" != "debian" && "${ID_LIKE:-}" != *debian* ]]; then
    printf 'This exercise uses APT and is intended for Ubuntu/Debian.\n' >&2
    exit 1
fi

package="tree"

printf 'Updating APT package indexes...\n'
sudo apt-get update

printf 'Installing %s...\n' "$package"
sudo apt-get install -y "$package"

printf 'Installed package version:\n'
dpkg-query -W -f='${Package} ${Version}\n' "$package"
tree --version
