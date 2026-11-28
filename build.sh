#!/usr/bin/env bash
set -euo pipefail

version=4.20.0
package="xfwm4-$version"
archive="$package.tar.bz2"
sha256=a58b63e49397aa0d8d1dcf0636be93c8bb5926779aef5165e0852890190dcf06
project_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
default_prefix="$HOME/.local/opt/xfwm4-linked-resize-$version"

if [[ ${1:-} == --help ]]; then
    printf 'Usage: %s [absolute-install-prefix]\nDefault: %s\n' "$0" "$default_prefix"
    exit 0
fi
if (( $# > 1 )) || [[ ${1:-$default_prefix} != /* ]]; then
    printf 'Usage: %s [absolute-install-prefix]\n' "$0" >&2
    exit 2
fi
if (( EUID == 0 )); then
    printf 'Run this script as your regular user.\n' >&2
    exit 2
fi

prefix=$(realpath -ms -- "${1:-$default_prefix}")
if [[ -e "$prefix" || -L "$prefix" ]]; then
    printf 'Install prefix already exists: %s\nChoose a new directory.\n' "$prefix" >&2
    exit 1
fi

parent=$(dirname -- "$prefix")
mkdir -p -- "$parent"
work=$(mktemp -d "$parent/.xfwm4-build.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

curl --fail --silent --show-error --location --proto '=https' \
    --output "$work/$archive" "https://archive.xfce.org/src/xfce/xfwm4/4.20/$archive"

cd -- "$work"
printf '%s  %s\n' "$sha256" "$archive" | sha256sum --check --strict
tar -xjf "$archive"
cd -- "$package"
patch --batch --forward --fuzz=0 -p1 < "$project_dir/patches/$package-linked-resize.patch"
./configure --prefix="$prefix"
make -j"$(nproc)"
make check
make DESTDIR="$work/stage" install

staged="$work/stage$prefix"
test -x "$staged/bin/xfwm4"
mv -T --no-clobber -- "$staged" "$prefix"
# Older GNU mv exits successfully when --no-clobber skips the move.
if [[ -e "$staged" ]]; then
    printf 'Install prefix appeared during the build: %s\n' "$prefix" >&2
    exit 1
fi
printf '\nInstalled %s\n' "$prefix/bin/xfwm4"
