#!/bin/sh
# Open a local file or URL in the Windows default browser from WSL.
# Usage: browse.sh <file-or-url>

if [ $# -ne 1 ]; then
  echo "Usage: browse.sh <file-or-url>" >&2
  exit 2
fi

case "$1" in
  *://*)
    target=$1
    ;;
  *)
    if [ ! -e "$1" ]; then
      echo "browse.sh: no such file: $1" >&2
      exit 1
    fi
    target=$(wslpath -w "$1") || exit 1
    ;;
esac

# Unlike explorer.exe, rundll32 exits 0 on success, so callers such as gh
# do not report a failed launch.
exec /mnt/c/Windows/System32/rundll32.exe url.dll,FileProtocolHandler "$target"
