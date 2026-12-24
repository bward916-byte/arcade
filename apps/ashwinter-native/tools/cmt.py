import sys,re
# flags trailing comments that look like they swallowed code: = { } ; or a call in the comment text
bad=0
for p in sys.argv[1:]:
    for n,l in enumerate(open(p),1):
        s=re.sub(r'"(?:\\.|[^"\\\n])*"','""',l)
        i=s.find('//')
        if i<0: continue
        c=s[i+2:]
        if re.search(r"(\w \= \S|\}|\w\(\w|\w\(\"\")",c) and not re.search(r'https?:',c):
            print(f"{p}:{n}: {c.strip()[:120]}"); bad+=1
sys.exit(0)
