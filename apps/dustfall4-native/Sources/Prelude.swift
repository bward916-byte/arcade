import Foundation

// The small JavaScript-shaped toolkit the generated game code leans on: numbers are Double, colours are numbers.

let TAU = Double.pi * 2
func clamp(_ v: Double, _ a: Double, _ b: Double) -> Double { return v < a ? a : (v > b ? b : v) }
func lerp(_ a: Double, _ b: Double, _ t: Double) -> Double { return a + (b - a) * t }
func sm(_ t0: Double) -> Double { let t = clamp(t0, 0, 1); return t * t * (3 - 2 * t) }
func hash(_ n: Double) -> Double { let s = sin(n * 127.1 + 311.7) * 43758.5453; return s - floor(s) }
func rnd01() -> Double { return Double.random(in: 0..<1) }
func rnd() -> Double { return rnd01() }
func rnd(_ a: Double) -> Double { return rnd01() * a }
func rnd(_ a: Double, _ b: Double) -> Double { return a + rnd01() * (b - a) }
func jround(_ x: Double) -> Double { return floor(x + 0.5) }
func sgn(_ v: Double) -> Double { return v > 0 ? 1 : (v < 0 ? -1 : 0) }
func bitop(_ a: Double, _ op: String, _ b: Double) -> Double {
    let x = Int32(truncatingIfNeeded: ii(a)), y = Int32(truncatingIfNeeded: ii(b))
    switch op {
    case "|": return Double(x | y)
    case "&": return Double(x & y)
    case "^": return Double(x ^ y)
    case ">>": return Double(x >> y)
    case "<<": return Double(x << y)
    default: return Double(UInt32(bitPattern: x) >> UInt32(y & 31))
    }
}
func or(_ a: Double, _ b: Double) -> Double { return a != 0 && !a.isNaN ? a : b }
func or(_ a: String, _ b: String) -> String { return a != "" ? a : b }
func or(_ a: Bool, _ b: Bool) -> Bool { return a || b }
func or(_ a: Ent, _ b: Ent) -> Ent { return a !== NIL ? a : b }
func or(_ a: Bool, _ b: Double) -> Double { return a ? 1 : b }
func or<T>(_ a: [T], _ b: [T]) -> [T] { return a.isEmpty ? b : a }
func str(_ v: Double) -> String {
    if v.isNaN { return "NaN" }
    if v == v.rounded() && abs(v) < 1e15 { return String(Int(v)) }
    return String(v)
}
func str(_ s: String) -> String { return s }
func fixed(_ v: Double, _ n: Double) -> String { return String(format: "%.\(ii(n))f", v) }
func rng(_ a: Double, _ b: Double) -> StrideTo<Double> { return stride(from: a, to: b, by: 1) }
func rngDown(_ a: Double, _ b: Double) -> StrideThrough<Double> { return stride(from: a, through: b, by: -1) }
@discardableResult func preInc(_ v: inout Double, _ d: Double) -> Double { v += d; return v }
@discardableResult func postInc(_ v: inout Double, _ d: Double) -> Double { let o = v; v += d; return o }
func % (a: Double, b: Double) -> Double { return a.truncatingRemainder(dividingBy: b) }
func %= (a: inout Double, b: Double) { a = a.truncatingRemainder(dividingBy: b) }
let NOFN: () -> Void = { }

// ---------- colours: twelve bits of alpha above twenty-four of red, green and blue
func RGBA(_ r: Double, _ g: Double, _ b: Double, _ a: Double) -> Double {
    let ri = clamp(floor(r), 0, 255), gi = clamp(floor(g), 0, 255), bi = clamp(floor(b), 0, 255)
    return (clamp(a, 0, 1) * 4095).rounded() * 16777216 + ri * 65536 + gi * 256 + bi
}
@inline(__always) func colParts(_ c: Double) -> (Double, Double, Double, Double) {
    let a = floor(c / 16777216), rgb = Int(c - a * 16777216)
    return (Double((rgb >> 16) & 255), Double((rgb >> 8) & 255), Double(rgb & 255), a / 4095)
}
func hex(_ c: Double) -> [Double] { let p = colParts(c); return [p.0, p.1, p.2] }
func mixh(_ a: Double, _ b: Double, _ t: Double) -> Double {
    let A = colParts(a), B = colParts(b)
    return RGBA((A.0 + (B.0 - A.0) * t).rounded(), (A.1 + (B.1 - A.1) * t).rounded(), (A.2 + (B.2 - A.2) * t).rounded(), 1)
}
func mixc(_ a: Double, _ b: Double, _ t: Double) -> Double { return mixh(a, b, t) }
func shade(_ c: Double, _ k: Double) -> Double { return k < 0 ? mixh(c, RGBA(0, 0, 0, 1), -k) : mixh(c, RGBA(255, 255, 255, 1), k) }
func rgba(_ c: Double, _ a: Double) -> Double { let p = colParts(c); return RGBA(p.0, p.1, p.2, a) }

