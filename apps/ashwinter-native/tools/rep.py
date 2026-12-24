import sys,json
# usage: rep.py file  (reads pairs from stdin as JSON list of [old,new])
f=sys.argv[1]; s=open(f).read()
for a,b in json.load(sys.stdin):
    if s.count(a)!=1: print("MISSING or DUP:",s.count(a),a[:80]); sys.exit(1)
    s=s.replace(a,b,1)
open(f,'w').write(s)
