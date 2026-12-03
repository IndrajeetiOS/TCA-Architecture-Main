import SwiftUI
import ComposableArchitecture

struct ContentView: View {
    
    let store: StoreOf<ProductFeature>
    
    var body: some View {
        NavigationStack{
            Group {
                if store.isLoading {
                    ProgressView("Loading products...")
                } else if let error = store.errorMessage {
                    retryView(message: error)
                } else {
                    List(store.products) { product in
                        itemView(product)
                    }
                }
            }
            .navigationTitle("Products")
            .toolbarTitleDisplayMode(.inlineLarge)
        }
        .task {
            store.send(.onAppear)
        }
    }
    
    private func retryView(message: String) -> some View {
        VStack(alignment: .center) {
            Text(message)
                .foregroundStyle(.red)
            
            Button("Retry") {
                store.send(.onAppear)
            }
        }
    }
    
    private func itemView(_ product: Product) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 8) {
                Text(product.title)
                    .font(.headline)
                
                Text(product.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Text("$\(product.price, specifier: "%.2f")")
                    .font(.headline)
            }
            .padding(.vertical, 8)
        }
    }
}

#Preview {
    ContentView(
            store: Store(
                initialState: ProductFeature.State()
            ) {
                ProductFeature()
            }
        )
}
