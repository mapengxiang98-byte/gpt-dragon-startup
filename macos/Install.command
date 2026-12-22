#!/bin/bash
HERE=$(cd "$(dirname "$0")" && pwd)
/bin/bash "$HERE/install.sh"
RESULT=$?
if (( RESULT != 0 )); then read -r -p 'Installation failed. Press Return to close.'; fi
exit "$RESULT"
