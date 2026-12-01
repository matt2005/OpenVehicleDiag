#!/bin/sh
# Linker for the i686-pc-windows-gnu app. The crates pass -lstdc++ to the link explicitly, and
# gcc's -static-libstdc++ only changes the libstdc++ that gcc adds itself, so the explicit one
# still binds to libstdc++-6.dll. Rewrite each -lstdc++ as a static link, keeping argument order.
set -eu

count=$#
index=0
while [ "$index" -lt "$count" ]; do
    arg=$1
    shift
    index=$((index + 1))
    case "$arg" in
        -lstdc++) set -- "$@" -Wl,-Bstatic -lstdc++ -Wl,-Bdynamic ;;
        *) set -- "$@" "$arg" ;;
    esac
done

exec i686-w64-mingw32-gcc "$@"
