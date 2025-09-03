//
//  NetworkService.swift
//  GalleryApp
//
//  Created by Jay Odedara on 02/09/25.
//

import Foundation

class NetworkService {
    static let shared = NetworkService()
    private init() {}
    
    enum NetworkError: Error {
        case invalidURL
        case noData
        case decodingFailed
    }
    
    func fetchImages(page: Int, limit: Int = 20, completion: @escaping (Result<[ImageItem], Error>) -> Void) {
        let urlString = "https://picsum.photos/v2/list?page=\(page)&limit=\(limit)"
        
        guard let url = URL(string: urlString) else {
            completion(.failure(NetworkError.invalidURL))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NetworkError.noData))
                return
            }
            
            do {
                let images = try JSONDecoder().decode([ImageItem].self, from: data)
                completion(.success(images))
            } catch {
                print("Decoding failed: \(error.localizedDescription)")
                completion(.failure(NetworkError.decodingFailed))
            }
        }.resume()
    }
}
