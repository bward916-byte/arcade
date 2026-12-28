import SwiftUI
import SceneKit
import CoreLocation

// A 3D view of the ground around the map's centre, built on the phone: the free elevation tiles give the shape,
// USGS satellite or topo tiles are laid over it, and the track and pins are drawn on top.
// Everything works in Web Mercator tile space (0...1 across the world), then is turned into metres.
struct TerrainPlace {
    let center: CLLocationCoordinate2D
    let zoom: Double
    let track: [CLLocationCoordinate2D]
    let pins: [CLLocationCoordinate2D]
    let here: CLLocationCoordinate2D?
    var pinNames: [String] = []
}

enum TerrainBuilder {
    static let span = 8                 // picture tiles across: about three screens wide, two zoom levels sharper than the map
    static let grid = 181               // ground points across the mesh

    static func world(_ c: CLLocationCoordinate2D) -> (x: Double, y: Double) {
        let lat = max(-85, min(85, c.latitude)) * .pi / 180
        return ((c.longitude + 180) / 360, (1 - log(tan(lat) + 1 / cos(lat)) / .pi) / 2)
    }

    static func fetch(_ template: String, z: Int, x: Int, y: Int) async -> CGImage? {
        let address = template.replacingOccurrences(of: "{z}", with: "\(z)").replacingOccurrences(of: "{x}", with: "\(x)").replacingOccurrences(of: "{y}", with: "\(y)")
        guard let url = URL(string: address) else { return nil }
        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad
        guard let (data, response) = try? await URLSession.shared.data(for: request), (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return UIImage(data: data)?.cgImage
    }

    // The picture: span x span tiles stitched into one texture.
    static func template(topo: Bool) -> String {
        topo ? "https://basemap.nationalmap.gov/arcgis/rest/services/USGSTopo/MapServer/tile/{z}/{y}/{x}"
             : "https://basemap.nationalmap.gov/arcgis/rest/services/USGSImageryOnly/MapServer/tile/{z}/{y}/{x}"
    }

    static func picture(_ template: String, z: Int, x0: Int, y0: Int) async -> UIImage? {
        var tiles: [Int: CGImage] = [:]
        await withTaskGroup(of: (Int, CGImage?).self) { group in
            for j in 0..<span { for i in 0..<span {
                group.addTask { (j * span + i, await fetch(template, z: z, x: x0 + i, y: y0 + j)) }
            } }
            for await (k, image) in group { if let image { tiles[k] = image } }
        }
        guard !tiles.isEmpty else { return nil }
        let side = CGFloat(span * 256)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { ctx in
            UIColor(red: 0.85, green: 0.80, blue: 0.68, alpha: 1).setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: side, height: side))
            for (k, image) in tiles {
                UIImage(cgImage: image).draw(in: CGRect(x: CGFloat(k % span) * 256, y: CGFloat(k / span) * 256, width: 256, height: 256))
            }
        }
    }

    // Ground heights in metres, read from the elevation tiles that cover the area.
    struct Heights {
        let z: Int
        var tiles: [String: [Float]] = [:]

        func metres(_ wx: Double, _ wy: Double) -> Float {
            let n = Double(1 << z)
            let px = wx * n * 256 - 0.5, py = wy * n * 256 - 0.5
            func at(_ x: Int, _ y: Int) -> Float {
                guard let t = tiles["\(Int(floor(Double(x) / 256)))/\(Int(floor(Double(y) / 256)))"] else { return 0 }
                return t[((y % 256 + 256) % 256) * 256 + ((x % 256 + 256) % 256)]
            }
            let x = Int(floor(px)), y = Int(floor(py))
            let fx = Float(px - Double(x)), fy = Float(py - Double(y))
            let top = at(x, y) * (1 - fx) + at(x + 1, y) * fx
            let bottom = at(x, y + 1) * (1 - fx) + at(x + 1, y + 1) * fx
            return top * (1 - fy) + bottom * fy
        }
    }

    static func heights(z: Int, x0: Double, y0: Double, x1: Double, y1: Double) async -> Heights {
        var result = Heights(z: z)
        let n = Double(1 << z)
        let tx0 = Int(floor(x0 * n)), tx1 = Int(floor(x1 * n)), ty0 = Int(floor(y0 * n)), ty1 = Int(floor(y1 * n))
        await withTaskGroup(of: (String, [Float]?).self) { group in
            for ty in ty0...ty1 { for tx in tx0...tx1 {
                group.addTask {
                    guard let image = await fetch(Elevation.tiles, z: z, x: tx, y: ty) else { return ("\(tx)/\(ty)", nil) }
                    var px = [UInt8](repeating: 0, count: 256 * 256 * 4)
                    guard let ctx = CGContext(data: &px, width: 256, height: 256, bitsPerComponent: 8, bytesPerRow: 1024, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return ("\(tx)/\(ty)", nil) }
                    ctx.interpolationQuality = .none
                    ctx.draw(image, in: CGRect(x: 0, y: 0, width: 256, height: 256))
                    var out = [Float](repeating: 0, count: 256 * 256)
                    for i in 0..<(256 * 256) {
                        out[i] = Float(px[i * 4]) * 256 + Float(px[i * 4 + 1]) + Float(px[i * 4 + 2]) / 256 - 32768
                    }
                    return ("\(tx)/\(ty)", out)
                }
            } }
            for await (key, values) in group { if let values { result.tiles[key] = values } }
        }
        return result
    }

    // What the screen keeps hold of, so the picture, the height and the camera can change without building again.
    final class Built {
        let scene = SCNScene()
        let land = SCNNode()            // the ground and the track; stretched upward for the height setting
        let skin = SCNMaterial()
        let eye = SCNNode()
        var posts: [(node: SCNNode, ground: Float, up: Float)] = []     // pins and their names, kept upright and unstretched
        var size: Float = 0
        var lowest: Float = 0
        var highest: Float = 0
        var middle: Float = 0           // ground height at the centre, in metres
        var z = 0, x0 = 0, y0 = 0       // which picture tiles cover the ground

        func setTall(_ tall: Float) {
            land.scale = SCNVector3(1, tall, 1)
            for p in posts { p.node.position.y = p.ground * tall + p.up }
        }

        // The starting view: south of the middle, looking north and down, close enough that the ground fills the screen.
        func aim(_ tall: Float) {
            eye.position = SCNVector3(0, middle * tall + size * 0.30, size * 0.34)
            eye.look(at: SCNVector3(0, middle * tall, -size * 0.04))
        }
    }

    // A pin's name on a small dark plate that always faces the camera.
    static func tag(_ text: String, height: Float) -> SCNNode {
        let font = UIFont.systemFont(ofSize: 34, weight: .bold)
        let words = String(text.prefix(18)) as NSString
        let w = words.size(withAttributes: [.font: font])
        let box = CGSize(width: ceil(w.width) + 28, height: ceil(w.height) + 12)
        let image = UIGraphicsImageRenderer(size: box).image { _ in
            UIColor(white: 0.1, alpha: 0.8).setFill()
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: box), cornerRadius: box.height / 2).fill()
            words.draw(at: CGPoint(x: 14, y: 6), withAttributes: [.font: font, .foregroundColor: UIColor.white])
        }
        let plate = SCNPlane(width: CGFloat(height) * box.width / box.height, height: CGFloat(height))
        let m = SCNMaterial()
        m.diffuse.contents = image
        m.lightingModel = .constant
        m.isDoubleSided = true
        plate.materials = [m]
        let node = SCNNode(geometry: plate)
        node.constraints = [SCNBillboardConstraint()]
        return node
    }

    static func build(_ place: TerrainPlace, topo: Bool, tall: Float) async -> Built? {
        var fit = max(10, min(16, Int(place.zoom.rounded()) + 2))
        // Centred on the track when there is one, otherwise on the middle of the map.
        var middleSpot = place.center
        if place.track.count > 1 {
            let lats = place.track.map { $0.latitude }, lons = place.track.map { $0.longitude }
            middleSpot = CLLocationCoordinate2D(latitude: (lats.min()! + lats.max()!) / 2, longitude: (lons.min()! + lons.max()!) / 2)
            // Pulled back until the whole track fits.
            let a = world(CLLocationCoordinate2D(latitude: lats.max()!, longitude: lons.min()!))
            let b = world(CLLocationCoordinate2D(latitude: lats.min()!, longitude: lons.max()!))
            let reach = max(b.x - a.x, b.y - a.y) * 1.25
            while fit > 9, Double(span) / Double(1 << fit) < reach { fit -= 1 }
        }
        let z = fit
        let n = Double(1 << z)
        let c = world(middleSpot)
        let x0 = Int((c.x * n - Double(span) / 2).rounded()), y0 = Int((c.y * n - Double(span) / 2).rounded())
        let wx0 = Double(x0) / n, wy0 = Double(y0) / n, side = Double(span) / n
        async let picture = picture(template(topo: topo), z: z, x0: x0, y0: y0)
        async let land = heights(z: min(14, max(8, z - 2)), x0: wx0, y0: wy0, x1: wx0 + side, y1: wy0 + side)
        let (image, h) = await (picture, land)
        guard let image, !h.tiles.isEmpty else { return nil }

        let made = Built()
        made.z = z; made.x0 = x0; made.y0 = y0
        // Metres for one unit of tile space at this latitude.
        let perUnit = 40_075_016.686 * cos(middleSpot.latitude * .pi / 180)
        let size = Float(side * perUnit)
        made.size = size
        // True heights here; the height setting stretches the whole ground afterwards.
        func spot(_ wx: Double, _ wy: Double, lift: Float = 0) -> SCNVector3 {
            SCNVector3(Float((wx - wx0 - side / 2) * perUnit), h.metres(wx, wy) + lift, Float((wy - wy0 - side / 2) * perUnit))
        }

        // The ground mesh.
        var points: [SCNVector3] = [], uv: [CGPoint] = []
        points.reserveCapacity(grid * grid); uv.reserveCapacity(grid * grid)
        var lowest = Float.greatestFiniteMagnitude, highest = -Float.greatestFiniteMagnitude
        for j in 0..<grid { for i in 0..<grid {
            let u = Double(i) / Double(grid - 1), v = Double(j) / Double(grid - 1)
            let p = spot(wx0 + u * side, wy0 + v * side)
            lowest = min(lowest, p.y); highest = max(highest, p.y)
            points.append(p); uv.append(CGPoint(x: u, y: v))
        } }
        made.lowest = lowest; made.highest = highest
        var normals = [SCNVector3](repeating: SCNVector3(0, 1, 0), count: grid * grid)
        let step = size / Float(grid - 1)
        for j in 0..<grid { for i in 0..<grid {
            let l = points[j * grid + max(0, i - 1)].y, r = points[j * grid + min(grid - 1, i + 1)].y
            let u = points[max(0, j - 1) * grid + i].y, d = points[min(grid - 1, j + 1) * grid + i].y
            let nx = (l - r) / (2 * step), nz = (u - d) / (2 * step)
            let len = sqrt(nx * nx + 1 + nz * nz)
            normals[j * grid + i] = SCNVector3(nx / len, 1 / len, nz / len)
        } }
        var index: [UInt32] = []
        index.reserveCapacity((grid - 1) * (grid - 1) * 6)
        for j in 0..<(grid - 1) { for i in 0..<(grid - 1) {
            let a = UInt32(j * grid + i), b = a + 1, c = a + UInt32(grid), d = c + 1
            index += [a, c, b, b, c, d]
        } }
        let ground = SCNGeometry(sources: [SCNGeometrySource(vertices: points), SCNGeometrySource(normals: normals), SCNGeometrySource(textureCoordinates: uv)],
                                 elements: [SCNGeometryElement(indices: index, primitiveType: .triangles)])
        made.skin.diffuse.contents = image
        made.skin.diffuse.mipFilter = .linear
        made.skin.lightingModel = .lambert
        ground.materials = [made.skin]

        let scene = made.scene
        scene.background.contents = UIColor(red: 0.62, green: 0.78, blue: 0.93, alpha: 1)
        // A light haze on the far edge only, so the ground in front stays clear and the horizon has no hard line.
        scene.fogColor = UIColor(red: 0.62, green: 0.78, blue: 0.93, alpha: 1)
        scene.fogStartDistance = CGFloat(size) * 0.55
        scene.fogEndDistance = CGFloat(size) * 1.05
        scene.fogDensityExponent = 1.5
        made.land.addChildNode(SCNNode(geometry: ground))
        scene.rootNode.addChildNode(made.land)

        let sun = SCNNode()
        sun.light = SCNLight()
        sun.light?.type = .directional
        sun.light?.intensity = 800
        sun.eulerAngles = SCNVector3(-Float.pi / 3.2, -Float.pi / 4, 0)    // low from the south-west, so ridges cast relief
        scene.rootNode.addChildNode(sun)
        let fill = SCNNode()
        fill.light = SCNLight()
        fill.light?.type = .ambient
        fill.light?.intensity = 480
        scene.rootNode.addChildNode(fill)

        // The track as a ribbon lying just above the ground.
        let inside = place.track.filter { let w = world($0); return w.x > wx0 && w.x < wx0 + side && w.y > wy0 && w.y < wy0 + side }
        if inside.count > 1 {
            let every = max(1, inside.count / 3000)
            let line = stride(from: 0, to: inside.count, by: every).map { inside[$0] }
            let width = max(Float(4), size / 260), lift = max(Float(3), size / 900)
            let pts = line.map { let w = world($0); return spot(w.x, w.y, lift: lift) }
            var verts: [SCNVector3] = [], ids: [UInt32] = []
            for k in 0..<pts.count {
                let a = pts[max(0, k - 1)], b = pts[min(pts.count - 1, k + 1)]
                var dx = b.x - a.x, dz = b.z - a.z
                let len = max(0.001, sqrt(dx * dx + dz * dz)); dx /= len; dz /= len
                let p = pts[k]
                verts.append(SCNVector3(p.x - dz * width / 2, p.y, p.z + dx * width / 2))
                verts.append(SCNVector3(p.x + dz * width / 2, p.y, p.z - dx * width / 2))
                if k > 0 { let s = UInt32((k - 1) * 2); ids += [s, s + 2, s + 1, s + 1, s + 2, s + 3] }
            }
            let ribbon = SCNGeometry(sources: [SCNGeometrySource(vertices: verts)], elements: [SCNGeometryElement(indices: ids, primitiveType: .triangles)])
            let red = SCNMaterial()
            red.diffuse.contents = UIColor(red: 0.95, green: 0.15, blue: 0.10, alpha: 1)
            red.lightingModel = .constant
            red.isDoubleSided = true
            ribbon.materials = [red]
            made.land.addChildNode(SCNNode(geometry: ribbon))
        }

        // Pins: saved places in orange, you in blue. Each is a post with a ball on top and its name above, so it reads from far away.
        func pin(_ c: CLLocationCoordinate2D, color: UIColor, name: String) {
            let w = world(c)
            guard w.x > wx0, w.x < wx0 + side, w.y > wy0, w.y < wy0 + side else { return }
            let base = spot(w.x, w.y), rise = size / 60, r = size / 260
            let post = SCNCylinder(radius: CGFloat(r / 4), height: CGFloat(rise))
            let ball = SCNSphere(radius: CGFloat(r))
            for g in [post, ball] as [SCNGeometry] {
                let m = SCNMaterial(); m.diffuse.contents = color; m.lightingModel = .constant; g.materials = [m]
            }
            let postNode = SCNNode(geometry: post); postNode.position = SCNVector3(base.x, 0, base.z)
            let ballNode = SCNNode(geometry: ball); ballNode.position = SCNVector3(base.x, 0, base.z)
            scene.rootNode.addChildNode(postNode); scene.rootNode.addChildNode(ballNode)
            made.posts.append((postNode, base.y, rise / 2)); made.posts.append((ballNode, base.y, rise))
            if !name.isEmpty {
                let plate = tag(name, height: size / 72)
                plate.position = SCNVector3(base.x, 0, base.z)
                scene.rootNode.addChildNode(plate)
                made.posts.append((plate, base.y, rise + r + size / 70))
            }
        }
        for (i, p) in place.pins.enumerated() {
            pin(p, color: UIColor(red: 0.95, green: 0.55, blue: 0.10, alpha: 1), name: i < place.pinNames.count ? place.pinNames[i] : "")
        }
        if let here = place.here { pin(here, color: UIColor(red: 0.15, green: 0.45, blue: 0.95, alpha: 1), name: "You") }

        made.eye.camera = SCNCamera()
        made.eye.camera?.zNear = Double(max(1, size / 4000))
        made.eye.camera?.zFar = Double(size * 6)
        made.eye.camera?.fieldOfView = 55
        made.middle = h.metres(c.x, c.y)
        scene.rootNode.addChildNode(made.eye)
        made.setTall(tall)
        made.aim(tall)
        return made
    }
}

