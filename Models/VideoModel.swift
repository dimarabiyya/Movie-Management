//
//  VideoModel.swift
//  Semar_Pustaka
//
//  Created by Dimitry on 27/08/26.
//

import Foundation

struct VideoModel: Identifiable {
    let id: Int
    var title: String
    var description: String
    var genre: String
    var director: String
    var videoPath: String
    var averageRating: Double
    var kelas: String
    var creators: String
    var kodeVideo: String
    var thumbnailPath: String
}
