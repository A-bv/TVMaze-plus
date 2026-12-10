//
//  ImageDownsamplerTests.swift
//  TVMazeAppTests
//
//  Created by Alexandre Bevilacqua on 10.12.2026.
//

import Testing
import UIKit
@testable import TVMazeApp

@MainActor
struct ImageDownsamplerTests {
    @Test func image_decodesTheSmallestSizeThatFillsTheFrame() async throws {
        let image = try #require(await ImageDownsampler.image(from: makePNG(width: 400, height: 200), filling: CGSize(width: 100, height: 100)))

        #expect(image.size == CGSize(width: 200, height: 100))
    }

    @Test func image_neverEnlargesAPicture() async throws {
        let image = try #require(await ImageDownsampler.image(from: makePNG(width: 400, height: 200), filling: CGSize(width: 1000, height: 1000)))

        #expect(image.size == CGSize(width: 400, height: 200))
    }

    @Test func image_returnsNilForDataThatIsNotAPicture() async {
        #expect(await ImageDownsampler.image(from: Data("not a picture".utf8), filling: CGSize(width: 100, height: 100)) == nil)
    }
}

extension ImageDownsamplerTests {
    private func makePNG(width: CGFloat, height: CGFloat) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format)
        return renderer.pngData { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }
}
