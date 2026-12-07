import Foundation

enum GeoDBAPI {
    
    static let base = URL(string: "https://wft-geo-db.p.rapidapi.com/v1")!
    
    private static let apiKey: String = {
        let key = Bundle.main.object(forInfoDictionaryKey: "GeoDBAPIKey") as? String ?? ""
        return key
    }()
    
    static func request(path: String, query: [URLQueryItem] = []) -> URLRequest {
        var comps = URLComponents(
            url: base.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        )!
        
        if !query.isEmpty { comps.queryItems = query }
        var r = URLRequest(url: comps.url!)
        
        r.setValue(apiKey, forHTTPHeaderField: "X-RapidAPI-Key")
        r.setValue(base.host, forHTTPHeaderField: "X-RapidAPI-Host")
        r.timeoutInterval = 30
        
        return r
    }
}
