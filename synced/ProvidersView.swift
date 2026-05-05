//
//  ProvidersView.swift
//  synced
//
//  Created by Yamil Yscapa on 04/05/26.
//

import SwiftUI

struct ProvidersView: View {
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            List {
                // Placeholder for providers list
                ForEach(0..<8) { index in
                    ProviderRowView(
                        id: "PROV-\(String(format: "%03d", index))",
                        name: "Provider \(index)",
                        category: ["Electronics", "Furniture", "Office Supplies", "Hardware"].randomElement() ?? "General",
                        activeOrders: Int.random(in: 0...5)
                    )
                }
            }
            .navigationTitle("Providers")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search providers...")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        // Add provider action
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }
}

struct ProviderRowView: View {
    let id: String
    let name: String
    let category: String
    let activeOrders: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(name)
                    .font(.headline)
                
                Spacer()
                
                if activeOrders > 0 {
                    Text("\(activeOrders)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.accentColor)
                        .clipShape(Capsule())
                }
            }
            
            HStack {
                Text(id)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text("•")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text(category)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ProvidersView()
}
