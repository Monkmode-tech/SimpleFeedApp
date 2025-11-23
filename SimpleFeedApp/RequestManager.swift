import Foundation

enum RequestManager {
    static func urlSession(isConnected: Bool) -> URLSession {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 90
        cfg.timeoutIntervalForResource = 90
        cfg.requestCachePolicy = isConnected ? .reloadIgnoringLocalCacheData : .returnCacheDataElseLoad
        return URLSession(configuration: cfg)
    }
}
