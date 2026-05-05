//
//  ContentView.swift
//  synced
//
//  Created by Yamil Yscapa on 04/05/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ChatView()
                .tabItem {
                    Label("Chat", systemImage: "bubble.left.and.bubble.right.fill")
                }
            
            ProductsView()
                .tabItem {
                    Label("Products", systemImage: "cube.box.fill")
                }
            
            ProvidersView()
                .tabItem {
                    Label("Providers", systemImage: "building.2.fill")
                }
            
            MovementsView()
                .tabItem {
                    Label("Movements", systemImage: "arrow.left.arrow.right")
                }
        }
    }
}

#Preview {
    ContentView()
        .environment(\.locale, .init(identifier: "en"))
}

