//
//  ThumbnailGenerator.swift
//  Semar_Pustaka
//
//  Created by Dimitry on 27/08/26.
//

import SwiftUI
import AVFoundation
import AppKit

func generateThumbnail(forVideoNamed videoFilename: String) -> String? {
    let documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    let videoURL = documentDirectory.appendingPathComponent(videoFilename)
    let asset = AVAsset(url: videoURL)
    let generator = AVAssetImageGenerator(asset: asset)
    
    generator.appliesPreferredTrackTransform = true
    let time = CMTime(seconds: 1, preferredTimescale: 60) // Mengambil frame di detik ke-1
    
    do {
        let cgImage = try generator.copyCGImage(at: time, actualTime: nil)
        let nsImage = NSImage(cgImage: cgImage, size: NSSize(width: CGFloat(cgImage.width), height: CGFloat(cgImage.height)))
        
        guard let tiffData = nsImage.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let jpegData = bitmap.representation(using: .jpeg, properties: [.compressionFactor: 0.8]) else {
            return nil
        }
        
        let thumbFilename = (videoFilename as NSString).deletingPathExtension + "_thumb.jpg"
        let thumbURL = documentDirectory.appendingPathComponent(thumbFilename)
        try jpegData.write(to: thumbURL)
        
        return thumbFilename
    } catch {
        print("Gagal membuat thumbnail otomatis: \(error)")
        return nil
    }
}
