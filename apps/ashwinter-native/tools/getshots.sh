#!/bin/bash
# getshots.sh DIR name... : fetch the latest build pictures, turned to landscape
cd /home/claude/arcade && git fetch -q origin +ashwinter-native-buildlog:refs/remotes/origin/ashwinter-native-buildlog
D=/home/claude/tools/$1; mkdir -p $D; shift
for f in "$@"; do git show origin/ashwinter-native-buildlog:$f.png > $D/$f.png; done
cd $D && python3 -c "
import sys
from PIL import Image
for f in sys.argv[1:]:
    im=Image.open(f+'.png'); im=im.rotate(90,expand=True) if im.height>im.width else im; im.save(f+'.png')
" "$@"
