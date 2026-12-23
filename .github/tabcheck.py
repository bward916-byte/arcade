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
            for (n, t) in [3, 5, 6, 7, 0].enumerated() { DispatchQueue.main.asyncAfter(deadline: .now() + 14 + Double(n) * 30) { self.go(t) } }
"""),
   ('        // A dock that floats above', '        let _ = tlog("bar body tab=\\(nav.tab)")\n        // A dock that floats above'),
)
ed('Sources/Home.swift', ('.onChange(of: nav.tab) { _ in bellOpen = false }', '.onChange(of: variant == "nochange" ? 0 : nav.tab) { _ in bellOpen = false }'),
   ('        let items = feed()\n', '        let _ = tlog("home body tab=\\(nav.tab)")\n        let items = feed()\n'))
ed('Sources/Look.swift', ('.onAppear { withAnimation(.linear(duration: 1.2).repeatForever', '.onAppear { if variant == "still" { return }; withAnimation(.linear(duration: 1.2).repeatForever'),
   ('.onAppear { withAnimation(.easeInOut(duration: 2.4)', '.onAppear { if variant == "still" { return }; withAnimation(.easeInOut(duration: 2.4)'))
ed('Sources/App.swift',
   ('{ TabBar(tab: 0).hidden() }', '{ if ["clear", "all"].contains(variant) { Color.clear.frame(height: 64) } else { TabBar(tab: 0).hidden() } }'),
   ('            TabBar(tab: nav.tab)\n', '            if ["id", "all"].contains(variant) { TabBar(tab: nav.tab).id(nav.tab) } else { TabBar(tab: nav.tab) }\n'),
   ('            VStack(spacing: 3) {\n                Image(systemName: symbol)', '            let _ = tlog("label \\(to) on=\\(on)")\n            VStack(spacing: 3) {\n                Image(systemName: symbol)'),
   ('if on { Capsule().fill(Look.green.opacity(0.12)).matchedGeometryEffect(id: "tab", in: glow) }', 'if ["nomatch", "all"].contains(variant) { Capsule().fill(Look.green.opacity(on ? 0.12 : 0)) } else if on { Capsule().fill(Look.green.opacity(0.12)).matchedGeometryEffect(id: "tab", in: glow) }'),
   ('        .buttonStyle(PressStyle())\n        .accessibilityAddTraits(on ? .isSelected : [])', '        .modifier(TryStyle())\n        .modifier(TryTraits(on: on))'),
   ('// The plus button turns a little', """struct TryStyle: ViewModifier { func body(content: Content) -> some View { if ["plainstyle", "all"].contains(variant) { content.buttonStyle(.plain) } else { content.buttonStyle(PressStyle()) } } }
struct TryTraits: ViewModifier { let on: Bool; func body(content: Content) -> some View { if ["notraits", "all"].contains(variant) { content } else { content.accessibilityAddTraits(on ? .isSelected : []) } } }
// The plus button turns a little"""),
)
