import SwiftUI

struct MovieRow: View {
    let movie: Movie
    let isConnected: Bool
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RemoteImage(url: movie.imageURL, isConnected: isConnected)
                .aspectRatio(0.67, contentMode: .fit)
                .frame(height: 100)
                .padding(.trailing, 4)
            Text(movie.title)
                .fixedSize()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    MovieRow(movie: Movie(id: "1", title: "Sample Movie", imageURL: "https://via.placeholder.com/100"), isConnected: true)
}
