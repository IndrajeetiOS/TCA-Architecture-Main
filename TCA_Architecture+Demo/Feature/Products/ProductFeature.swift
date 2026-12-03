//
//  ProductFeature.swift
//  TCA_Architecture+Demo
//
//  Created by Indra on 03/12/26.
//

import Foundation
import ComposableArchitecture

enum CancelID: Equatable, Sendable {
    case fetchProducts
}

@Reducer
struct ProductFeature {
    @ObservableState
    struct State: Equatable {
        var products: [Product] = []
        var isLoading = false
        var errorMessage: String?
    }
    
    enum Action: Equatable {
        case onAppear
        case productsResponse(
            Result<[Product], ProductAPIError>
        )
    }
    
    @Dependency(\.productClient)
    var productClient

    var body: some Reducer<ProductFeature.State, ProductFeature.Action> {
        
        Reduce<ProductFeature.State, ProductFeature.Action> { state, action in
            switch action {
                case .onAppear:
                    state.isLoading = true
                    state.errorMessage = nil
                    
                    return .run { [productClient] send in
                        do {
                            let products = try await productClient.fetchProducts()
                            
                            await send(
                                .productsResponse(.success(products))
                            )
                        } catch let error as ProductAPIError {
                            await send(
                                .productsResponse(.failure(error))
                            )
                        } catch {
                            await send(
                                .productsResponse(
                                    .failure(.requestFailed(error.localizedDescription))
                                )
                            )
                        }
                    }
                case let .productsResponse(.success(products)):
                    state.products = products
                    state.isLoading = false
                    return .none
                    
                case let .productsResponse(.failure(error)):
                    state.isLoading = false
                    state.errorMessage = String(describing: error)
                    return .none
            }
        }
    }
}
