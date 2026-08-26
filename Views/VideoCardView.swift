//
//  VideoCardView.swift
//  Semar_Pustaka
//
//  Created by Dimitry on 27/08/26.
//

import SwiftUI

struct VideoCardView: View {
    var video: VideoModel
    @State private var isHovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                // Ukuran poster portrait 2:3
                VideoThumbnailImage(thumbnailPath: video.thumbnailPath, fallbackColors: [Color.nfCard, Color.black], height: 285, iconSize: 40)

                Image(systemName: "play.circle.fill")
                    .font(.system(size: 54))
                    .foregroundColor(isHovering ? .nfRed : .white.opacity(0.85))
                    .scaleEffect(isHovering ? 1.1 : 1.0)
                    .shadow(radius: 6)
            }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(isHovering ? Color.nfRed : Color.clear, lineWidth: 2))

            VStack(alignment: .leading, spacing: 3) {
                Text(video.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(video.genre)
                    .font(.caption)
                    .foregroundColor(.nfGray)
            }
            .padding(.top, 8)
        }
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.15), value: isHovering)
        .onHover { hovering in
            isHovering = hovering
            if hovering { NSCursor.pointingHand.push() } else { NSCursor.pop() }
        }
    }
}