// ---------- arrays and strings with their JavaScript names
/// What a missing array element reads as, where JavaScript would say undefined.
protocol JSDefault { static var jsDefault: Self { get } }
extension Double: JSDefault { static var jsDefault: Double { return 0 } }
extension String: JSDefault { static var jsDefault: String { return "" } }
extension Bool: JSDefault { static var jsDefault: Bool { return false } }
extension Ent: JSDefault { static var jsDefault: Ent { return NIL } }
extension Cv: JSDefault { static var jsDefault: Cv { return NOCV } }
extension Array: JSDefault { static var jsDefault: [Element] { return [] } }
@inline(__always) func ii(_ d: Double) -> Int { return d.isFinite ? Int(max(-1e15, min(1e15, d))) : 0 }
extension Array where Element: JSDefault {
    subscript(_ i: Double) -> Element {
        get { let k = ii(i); return k >= 0 && k < count ? self[k] : Element.jsDefault }
        set { let k = ii(i); if k >= 0 && k < count { self[k] = newValue } else if k == count { append(newValue) } }
    }
    @discardableResult mutating func shift() -> Element { return isEmpty ? Element.jsDefault : removeFirst() }
    @discardableResult mutating func pop() -> Element { return isEmpty ? Element.jsDefault : removeLast() }
}
func pick<T: JSDefault>(_ a: [T]) -> T { return a.isEmpty ? T.jsDefault : a[Swift.min(a.count - 1, Int(rnd01() * Double(a.count)))] }
extension Array {
    subscript(_ i: Double) -> Element {
        get { return self[ii(i)] }
        set { self[ii(i)] = newValue }
    }
    var length: Double {
        get { return Double(count) }
        set { let n = Swift.max(0, ii(newValue)); if n < count { removeLast(count - n) } }
    }
    func jfilter(_ f: (Element) -> Bool) -> [Element] { return filter(f) }
    func jfilter(_ f: (Element, Double) -> Bool) -> [Element] { var o: [Element] = []; for (i, e) in enumerated() where f(e, Double(i)) { o.append(e) }; return o }
    func jmap<T>(_ f: (Element) -> T) -> [T] { return map(f) }
    func jmap<T>(_ f: (Element, Double) -> T) -> [T] { var o: [T] = []; for (i, e) in enumerated() { o.append(f(e, Double(i))) }; return o }
    func jsome(_ f: (Element) -> Bool) -> Bool { return contains(where: f) }
    func jevery(_ f: (Element) -> Bool) -> Bool { return allSatisfy(f) }
    func jforEach(_ f: (Element) -> Void) { for e in self { f(e) } }
    func jforEach(_ f: (Element, Double) -> Void) { for (i, e) in enumerated() { f(e, Double(i)) } }
    func jfindIndex(_ f: (Element) -> Bool) -> Double { if let i = firstIndex(where: f) { return Double(i) }; return -1 }
    func jsort(_ f: (Element, Element) -> Double) -> [Element] { return sorted { f($0, $1) < 0 } }
    mutating func splice(_ i: Double, _ n: Double) { let a = ii(i), k = Swift.min(ii(n), count - a); if a >= 0 && k > 0 { removeSubrange(a..<(a + k)) } }
    mutating func splice(_ i: Double, _ n: Double, _ e: Element) { splice(i, n); insert(e, at: Swift.max(0, Swift.min(ii(i), count))) }
    func slice(_ a: Double, _ b: Double = 1e9) -> [Element] {
        let n = count, s = Swift.max(0, a < 0 ? n + ii(a) : ii(a)), e = Swift.min(n, b < 0 ? n + ii(b) : (b >= 1e9 ? n : ii(b)))
        return s < e ? Array(self[s..<e]) : []
    }
    func slice() -> [Element] { return self }
    func concat(_ o: [Element]) -> [Element] { return self + o }
    func jreverse() -> [Element] { return reversed() }
    func jreduce(_ f: (Double, Element) -> Double, _ i: Double) -> Double { var a = i; for e in self { a = f(a, e) }; return a }
}
extension Array where Element: Equatable {
    func jincludes(_ e: Element) -> Bool { return contains(e) }
    func jindexOf(_ e: Element) -> Double { if let i = firstIndex(of: e) { return Double(i) }; return -1 }
}
extension Array where Element == Ent {
    func jfind(_ f: (Ent) -> Bool) -> Ent { return first(where: f) ?? NIL }
    func jincludes(_ e: Ent) -> Bool { return contains { $0 === e } }
    func jindexOf(_ e: Ent) -> Double { if let i = firstIndex(where: { $0 === e }) { return Double(i) }; return -1 }
}
extension Array where Element == String {
    func join(_ s: String = ",") -> String { return joined(separator: s) }
    func jfind(_ f: (String) -> Bool) -> String { return first(where: f) ?? "" }
}
extension Array where Element == Double {
    func jfind(_ f: (Double) -> Bool) -> Double { return first(where: f) ?? 0 }
}
extension String {
    var length: Double { return Double(count) }
    subscript(_ i: Double) -> String { return charAt(i) }
    func startsWith(_ s: String) -> Bool { return hasPrefix(s) }
    func endsWith(_ s: String) -> Bool { return hasSuffix(s) }
    func includes(_ s: String) -> Bool { return contains(s) }
    func toLowerCase() -> String { return lowercased() }
    func toUpperCase() -> String { return uppercased() }
    func split(_ s: String) -> [String] { return s == "" ? map { String($0) } : components(separatedBy: s) }
    func charAt(_ i: Double) -> String { let k = ii(i); return k >= 0 && k < count ? String(self[index(startIndex, offsetBy: k)]) : "" }
    func slice(_ a: Double, _ b: Double = 1e9) -> String {
        let n = count, s = Swift.max(0, a < 0 ? n + Int(a) : Int(a)), e = Swift.min(n, b < 0 ? n + Int(b) : (b >= 1e9 ? n : Int(b)))
        return s < e ? String(self[index(startIndex, offsetBy: s)..<index(startIndex, offsetBy: e)]) : ""
    }
    func trim() -> String { return trimmingCharacters(in: .whitespacesAndNewlines) }
    func replace(_ a: String, _ b: String) -> String { return replacingOccurrences(of: a, with: b) }
    func padStart(_ n: Double, _ p: String = " ") -> String { var s = self; while s.count < Int(n) { s = p + s }; return s }
}

