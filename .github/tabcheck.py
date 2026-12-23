f = 'Sources/App.swift'
s = open(f).read()
a = '        case "news": tab = 1\n'
assert a in s
s = s.replace(a, a + '''        case "tabs":
            for (n, t) in [6, 7, 5, 0].enumerated() { DispatchQueue.main.asyncAfter(deadline: .now() + 14 + Double(n) * 35) { self.go(t); print("TABCHECK go \\\\(t)"); fflush(stdout) } }
'''.replace('\\\\\\\\', '\\\\'), 1)
open(f, 'w').write(s)
