import Foundation

enum API {
    static func fetchMovies(page: Int) async throws -> [Movie] {
        try await Task.sleep(nanoseconds: 300_000_000)
        let start = (page - 1) * 20
        return (start..<(start + 20)).map { i in
            // Use a stable id based on index
            let id = "movie-\(i)"
            return Movie(id: id, title: "Movie #\(i)", imageURL: "https://picsum.photos/seed/\(id)/200/300")
        }
    }
}
