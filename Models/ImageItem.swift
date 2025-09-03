//
//  ImageItem.swift
//  GalleryApp
//
//  Created by Jay Odedara on 02/09/25.
//

import Foundation

struct ImageItem: Codable {
    let id: String
    let url: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case url = "download_url"
    }
}
