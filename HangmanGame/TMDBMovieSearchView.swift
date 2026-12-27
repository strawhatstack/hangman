import Combine
import SwiftUI
import UIKit

@MainActor
private final class TMDBMovieSearchModel: ObservableObject {
    @Published var query = ""
    @Published private(set) var movies: [TMDBMovie] = []
    @Published private(set) var isLoading = false
    @Published private(set) var hasSearched = false
    @Published private(set) var errorMessage: String?

    private let service = TMDBService()

    init(initialQuery: String) {
        query = initialQuery
    }

    func search(for requestedQuery: String) async {
        let searchText = requestedQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard searchText.count >= 2 else {
            movies = []
            isLoading = false
            hasSearched = false
            errorMessage = nil
            return
        }

        isLoading = true
        hasSearched = false
        errorMessage = nil

        do {
            try await Task.sleep(for: .milliseconds(400))
            try Task.checkCancellation()
            let searchResults = try await service.searchMovies(query: searchText)
            try Task.checkCancellation()
            guard query.trimmingCharacters(in: .whitespacesAndNewlines) == searchText else { return }
            movies = searchResults
            isLoading = false
            hasSearched = true
        } catch is CancellationError {
            // SwiftUI starts a replacement task for each new query.
        } catch {
            guard !Task.isCancelled,
                  query.trimmingCharacters(in: .whitespacesAndNewlines) == searchText else { return }
            movies = []
            isLoading = false
            hasSearched = true
            errorMessage = (error as? TMDBServiceError)?.userMessage
                ?? "Movie search is unavailable right now. Check your connection, or enter the title manually."
        }
    }
}

struct TMDBMovieSearchView: View {
    let onSelect: (TMDBMovie) -> Void

    @Environment(\.dismiss) private var dismiss
    @FocusState private var searchFieldIsFocused: Bool
    @StateObject private var model: TMDBMovieSearchModel

    private let ink = Color(red: 0.27, green: 0.18, blue: 0.34)
    private let plum = Color(red: 0.45, green: 0.30, blue: 0.53)
    private let lavender = Color(red: 0.88, green: 0.82, blue: 0.94)
    private let ivory = Color(red: 1.00, green: 0.98, blue: 0.92)

    init(initialQuery: String = "", onSelect: @escaping (TMDBMovie) -> Void) {
        self.onSelect = onSelect
        _model = StateObject(wrappedValue: TMDBMovieSearchModel(initialQuery: initialQuery))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(plum)
                    TextField("Search movie titles", text: $model.query)
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .focused($searchFieldIsFocused)
                        .onSubmit { searchFieldIsFocused = false }
                        .accessibilityLabel("Search TMDB movie titles")
                    if !model.query.isEmpty {
                        Button {
                            model.query = ""
                            searchFieldIsFocused = true
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(plum.opacity(0.7))
                        }
                        .accessibilityLabel("Clear movie search")
                    }
                }
                .padding(14)
                .background(ivory, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(lavender, lineWidth: 1.4)
                }

                Group {
                    if model.isLoading {
                        VStack(spacing: 12) {
                            ProgressView().tint(plum)
                            Text("Searching movie titles…")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundStyle(plum)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if let errorMessage = model.errorMessage {
                        messageCard(symbol: "wifi.exclamationmark", text: errorMessage)
                    } else if model.hasSearched && model.movies.isEmpty {
                        messageCard(symbol: "film", text: "No movies found. Try another title, or enter the answer manually.")
                    } else if model.movies.isEmpty {
                        messageCard(symbol: "sparkle.magnifyingglass", text: "Search for a movie title. You can also close this screen and enter any answer manually.")
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 10) {
                                ForEach(model.movies) { movie in
                                    Button {
                                        searchFieldIsFocused = false
                                        onSelect(movie)
                                        dismiss()
                                    } label: {
                                        movieRow(movie)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel(selectionAccessibilityLabel(for: movie))
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .scrollIndicators(.hidden)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(20)
            .background(Color(red: 0.98, green: 0.95, blue: 0.97).ignoresSafeArea())
            .navigationTitle("Choose a Movie")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(plum)
                }
            }
            .task(id: model.query) {
                await model.search(for: model.query)
            }
        }
        .tint(plum)
    }

    private func movieRow(_ movie: TMDBMovie) -> some View {
        HStack(spacing: 14) {
            TMDBPosterImage(url: movie.posterURL, width: 56, height: 84)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(movie.displayTitle)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.leading)
                if let releaseYear = movie.releaseYear {
                    Text(releaseYear)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(plum)
                }
                if let language = movie.originalLanguage, !language.isEmpty {
                    Text("Original language: \(Locale.current.localizedString(forLanguageCode: language) ?? language.uppercased())")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(plum.opacity(0.9))
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "arrow.down.left.circle.fill")
                .font(.system(size: 22))
                .foregroundStyle(plum)
                .accessibilityHidden(true)
        }
        .padding(12)
        .background(.white.opacity(0.95), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(lavender, lineWidth: 1.2)
        }
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func messageCard(symbol: String, text: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(plum)
            Text(text)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(ink)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.white.opacity(0.65), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func selectionAccessibilityLabel(for movie: TMDBMovie) -> String {
        var details = [movie.displayTitle]
        if let year = movie.releaseYear { details.append(year) }
        details.append("Select movie and use its title as the answer")
        return details.joined(separator: ", ")
    }
}

struct TMDBPosterImage: View {
    let url: URL?
    let width: CGFloat
    let height: CGFloat

    @State private var image: UIImage?
    @State private var failedToLoad = false

    private let plum = Color(red: 0.45, green: 0.30, blue: 0.53)
    private let ivory = Color(red: 1.00, green: 0.98, blue: 0.92)

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder
            }
        }
        .frame(width: width, height: height)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .task(id: url) { await loadPoster() }
    }

    private var placeholder: some View {
        ZStack {
            ivory
            Image(systemName: failedToLoad ? "film" : "film.stack")
                .font(.system(size: min(width, height) * 0.32, weight: .medium))
                .foregroundStyle(plum.opacity(0.65))
        }
        .frame(width: width, height: height)
        .overlay {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(plum.opacity(0.14), lineWidth: 1)
        }
    }

    @MainActor
    private func loadPoster() async {
        image = nil
        failedToLoad = false
        guard let url else {
            failedToLoad = true
            return
        }

        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        let session = URLSession(configuration: configuration)
        defer { session.finishTasksAndInvalidate() }

        do {
            let (data, response) = try await session.data(from: url)
            try Task.checkCancellation()
            guard (response as? HTTPURLResponse)?.statusCode == 200,
                  let poster = UIImage(data: data) else {
                failedToLoad = true
                return
            }
            image = poster
        } catch is CancellationError {
            return
        } catch {
            failedToLoad = true
        }
    }
}
