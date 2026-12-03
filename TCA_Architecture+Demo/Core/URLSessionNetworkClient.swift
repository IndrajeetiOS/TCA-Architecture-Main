//
//  URLSessionNetworkClient.swift
//  TCA_Architecture+Demo
//
//  Created by Indra on 03/12/26.
//

import Foundation

protocol NetworkClientProtocol: Sendable {
    func request<T: Decodable & Sendable>(
        _ url: URL,
        method: HTTPMethod,
        body: Data?
    ) async throws -> T
}

enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

struct URLSessionNetworkClient: NetworkClientProtocol {
    let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func request<T>(_ url: URL, method: HTTPMethod, body: Data?) async throws -> T where T : Decodable, T : Sendable {
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.httpBody = body
        
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )
        
        do{
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw ProductAPIError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw ProductAPIError.serverError(httpResponse.statusCode)
            }
            
            return try JSONDecoder().decode(T.self, from: data)
            
        } catch let error as ProductAPIError {
            throw error
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            throw ProductAPIError.networkError(error.localizedDescription)
        }
    }
}