struct TerrainView: UIViewRepresentable {
    let built: TerrainBuilder.Built
    let tall: Float
    let reset: Int                      // goes up by one each time the view should return to its start
    let turned: (Double) -> Void        // which way the camera faces, in degrees from north

    func makeCoordinator() -> Watcher { Watcher(turned) }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = .clear
        view.antialiasingMode = .multisampling4X
        view.allowsCameraControl = true
        view.defaultCameraController.interactionMode = .orbitTurntable
        view.defaultCameraController.inertiaEnabled = true
        view.defaultCameraController.maximumVerticalAngle = 88
        view.defaultCameraController.minimumVerticalAngle = 2
        view.scene = built.scene
        view.pointOfView = built.eye
        view.defaultCameraController.target = SCNVector3(0, built.middle * tall, 0)
        view.delegate = context.coordinator
        context.coordinator.reset = reset
        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        guard context.coordinator.reset != reset else { return }
        context.coordinator.reset = reset
        built.aim(tall)
        view.pointOfView = built.eye
        view.defaultCameraController.target = SCNVector3(0, built.middle * tall, 0)
    }

    // Tells the screen which way the camera faces, for the north arrow.
    final class Watcher: NSObject, SCNSceneRendererDelegate {
        var reset = 0
        private var last = 999.0
        private let turned: (Double) -> Void
        init(_ turned: @escaping (Double) -> Void) { self.turned = turned }

        func renderer(_ renderer: SCNSceneRenderer, didRenderScene scene: SCNScene, atTime time: TimeInterval) {
            guard let front = renderer.pointOfView?.presentation.worldFront else { return }
            let heading = Double(atan2(front.x, -front.z)) * 180 / .pi
            guard abs(heading - last) > 1 else { return }
            last = heading
            DispatchQueue.main.async { self.turned(heading) }
        }
    }
}

