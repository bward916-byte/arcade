import re
def ed(f, *ps):
    s = open(f).read()
    for a, b in ps:
        assert a in s, a
        s = s.replace(a, b, 1)
    open(f, 'w').write(s)
ed('Sources/App.swift',
   ('// What can be posted from the plus button.', """let variant: String = { let a = ProcessInfo.processInfo.arguments; if let i = a.firstIndex(of: "-variant"), i + 1 < a.count { return a[i + 1] }; return "" }()
func tlog(_ s: String) { print("TABCHECK " + s); fflush(stdout) }
// What can be posted from the plus button."""),
   ('        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { tab = to }\n    }\n\n    // A link to History', """        if variant == "plain" { tab = to } else { withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { tab = to } }
        tlog("go \\(to) tab=\\(tab)")
    }

    // A link to History"""),
   ('        case "news": tab = 1\n', """        case "news": tab = 1
        case "tabs":
            for (n, t) in [3, 5, 6, 7, 0, 3].enumerated() { DispatchQueue.main.asyncAfter(deadline: .now() + 14 + Double(n) * 14) { self.go(t) } }
"""),
   ('        // A dock that floats above', '        let _ = tlog("bar body tab=\\(nav.tab)")\n        // A dock that floats above'),
)
ed('Sources/Home.swift', ('.onChange(of: nav.tab) { _ in bellOpen = false }', '.onChange(of: variant == "nochange" ? 0 : nav.tab) { _ in bellOpen = false }'),
   ('        let items = feed()\n', '        let _ = tlog("home body tab=\\(nav.tab)")\n        let items = feed()\n'))
ed('Sources/Look.swift', ('.onAppear { withAnimation(.linear(duration: 1.2).repeatForever', '.onAppear { if variant == "still" { return }; withAnimation(.linear(duration: 1.2).repeatForever'),
   ('.onAppear { withAnimation(.easeInOut(duration: 2.4)', '.onAppear { if variant == "still" { return }; withAnimation(.easeInOut(duration: 2.4)'))