/// A table of numbers by name; a name not in it reads as nought.
final class NumMap {
    var d: [String: Double] = [:]
    var order: [String] = []
    subscript(_ k: String) -> Double {
        get { return d[k] ?? 0 }
        set { if d[k] == nil { order.append(k) }; d[k] = newValue }
    }
    func remove(_ k: String) { d[k] = nil; order.removeAll { $0 == k } }
    func has(_ k: String) -> Bool { return d[k] != nil }
}
func keys(_ m: NumMap) -> [String] { return m.order }
func keys(_ e: Ent) -> [String] { return e.__order }

// ---------- the one object type
let NIL = Ent()
extension Ent {
    static func mk(_ f: (Ent) -> Void) -> Ent { let e = Ent(); f(e); return e }
    subscript(_ k: String) -> Ent {
        get { return __d[k] ?? NIL }
        set { if __d[k] == nil { __order.append(k) }; __d[k] = newValue }
    }
    func has(_ k: String) -> Bool { return __d[k] != nil }
    func remove(_ k: String) { __d[k] = nil; __order.removeAll { $0 == k } }
}
@discardableResult func assign(_ a: Ent, _ rest: Ent...) -> Ent { for o in rest { a.copyFrom(o) }; return a }
extension NumMap {
    static func of(_ p: [(String, Double)]) -> NumMap { let m = NumMap(); for (k, v) in p { m[k] = v }; return m }
}

/// Canvases by name.
final class CvMap {
    var d: [String: Cv] = [:]
    subscript(_ k: String) -> Cv {
        get { return d[k] ?? NOCV }
        set { d[k] = newValue }
    }
}
