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
}

enum TerrainBuilder {
    static let span = 6                 // picture tiles across, so the view reaches well past the screen
    static let grid = 161               // ground points across the mesh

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

    struct Built {
        let scene: SCNScene
        let size: Float
        let lowest: Float
        let highest: Float
    }

    static func build(_ place: TerrainPlace, topo: Bool, tall: Float) async -> Built? {
        let z = max(9, min(16, Int(place.zoom.rounded())))
        let n = Double(1 << z)
        // Centred on the track when there is one, otherwise on the middle of the map.
        var middleSpot = place.center
        if place.track.count > 1 {
            let lats = place.track.map { $0.latitude }, lons = place.track.map { $0.longitude }
            middleSpot = CLLocationCoordinate2D(latitude: (lats.min()! + lats.max()!) / 2, longitude: (lons.min()! + lons.max()!) / 2)
        }
        let c = world(middleSpot)
        let x0 = Int(floor(c.x * n)) - span / 2, y0 = Int(floor(c.y * n)) - span / 2
        let wx0 = Double(x0) / n, wy0 = Double(y0) / n, side = Double(span) / n
        let template = topo ? "https://basemap.nationalmap.gov/arcgis/rest/services/USGSTopo/MapServer/tile/{z}/{y}/{x}"
                            : "https://basemap.nationalmap.gov/arcgis/rest/services/USGSImageryOnly/MapServer/tile/{z}/{y}/{x}"
        async let picture = picture(template, z: z, x0: x0, y0: y0)
        async let land = heights(z: min(z, 14), x0: wx0, y0: wy0, x1: wx0 + side, y1: wy0 + side)
        let (image, h) = await (picture, land)
        guard let image, !h.tiles.isEmpty else { return nil }

        // Metres for one unit of tile space at this latitude.
        let perUnit = 40_075_016.686 * cos(place.center.latitude * .pi / 180)
        let size = Float(side * perUnit)
        func spot(_ wx: Double, _ wy: Double, lift: Float = 0) -> SCNVector3 {
            SCNVector3(Float((wx - wx0 - side / 2) * perUnit), h.metres(wx, wy) * tall + lift, Float((wy - wy0 - side / 2) * perUnit))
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
        let skin = SCNMaterial()
        skin.diffuse.contents = image
        skin.diffuse.mipFilter = .linear
        skin.lightingModel = .lambert
        ground.materials = [skin]

        let scene = SCNScene()
        scene.background.contents = UIColor(red: 0.62, green: 0.78, blue: 0.93, alpha: 1)
        // Haze that fades the far edge of the ground into the sky, so there is no hard line at the horizon.
        scene.fogColor = UIColor(red: 0.62, green: 0.78, blue: 0.93, alpha: 1)
        scene.fogStartDistance = CGFloat(size) * 0.45
        scene.fogEndDistance = CGFloat(size) * 1.2
        scene.rootNode.addChildNode(SCNNode(geometry: ground))

        let sun = SCNNode()
        sun.light = SCNLight()
        sun.light?.type = .directional
        sun.light?.intensity = 750
        sun.eulerAngles = SCNVector3(-Float.pi / 3.2, -Float.pi / 4, 0)    // low from the south-west, so ridges cast relief
        scene.rootNode.addChildNode(sun)
        let fill = SCNNode()
        fill.light = SCNLight()
        fill.light?.type = .ambient
        fill.light?.intensity = 420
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
            scene.rootNode.addChildNode(SCNNode(geometry: ribbon))
        }

        // Pins: saved places in orange, you in blue. Each is a post with a ball on top so it reads from far away.
        func pin(_ c: CLLocationCoordinate2D, color: UIColor) {
            let w = world(c)
            guard w.x > wx0, w.x < wx0 + side, w.y > wy0, w.y < wy0 + side else { return }
            let base = spot(w.x, w.y), rise = size / 60, r = size / 260
            let post = SCNCylinder(radius: CGFloat(r / 4), height: CGFloat(rise))
            let ball = SCNSphere(radius: CGFloat(r))
            for g in [post, ball] as [SCNGeometry] {
                let m = SCNMaterial(); m.diffuse.contents = color; m.lightingModel = .constant; g.materials = [m]
            }
            let postNode = SCNNode(geometry: post); postNode.position = SCNVector3(base.x, base.y + rise / 2, base.z)
            let ballNode = SCNNode(geometry: ball); ballNode.position = SCNVector3(base.x, base.y + rise, base.z)
            scene.rootNode.addChildNode(postNode); scene.rootNode.addChildNode(ballNode)
        }
        for p in place.pins { pin(p, color: UIColor(red: 0.95, green: 0.55, blue: 0.10, alpha: 1)) }
        if let here = place.here { pin(here, color: UIColor(red: 0.15, green: 0.45, blue: 0.95, alpha: 1)) }

        // The camera starts south of the middle, high up and looking north over the ground.
        let eye = SCNNode()
        eye.camera = SCNCamera()
        eye.camera?.zNear = Double(max(1, size / 4000))
        eye.camera?.zFar = Double(size * 6)
        eye.camera?.fieldOfView = 55
        let middle = h.metres(c.x, c.y) * tall
        eye.position = SCNVector3(0, middle + size * 0.42, size * 0.62)
        eye.look(at: SCNVector3(0, middle, 0))
        scene.rootNode.addChildNode(eye)

        return Built(scene: scene, size: size, lowest: lowest / tall, highest: highest / tall)
    }
}

struct TerrainView: UIViewRepresentable {
    let scene: SCNScene
    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = .clear
        view.antialiasingMode = .multisampling4X
        view.allowsCameraControl = true
        view.defaultCameraController.interactionMode = .orbitTurntable
        view.defaultCameraController.inertiaEnabled = true
        view.defaultCameraController.maximumVerticalAngle = 88
        view.defaultCameraController.minimumVerticalAngle = 2
        view.scene = scene
        view.pointOfView = scene.rootNode.childNodes.first { $0.camera != nil }
        return view
    }
    func updateUIView(_ view: SCNView, context: Context) {
        if view.scene !== scene {
            view.scene = scene
            view.pointOfView = scene.rootNode.childNodes.first { $0.camera != nil }
        }
    }
}

struct Terrain3DScreen: View {
    let place: TerrainPlace
    let close: () -> Void
    @State private var built: TerrainBuilder.Built?
    @State private var failed = false
    @AppStorage("terrainTopo") private var topo = false
    @AppStorage("terrainTall") private var tall = 1.5

    var body: some View {
        ZStack {
            Color(red: 0.62, green: 0.78, blue: 0.93).ignoresSafeArea()
            if let built {
                TerrainView(scene: built.scene).ignoresSafeArea()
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
                    RoundButton(symbol: "xmark", action: close)
                }
                .padding(.horizontal, 12)
                Spacer()
                if let built {
                    Text(String(format: "%.1f mi across  ·  %@–%@ ft  ·  drag to turn, pinch to zoom, two fingers to move",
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
        .task(id: "\(topo)-\(tall)") {
            built = nil; failed = false
            if let made = await TerrainBuilder.build(place, topo: topo, tall: Float(tall)) { built = made } else { failed = true }
        }
    }
}
