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
    }

    let url: URL?
    var placeholderIcon = Constants.placeholderIcon
    /// Shows the whole picture on the right, and nothing until it has loaded.
    var showsWholePicture = false

    @Environment(\.dataSession) private var session
    @Environment(\.displayScale) private var displayScale
    @State private var pixelSize = CGSize.zero
    @State private var image: UIImage?
    @State private var loadedURL: URL?
    @State private var hasFailed = false

    var body: some View {
        Color.clear
            .overlay {
                if showsWholePicture {
                    if let image, loadedURL == url {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .clipShape(.rect(cornerRadius: Constants.wholePictureCornerRadius))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                } else if let image, loadedURL == url {
                    Image(uiImage: image).resizable().scaledToFill()
                } else if hasFailed || url == nil {
                    Image(systemName: placeholderIcon)
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(.quaternary)
                } else {
                    ProgressView()
                }
            }
            .clipped()
            .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                pixelSize = CGSize(width: size.width * displayScale, height: size.height * displayScale)
            }
            .accessibilityHidden(true)
            .task(id: url) {
                await loadImage()
            }
    }

    private func loadImage() async {
        guard let url, url != loadedURL else { return }
        hasFailed = false

        do {
            let (data, _) = try await session.data(for: URLRequest(url: url))
            image = await decodedImage(from: data)
            loadedURL = url
            hasFailed = image == nil
        } catch {
            hasFailed = !Task.isCancelled
        }
    }

    private func decodedImage(from data: Data) async -> UIImage? {
        guard pixelSize != .zero else {
            return await UIImage(data: data)?.byPreparingForDisplay()
        }
        return await ImageDownsampler.image(from: data, filling: pixelSize)
    }
}
