//
//  FullscreenVideoPlayer.swift
//  Semar_Pustaka
//
//  Created by Dimitry on 27/08/26.
//

import SwiftUI
import AVKit

struct FullscreenVideoPlayer: View {
    var player: AVPlayer
    
    var body: some View {
      
        VideoPlayer(player: player)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
