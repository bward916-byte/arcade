import SwiftUI
import PhotosUI
import UIKit

// Photos added to a post or a comment: a Photo button, the chosen pictures with a button to take one off, and the upload.
enum Pics {
    static func shrink(_ image: UIImage) -> UIImage {
        let long = max(image.size.width, image.size.height), k = min(1, 1280 / max(long, 1))
        let size = CGSize(width: max(1, image.size.width * k), height: max(1, image.size.height * k))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
    }

    // Sends each picture and returns the ids the post or comment keeps.
    static func upload(_ images: [UIImage]) async throws -> [String] {
        var ids: [String] = []
        for picture in images { if let jpeg = picture.jpegData(compressionQuality: 0.8) { ids.append(try await Site.uploadPhoto(jpeg)) } }
        return ids
    }
}

// Just the photo button, for the one-line comment box. The chosen pictures show in a PhotoAdder above it.
struct PhotoIcon: View {
    @Binding var images: [UIImage]
    var limit = 2
    @State private var picked: [PhotosPickerItem] = []

    var body: some View {
        if images.count < limit {
            PhotosPicker(selection: $picked, maxSelectionCount: limit - images.count, matching: .images) {
                Image(systemName: "photo").font(.system(size: 18, weight: .semibold)).foregroundColor(Look.soft).frame(width: 36, height: 40).contentShape(Rectangle())
            }
            .accessibilityLabel("Add a photo")
            .onChange(of: picked) { items in
                guard !items.isEmpty else { return }
                Task {
                    for item in items {
                        if images.count >= limit { break }
                        if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) { images.append(Pics.shrink(image)) }
                    }
                    picked = []
                }
            }
        }
    }
}

struct PhotoAdder: View {
    @Binding var images: [UIImage]
    var limit = 3
    @State private var picked: [PhotosPickerItem] = []

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if images.count < limit {
                PhotosPicker(selection: $picked, maxSelectionCount: limit - images.count, matching: .images) {
                    HStack(spacing: 6) { Image(systemName: "photo.on.rectangle.angled"); Text("Photo") }
                }
                .buttonStyle(SoftButton())
                .onChange(of: picked) { items in
                    guard !items.isEmpty else { return }
                    Task {
                        for item in items {
                            if images.count >= limit { break }
                            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) { images.append(Pics.shrink(image)) }
                        }
                        picked = []
                    }
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(images.enumerated()), id: \.offset) { n, image in
                        Image(uiImage: image).resizable().scaledToFill().frame(width: 72, height: 72)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(alignment: .topTrailing) {
                                Button { images.remove(at: n) } label: {
                                    Image(systemName: "xmark").font(.caption2.weight(.heavy)).foregroundColor(.white)
                                        .frame(width: 22, height: 22).background(Color.black.opacity(0.75)).clipShape(Circle())
                                }
                                .padding(3)
                                .accessibilityLabel("Take off photo \(n + 1)")
                            }
                    }
                }
            }
        }
    }
}

// The photos on a comment, under its words, like Facebook. Ones still being checked show only on the phone that sent them.
struct CommentPhotos: View {
    let reply: Reply
    @State private var zoom: ZoomPhoto?

    var body: some View {
        if !reply.local.isEmpty || !reply.photos.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Array(reply.local.enumerated()), id: \.offset) { _, image in
                        Button { zoom = ZoomPhoto(id: "", image: image) } label: { tile(Image(uiImage: image)) }.buttonStyle(PressStyle()).accessibilityLabel("Photo")
                    }
                    ForEach(reply.photos, id: \.self) { id in
                        AsyncImage(url: Site.photo(id)) { phase in
                            if let image = phase.image {
                                Button { zoom = ZoomPhoto(id: id, image: nil) } label: { tile(image) }.buttonStyle(PressStyle()).accessibilityLabel("Photo")
                            }
                        }
                    }
                }
            }
            .sheet(item: $zoom) { ZoomView(photo: $0) }
        }
    }

    private func tile(_ image: Image) -> some View {
        image.resizable().scaledToFill().frame(width: 180, height: 180).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
