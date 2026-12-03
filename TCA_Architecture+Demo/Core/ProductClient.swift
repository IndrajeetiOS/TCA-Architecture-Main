//
//  ProductClient.swift
//  TCA_Architecture+Demo
//
//  Created by Indra on 03/12/26.
//

import Foundation
import ComposableArchitecture

enum ProductAPIError: Error, Equatable, Sendable {
    case invalidURL
    case invalidResponse
    case serverError(Int)
    case requestFailed(String)
    case networkError(String)
}

struct ProductClient: Sendable {
    var fetchProducts: @Sendable () async throws -> [Product]
}

extension ProductClient: DependencyKey {
    
    static let liveValue = Self {
        
        let network = URLSessionNetworkClient()
        
        let url = URL(
            string: "https://dummyjson.com/products"
        )!
        
        let response: ProductResponse =
        try await network.request(
            url,
            method: .get,
            body: nil
        )
        
        return response.products
    }
}

extension DependencyValues {
    var productClient: ProductClient {
        get { self[ProductClient.self] }
        set { self[ProductClient.self] = newValue }
    }
}
