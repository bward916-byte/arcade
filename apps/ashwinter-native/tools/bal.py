import sys,re
fail=0
for p in sys.argv[1:]:
    s=open(p).read(); s=re.sub(r'"(?:\\.|[^"\\\n])*"','""',s); s=re.sub(r'//[^\n]*','',s)
    st=[]; pairs={')':'(',']':'[','}':'{'}; bad=None
    for i,c in enumerate(s):
        if c in '([{': st.append((c,i))
        elif c in ')]}':
            if not st or st[-1][0]!=pairs[c]: bad=(c,s[:i].count('\n')+1); break
            st.pop()
    fail|=bool(bad or st)
    print(p, 'OK' if not bad and not st else ('BAD', bad, st[-1:] and s[:st[-1][1]].count('\n')+1))
sys.exit(1 if fail else 0)
