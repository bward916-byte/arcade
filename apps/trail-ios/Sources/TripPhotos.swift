import UIKit
import Photos
import CoreLocation

// Pictures from the phone's photo library taken during a trip, put on the track as marked spots so they show on the
// map and pop up in the replay. A photo with no location is placed where the track was at the time it was taken.
enum TripPhotos {
    // Nil when the photo library is not open to the app.
    static func find(for track: Track) async -> [Waypoint]? {
        guard let first = track.points.first?.t, let last = track.points.last?.t, last > first else { return [] }
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        guard status == .authorized || status == .limited else { return nil }
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "creationDate >= %@ AND creationDate <= %@ AND mediaType == %d",
                                        first.addingTimeInterval(-600) as NSDate, last.addingTimeInterval(600) as NSDate, PHAssetMediaType.image.rawValue)
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]
        let assets = PHAsset.fetchAssets(with: options)
        let already = Set((track.marks ?? []).compactMap { $0.t.map { Int($0.timeIntervalSince1970) } })
        var found: [Waypoint] = []
        for i in 0..<min(assets.count, 60) {
            let asset = assets.object(at: i)
            guard let taken = asset.creationDate, !already.contains(Int(taken.timeIntervalSince1970)) else { continue }
            let spot = asset.location?.coordinate ?? place(at: taken, on: track)
            guard let image = await picture(asset), let file = Photos.save(image) else { continue }
            found.append(Waypoint(name: "Photo " + taken.formatted(date: .omitted, time: .shortened), lat: spot.latitude, lon: spot.longitude, t: taken, photo: file))
        }
        return found
    }

    // Where the track was when the picture was taken.
    private static func place(at time: Date, on track: Track) -> CLLocationCoordinate2D {
        let nearest = track.points.min { abs($0.t.timeIntervalSince(time)) < abs($1.t.timeIntervalSince(time)) }
        return nearest?.coordinate ?? CLLocationCoordinate2D()
    }

    private static func picture(_ asset: PHAsset) async -> UIImage? {
        await withCheckedContinuation { done in
            let options = PHImageRequestOptions()
            options.deliveryMode = .highQualityFormat
            options.isNetworkAccessAllowed = true
            options.isSynchronous = false
            PHImageManager.default().requestImage(for: asset, targetSize: CGSize(width: 1600, height: 1600), contentMode: .aspectFit, options: options) { image, _ in
                done.resume(returning: image)
            }
        }
    }
}
