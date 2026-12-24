#!/bin/bash
# stage.sh "layers" "commit message": remake the six bodies with those parts on, copy them in, commit
cd /home/claude/mh/work && LAYERS="$1" bash all.sh | grep -c verts && cp mh_{m,f,m_heavy,f_heavy,m_slim,f_slim}.bin /home/claude/arcade/apps/ashwinter-native/Art/ && cp build.py export.py all.sh /home/claude/arcade/apps/ashwinter-native/tools/ && cd /home/claude/arcade && /home/claude/tools/ck.sh "$2"
