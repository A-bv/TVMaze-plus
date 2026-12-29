//
//  PosterView.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 03.11.2026.
//

import SwiftUI

struct PosterView: View {
    private enum Constants {
        static let placeholderIcon = "tv"
        static let wholePictureCornerRadius: CGFloat = 12
        static let placeholderIconOpacity = 0.15
    }

    let url: URL?
    /// A small version of the same picture, shown while the large one loads.
    var previewURL: URL?
    var placeholderIcon = Constants.placeholderIcon
    /// Shows the whole picture on the right, and nothing until it has loaded.
    var showsWholePicture = false
    /// Tells which pictures are on screen, so the shade behind a title only comes with its picture.
    var shownURLs: Binding<Set<URL>>?

    @Environment(\.dataSession) private var session
    @Environment(\.displayScale) private var displayScale
    @State private var pixelSize = CGSize.zero
    @State private var image: UIImage?
    @State private var shownURL: URL?
    @State private var loadedURL: URL?

    private var shownImage: UIImage? { shownURL == url ? image : nil }

    var body: some View {
        Color.clear
            .overlay {
                if showsWholePicture {
                    if let shownImage {
                        Image(uiImage: shownImage)
                            .resizable()
                            .scaledToFit()
                            .clipShape(.rect(cornerRadius: Constants.wholePictureCornerRadius))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                } else {
                    ZStack {
                        Rectangle()
                            .fill(Color.pictureBackdrop.gradient)
                        if let shownImage {
                            Image(uiImage: shownImage).resizable().scaledToFill()
                        } else {
                            Image(systemName: placeholderIcon)
                                .font(.largeTitle)
                                .foregroundStyle(.white.opacity(Constants.placeholderIconOpacity))
                        }
                    }
                }
            }
            .animation(.pictureFade, value: shownURL)
            .clipped()
            .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                pixelSize = CGSize(width: size.width * displayScale, height: size.height * displayScale)
            }
            .accessibilityHidden(true)
            .onChange(of: shownURL == url ? url : nil) { oldURL, newURL in
                if let oldURL { shownURLs?.wrappedValue.remove(oldURL) }
                if let newURL { shownURLs?.wrappedValue.insert(newURL) }
            }
            .task(id: url) {
                await loadImage()
            }
    }

    private func loadImage() async {
        guard let url, url != loadedURL else { return }
        async let largeImage = image(at: url)
        if let previewURL, let preview = await image(at: previewURL) {
            image = preview
            shownURL = url
        }
        guard let largeImage = await largeImage else { return }
        image = largeImage
        shownURL = url
        loadedURL = url
    }

    private func image(at url: URL) async -> UIImage? {
        guard let (data, _) = try? await session.data(for: URLRequest(url: url)) else { return nil }
        return await decodedImage(from: data)
    }

    private func decodedImage(from data: Data) async -> UIImage? {
        guard pixelSize != .zero else {
            return await UIImage(data: data)?.byPreparingForDisplay()
        }
        return await ImageDownsampler.image(from: data, filling: pixelSize)
    }
}
