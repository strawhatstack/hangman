import Foundation

struct TMDBService {
    func searchMovies(query: String) async throws -> [TMDBMovie] {
        let token = TMDBConfiguration.accessToken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !token.isEmpty, !token.contains("PASTE_NEW_TMDB_API_READ_ACCESS_TOKEN_HERE") else {
            throw TMDBServiceError.missingReadAccessToken
        }

        var components = URLComponents(url: TMDBConfiguration.apiBaseURL, resolvingAgainstBaseURL: false)
        components?.path = "/3/search/movie"
        components?.queryItems = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "include_adult", value: "false"),
            URLQueryItem(name: "page", value: "1")
        ]
        guard let url = components?.url else { throw TMDBServiceError.invalidURL }

        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 25)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let response = response as? HTTPURLResponse else { throw TMDBServiceError.unexpectedResponse }
        guard (200..<300).contains(response.statusCode) else {
            if response.statusCode == 401 || response.statusCode == 403 {
                throw TMDBServiceError.invalidCredentials
            }
            throw TMDBServiceError.requestFailed
        }

        return try JSONDecoder().decode(TMDBMovieSearchResponse.self, from: data).results
    }
}
