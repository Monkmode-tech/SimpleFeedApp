//
//  ContentView.swift
//  SimpleFeedApp
//
//  Created by Caleb Tetteh on 11/18/25.
//

import SwiftUI
import Observation

struct ContentView: View {
    @Bindable var store = MovieStore()
    var body: some View {
        VStack {
            HStack {
                Toggle("Online", isOn: $store.isConnected)
                Spacer()
                Button("Reload") {
                    Task {
                        store.items.removeAll()
                        store.page = 1
                        await store.loadInitial()
                    }
                }
            }
            .padding()
            ScrollView {
                LazyVStack(alignment: .leading) {
                    ForEach(Array(store.items.enumerated()), id: \.1.id) { idx, item in
                        MovieRow(movie: item, isConnected: store.isConnected)
                            .onAppear {
                                Task { await store.loadMoreIfNeeded(current: item, index: idx) }
                            }
                    }
                }
                .padding(.horizontal)
            }
            Text("Loading…")
                .opacity(store.isLoading ? 1 : 0)
                .padding(.bottom, 8)
        }
        .task { await store.loadInitial() }
    }
}

#Preview {
    ContentView()
}
