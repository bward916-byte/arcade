#!/bin/bash
# ck.sh "message": bracket-check every Swift source and look for comments that swallowed code, then commit only if both are clean
cd /home/claude/arcade/apps/ashwinter-native/Sources && python3 /home/claude/tools/bal.py *.swift | grep -v " OK$"; python3 /home/claude/tools/bal.py *.swift >/dev/null || { echo "NOT COMMITTED"; exit 1; }
BAD=$(python3 /home/claude/tools/cmt.py *.swift | grep -v "dh = game hours\|fn(figure")
if [ -n "$BAD" ]; then echo "$BAD"; echo "NOT COMMITTED (comment swallowed code?)"; exit 1; fi
cd /home/claude/arcade && git add -A && git commit -qm "$1" && echo committed
