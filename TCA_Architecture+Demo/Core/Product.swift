//
//  Product.swift
//  TCA_Architecture+Demo
//
//  Created by Indra on 03/12/26.
//

import Foundation
import ComposableArchitecture

struct Product: Decodable, Identifiable, Equatable, Sendable {
    let id: Int
    let title: String
    let description: String
    let thumbnail: String
    let price: Double
}

struct ProductResponse: Decodable, Sendable {
    let products: [Product]
}
