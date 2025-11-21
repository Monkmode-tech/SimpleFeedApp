import Observation
import Foundation
import UIKit

@Observable
final class MovieStore {
    var items: [Movie] = []
    var isLoading = false
    var page = 1
    var isConnected = true
    // Prefetch config
    var prefetchAheadCount = 8
    // Metrics
    private(set) var cacheHits = 0
    private(set) var networkFetches = 0
    private(set) var totalFetchTimeMs: Double = 0
    private(set) var fetchCount = 0
    // Prefetch images for upcoming rows
    func preheatImages(around index: Int) async {
        let end = min(items.count, index + 1 + prefetchAheadCount)
        let slice = items[(index+1)..<end]
        for movie in slice {
            if ImageCache.shared.image(for: movie.imageURL) != nil {
                cacheHits += 1
                continue
            }
            guard let url = URL(string: movie.imageURL) else { continue }
            let start = Date()
            do {
                let session = RequestManager.urlSession(isConnected: isConnected)
                let (data, _) = try await session.data(from: url)
                if let img = UIImage(data: data) {
                    ImageCache.shared.set(img, for: movie.imageURL)
                    networkFetches += 1
                    let elapsed = Date().timeIntervalSince(start) * 1000
                    totalFetchTimeMs += elapsed
                    fetchCount += 1
                }
            } catch {}
        }
        print("[Prefetch] Cache hits: \(cacheHits), Network: \(networkFetches), Avg ms: \(fetchCount > 0 ? totalFetchTimeMs/Double(fetchCount) : 0)")
    }
    func loadInitial() async {
        guard items.isEmpty else { return }
        await loadMore()
    }
    func loadMoreIfNeeded(current item: Movie?, index: Int) async {
        // Prefetch images for upcoming rows
        await preheatImages(around: index)
        guard let item else { return }
        // Trigger pagination when within 5 items of the end
        let threshold = 5
        if let lastIndex = items.lastIndex(where: { $0.id == item.id }), items.count - lastIndex <= threshold {
            await loadMore()
        }
    }
    func loadMore() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let newItems = try await API.fetchMovies(page: page)
            items += newItems
            page += 1
        } catch {}
    }
}
