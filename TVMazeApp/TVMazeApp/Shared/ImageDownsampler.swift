//
//  ImageDownsampler.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.12.2026.
//

import ImageIO
import UIKit

enum ImageDownsampler {
    @concurrent
    nonisolated static func image(from data: Data, filling pixelSize: CGSize) async -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int,
              width > 0, height > 0 else {
            return nil
        }
        let fillScale = min(1, max(pixelSize.width / CGFloat(width), pixelSize.height / CGFloat(height)))
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: (CGFloat(max(width, height)) * fillScale).rounded(.up)
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return UIImage(cgImage: image)
    }
}
