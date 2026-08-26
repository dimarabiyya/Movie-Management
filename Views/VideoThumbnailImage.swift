//
//  VideoThumbnailImage.swift
//  Semar_Pustaka
//
//  Created by Dimitry on 27/08/26.
//

import SwiftUI

struct VideoThumbnailImage: View {
    let thumbnailPath: String
    let fallbackColors: [Color]
    var height: CGFloat = 100
    var iconSize: CGFloat = 32

    var body: some View {
        if let nsImage = loadThumbnail() {
            Image(nsImage: nsImage)
                .resizable()
                .aspectRatio(contentMode: .fill) // Menjaga proporsi asli gambar
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: height, maxHeight: height) // Memaksa lebar mengembang penuh
                .clipped() // Gunting sisa gambar yang meluber
        } else {
            LinearGradient(colors: fallbackColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: height, maxHeight: height)
                .overlay(
                    Image(systemName: "film.fill")
                        .font(.system(size: iconSize))
                        .foregroundColor(.white.opacity(0.85))
                )
        }
    }

    private func loadThumbnail() -> NSImage? {
        guard !thumbnailPath.isEmpty else { return nil }
        let documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return NSImage(contentsOf: documentDirectory.appendingPathComponent(thumbnailPath))
    }
}
