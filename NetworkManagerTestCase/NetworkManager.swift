//
//  NetworkManager.swift
//  NetworkManagerTestCase
//
//  Created by Muneesh on 09/12/25.
//

import Foundation

protocol URLSessionProtocol {
    func dataTask(with url: URL, completionHandler: @escaping (Data?, URLResponse?, Error?) -> Void) -> URLSessionDataTask
}

extension URLSession: URLSessionProtocol {
    
}

class NetworkManager {
    // Use the PROTOCOL type, not URLSession directly
    private let session: URLSessionProtocol
    
    //  Inject the session through the initializer
      // Default value = real URLSession for production
    init(session: URLSessionProtocol = URLSession.shared) {
        self.session = session
    }
    
    func fetchUsers<T: Decodable>(completion: @escaping (Result<T, Error>) -> Void) {
        let url = URL(string: "https://api.example.com/users")!
        
        //  Use 'session' (could be real OR mock)
        session.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NSError(domain: "No data", code: 0)))
                return
            }
            
            do {
                let users = try JSONDecoder().decode(T.self, from: data)
                completion(.success(users))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}


// MARK: - Create a Fake session for Testing

class MockUrlSession: URLSessionProtocol {
    // Properties to control what the mock returns
    var mockData: Data?
    var mockResponse: URLResponse?
    var mockError: Error?
    
    func dataTask(with url: URL, completionHandler: @escaping (Data?, URLResponse?, Error?) -> Void) -> URLSessionDataTask {
        // Instead of making a real network call,
        // immediately call the completion handler with our mock data
        completionHandler(mockData, mockResponse, mockError)
        
        // We need to return a URLSessionDataTask
        // This is a dummy one (not used in tests)
        return URLSession.shared.dataTask(with: url)
    }
}


struct User: Decodable {
    let id: Int
    let name: String
    let email: String
}
