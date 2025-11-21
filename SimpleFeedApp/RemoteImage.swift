import SwiftUI

struct RemoteImage: View {
    let url: String
    let isConnected: Bool
    @State private var uiImage: UIImage?
    var body: some View {
        Group {
            if let uiImage {
                Image(uiImage: uiImage).resizable()
            } else {
                Rectangle().overlay(ProgressView())
            }
        }
        .task(id: url + "\(isConnected)") { await load() }
    }
    private func load() async {
        if let cached = ImageCache.shared.image(for: url) {
            uiImage = cached
            return
        }
        guard let u = URL(string: url) else { return }
        do {
            let session = RequestManager.urlSession(isConnected: isConnected)
            let (data, _) = try await session.data(from: u)
            if let img = UIImage(data: data) {
                ImageCache.shared.set(img, for: url)
                uiImage = img
            }
        } catch {}
    }
}

#Preview {
    RemoteImage(url: "https://via.placeholder.com/100", isConnected: true)
}
