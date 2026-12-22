#!/bin/bash
HERE=$(cd "$(dirname "$0")" && pwd)
read -r -p 'Remove GPT Dragon Startup and its settings? [y/N] ' ANSWER
[[ $ANSWER == y || $ANSWER == Y ]] || exit 0
/bin/bash "$HERE/uninstall.sh"
