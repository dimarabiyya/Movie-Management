//
//  CommentModel.swift
//  Semar_Pustaka
//
//  Created by Dimitry on 27/08/26.
//

import Foundation

struct CommentModel: Identifiable {
let id: Int
let videoId: Int
let userName: String
let commentText: String
let date: Date
    
var formattedDate: String {
let formatter = DateFormatter()
formatter.dateStyle = .medium
formatter.timeStyle = .short
return formatter.string(from: date)
}
}
