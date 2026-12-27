import Foundation

struct TMDBMovie: Decodable, Equatable, Identifiable {
    let id: Int
    let title: String?
    let originalTitle: String?
    let releaseDate: String?
    let originalLanguage: String?
    let posterPath: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case originalTitle = "original_title"
        case releaseDate = "release_date"
        case originalLanguage = "original_language"
        case posterPath = "poster_path"
    }

    var answerTitle: String? {
        [title, originalTitle]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { !$0.isEmpty }
    }

    var displayTitle: String { answerTitle ?? "Untitled movie" }

    var releaseYear: String? {
        guard let releaseDate, releaseDate.count >= 4 else { return nil }
        let year = String(releaseDate.prefix(4))
        return Int(year) == nil ? nil : year
    }

    var posterURL: URL? {
        guard let posterPath, !posterPath.isEmpty else { return nil }
        var components = URLComponents(url: TMDBConfiguration.imageBaseURL, resolvingAgainstBaseURL: false)
        let normalizedPath = posterPath.hasPrefix("/") ? String(posterPath.dropFirst()) : posterPath
        components?.path = "/t/p/\(TMDBConfiguration.posterSize)/\(normalizedPath)"
        return components?.url
    }
}

struct TMDBMovieSearchResponse: Decodable {
    let results: [TMDBMovie]
}

enum TMDBServiceError: Error {
    case missingReadAccessToken
    case invalidCredentials
    case invalidURL
    case unexpectedResponse
    case requestFailed

    var userMessage: String {
        switch self {
        case .missingReadAccessToken, .invalidCredentials:
            "TMDB search needs a valid API Read Access Token. Add the regenerated token in TMDBConfiguration.swift."
        case .invalidURL, .unexpectedResponse, .requestFailed:
            "TMDB search couldn't be completed. Try again, or enter the movie title manually."
        }
    }
}