struct Terrain3DScreen: View {
    let place: TerrainPlace
    let close: () -> Void
    @State private var built: TerrainBuilder.Built?
    @State private var failed = false
    @State private var heading = 0.0
    @State private var reset = 0
    @AppStorage("terrainTopo") private var topo = false
    @AppStorage("terrainTall") private var tall = 1.5

    var body: some View {
        ZStack {
            Color(red: 0.62, green: 0.78, blue: 0.93).ignoresSafeArea()
            if let built {
                TerrainView(built: built, tall: Float(tall), reset: reset) { heading = $0 }.ignoresSafeArea()
            } else if failed {
                VStack(spacing: 10) {
                    Image(systemName: "wifi.exclamationmark").font(.largeTitle)
                    Text("Couldn't load the ground here. 3D needs a signal the first time you open a place.").multilineTextAlignment(.center)
                }
                .padding(30)
            } else {
                ProgressView("Building 3D ground…").padding(20).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
            VStack {
                HStack(spacing: 8) {
                    Button { topo.toggle() } label: {
                        Label(topo ? "Topo" : "Satellite", systemImage: topo ? "map.fill" : "globe.americas.fill")
                    }
                    .buttonStyle(Filled(color: Theme.sage))
                    Button { tall = tall >= 3 ? 1 : tall + 0.5 } label: {
                        Label(String(format: "Height ×%.1f", tall), systemImage: "mountain.2.fill")
                    }
                    .buttonStyle(Filled(color: Theme.rust))
                    Spacer()
                    // The arrow points north; a tap puts the view back where it started.
                    Button { reset += 1 } label: {
                        VStack(spacing: 0) {
                            Image(systemName: "arrowtriangle.up.fill").font(.system(size: 13, weight: .bold)).foregroundStyle(Theme.record)
                            Text("N").font(.system(size: 12, weight: .heavy))
                        }
                        .rotationEffect(.degrees(-heading))
                        .frame(width: 46, height: 46)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 0.8))
                    }
                    .buttonStyle(PressStyle())
                    .foregroundStyle(.primary)
                    .accessibilityLabel("North arrow. Tap to reset the view.")
                    RoundButton(symbol: "xmark", action: close)
                }
                .padding(.horizontal, 12)
                Spacer()
                if let built {
                    Text(String(format: "%.1f mi across  ·  %@–%@ ft  ·  drag to turn, pinch to zoom",
                                Double(built.size) / 1609.344,
                                NumberFormatter.localizedString(from: NSNumber(value: Int(built.lowest * 3.28084)), number: .decimal),
                                NumberFormatter.localizedString(from: NSNumber(value: Int(built.highest * 3.28084)), number: .decimal)))
                        .font(.caption).padding(.horizontal, 12).padding(.vertical, 7)
                        .background(.regularMaterial, in: Capsule())
                        .padding(.horizontal, 12).padding(.bottom, 6)
                }
            }
            .padding(.top, 8)
        }
        .task {
            if let made = await TerrainBuilder.build(place, topo: topo, tall: Float(tall)) { built = made } else { failed = true }
        }
        // Switching the picture or the height changes the ground in place; the view stays where it is.
        .onChange(of: topo) { now in
            guard let built else { return }
            Task {
                if let image = await TerrainBuilder.picture(TerrainBuilder.template(topo: now), z: built.z, x0: built.x0, y0: built.y0) {
                    built.skin.diffuse.contents = image
                }
            }
        }
        .onChange(of: tall) { now in built?.setTall(Float(now)) }
    }
}
