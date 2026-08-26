//
//  RatingModalView.swift
//  Semar_Pustaka
//
//  Created by Dimitry on 27/08/26.
//

import SwiftUI

struct RatingModalView: View {
    var video: VideoModel
    @Binding var isPresented: Bool
    @State private var selectedScore = 0

    var body: some View {
        VStack(spacing: 20) {
            Text("Beri Rating untuk")
                .font(.headline)
                .foregroundColor(.nfGray)
            
            Text(video.title)
                .font(.title).bold()
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            HStack(spacing: 15) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: star <= selectedScore ? "star.fill" : "star")
                        .resizable()
                        .frame(width: 40, height: 40)
                        .foregroundColor(star <= selectedScore ? .yellow : .nfGray)
                        .onTapGesture { selectedScore = star }
                        .onHover { hovering in
                            if hovering { NSCursor.pointingHand.push() } else { NSCursor.pop() }
                        }
                }
            }
            .padding(.vertical, 10)
            
            HStack(spacing: 20) {
                Button("Batal") { isPresented = false }
                    .buttonStyle(.bordered)
                
                Button("Simpan Rating") {
                    let success = DatabaseManager.shared.addRating(videoId: video.id, scoreValue: selectedScore)
                    if success {
                        isPresented = false
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.nfPurple)
                .disabled(selectedScore == 0)
            }
        }
        .padding(30)
        .frame(width: 400, height: 300)
        .background(Color.nfCard)
    }
}
