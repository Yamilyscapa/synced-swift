//
//  ProductsView.swift
//  synced
//
//  Created by Yamil Yscapa on 04/05/26.
//

import SwiftUI

struct ProductsView: View {
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            List {
                // Placeholder for products list
                ForEach(0..<10) { index in
                    ProductRowView(
                        sku: "SKU-000\(index)",
                        name: "Product \(index)",
                        stock: Int.random(in: 0...100)
                    )
                }
            }
            .navigationTitle("Products")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search products...")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        // Add product action
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }
}

struct ProductRowView: View {
    let sku: String
    let name: String
    let stock: Int
    
    private var stockColor: Color {
        if stock == 0 {
            return .red
        } else if stock < 20 {
            return .orange
        } else {
            return .green
        }
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.headline)
                Text(sku)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 4) {
                Circle()
                    .fill(stockColor)
                    .frame(width: 8, height: 8)
                Text("\(stock)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ProductsView()
}
