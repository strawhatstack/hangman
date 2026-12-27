import SwiftUI

private enum HangmanPalette {
    static let ink = Color(red: 0.27, green: 0.18, blue: 0.34)
    static let plum = Color(red: 0.45, green: 0.30, blue: 0.53)
    static let lavender = Color(red: 0.88, green: 0.82, blue: 0.94)
    static let blush = Color(red: 0.98, green: 0.83, blue: 0.87)
    static let ivory = Color(red: 1.00, green: 0.98, blue: 0.92)
    static let sage = Color(red: 0.80, green: 0.88, blue: 0.75)
    static let sageInk = Color(red: 0.24, green: 0.39, blue: 0.25)
    static let red = Color(red: 0.90, green: 0.39, blue: 0.45)
    static let paleRed = Color(red: 0.98, green: 0.80, blue: 0.82)
    static let butter = Color(red: 1.00, green: 0.90, blue: 0.67)
}

struct GameBackdrop: View {
    let category: GameCategory?

    private var symbols: [String] {
        switch category {
        case .bollywoodMovies: ["film", "ticket.fill", "sparkles"]
        case .cities: ["building.2.fill", "airplane", "globe.americas.fill"]
        case .other: ["book.closed.fill", "pencil.tip.crop.circle", "sparkles"]
        case nil: ["heart.fill", "star.fill", "sparkles"]
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(
                    colors: [HangmanPalette.ivory, Color(red: 1.00, green: 0.93, blue: 0.94), HangmanPalette.lavender.opacity(0.72)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Circle()
                    .fill(HangmanPalette.blush.opacity(0.28))
                    .frame(width: 270, height: 270)
                    .position(x: 18, y: 90)
                Circle()
                    .fill(HangmanPalette.lavender.opacity(0.36))
                    .frame(width: 340, height: 340)
                    .position(x: proxy.size.width - 10, y: proxy.size.height - 40)

                Image(systemName: symbols[0])
                    .font(.system(size: 114, weight: .light))
                    .foregroundStyle(HangmanPalette.plum.opacity(0.055))
                    .rotationEffect(.degrees(-13))
                    .position(x: proxy.size.width - 110, y: 135)
                    .accessibilityHidden(true)
                Image(systemName: symbols[1])
                    .font(.system(size: 84, weight: .light))
                    .foregroundStyle(HangmanPalette.red.opacity(0.06))
                    .rotationEffect(.degrees(12))
                    .position(x: 105, y: proxy.size.height - 100)
                    .accessibilityHidden(true)
                Image(systemName: symbols[2])
                    .font(.system(size: 32, weight: .regular))
                    .foregroundStyle(HangmanPalette.butter.opacity(0.45))
                    .position(x: proxy.size.width * 0.48, y: 58)
                    .accessibilityHidden(true)
            }
            .ignoresSafeArea()
        }
    }
}

private struct BrandMark: View {
    var subtitle: String

    var body: some View {
        VStack(spacing: 5) {
            Text("HANGMAN")
            .font(.system(size: 26, weight: .heavy, design: .rounded))
            .tracking(1.4)
            .foregroundStyle(HangmanPalette.ink)
            Text(subtitle)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(HangmanPalette.plum)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct SoundSettingsButton: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        Button {
            viewModel.presentSoundSettings()
        } label: {
            Label("Sound settings", systemImage: "slider.horizontal.3")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(HangmanPalette.plum)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(.white.opacity(0.85), in: Capsule())
                .overlay(Capsule().stroke(HangmanPalette.lavender, lineWidth: 1.2))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open sound settings")
    }
}

private struct BrandHeader: View {
    @ObservedObject var viewModel: GameViewModel
    let subtitle: String

    var body: some View {
        ZStack {
            BrandMark(subtitle: subtitle)
            HStack {
                Spacer()
                SoundSettingsButton(viewModel: viewModel)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

private struct ScreenHeading: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(HangmanPalette.ink)
                .multilineTextAlignment(.center)
            Text(detail)
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundStyle(HangmanPalette.plum)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct Scoreboard: View {
    @ObservedObject var viewModel: GameViewModel
    var showsHistoricalStats = false

    var body: some View {
        HStack(spacing: 0) {
            score(player: .player1, symbol: "star.fill")
            Rectangle()
                .fill(HangmanPalette.lavender)
                .frame(width: 1, height: 42)
            score(player: .player2, symbol: "heart.fill")
        }
        .padding(.vertical, 13)
        .background(.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(HangmanPalette.lavender.opacity(0.85), lineWidth: 1.5)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary)
    }

    private var accessibilitySummary: String {
        let measure = showsHistoricalStats ? "historical round wins" : "match points"
        return "\(measure). \(viewModel.playerLabel(for: .player1)) \(score(for: .player1)), \(viewModel.playerLabel(for: .player2)) \(score(for: .player2))"
    }

    private func score(for player: Player) -> Int {
        showsHistoricalStats ? viewModel.historicalRoundWins(for: player) : viewModel.matchScore(for: player)
    }

    private func score(player: Player, symbol: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol)
                .foregroundStyle(HangmanPalette.plum)
            Text(viewModel.playerLabel(for: player))
                .foregroundStyle(HangmanPalette.ink)
            Text("\(score(for: player))")
                .fontWeight(.heavy)
                .foregroundStyle(HangmanPalette.plum)
        }
        .font(.system(size: 17, weight: .semibold, design: .rounded))
        .frame(maxWidth: .infinity)
    }
}

private struct PrimaryAction: View {
    let title: String
    var symbol: String = "arrow.right"
    var isDisabled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(title)
                Image(systemName: symbol)
            }
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(isDisabled ? HangmanPalette.plum.opacity(0.65) : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(isDisabled ? HangmanPalette.lavender : HangmanPalette.plum, in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .accessibilityHint(isDisabled ? "Enter an answer containing at least one letter from A to Z." : "")
    }
}

struct HomeScreen: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                BrandHeader(viewModel: viewModel, subtitle: "A little game for two")
                    .padding(.top, 20)

                VStack(spacing: 18) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 38, weight: .medium))
                        .foregroundStyle(HangmanPalette.plum)
                        .padding(18)
                        .background(HangmanPalette.lavender.opacity(0.65), in: Circle())
                    ScreenHeading(title: "Ready for a match?", detail: "Take turns setting a secret word and guessing it.")
                    Text("HISTORICAL ROUND WINS")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .tracking(1.2)
                        .foregroundStyle(HangmanPalette.plum)
                    Scoreboard(viewModel: viewModel, showsHistoricalStats: true)
                    PrimaryAction(title: "Start a new match", symbol: "heart.fill") {
                        viewModel.playUISelection()
                        viewModel.openMatchSetup()
                    }
                }
                .padding(28)
                .frame(maxWidth: 640)
                .background(.white.opacity(0.88), in: RoundedRectangle(cornerRadius: 32, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .stroke(.white.opacity(0.95), lineWidth: 2)
                }
                .shadow(color: HangmanPalette.plum.opacity(0.1), radius: 22, y: 10)

                Text("PRIVATE · PASS & PLAY · OFFLINE")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .tracking(1.4)
                    .foregroundStyle(HangmanPalette.plum.opacity(0.82))
                    .padding(.bottom, 12)
            }
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
    }
}

struct MatchSetupScreen: View {
    @ObservedObject var viewModel: GameViewModel
    @State private var playerOneName: String
    @State private var playerTwoName: String
    @State private var roundsPerPlayer: Int

    init(viewModel: GameViewModel) {
        self.viewModel = viewModel
        _playerOneName = State(initialValue: viewModel.profile(for: .player1).displayName)
        _playerTwoName = State(initialValue: viewModel.profile(for: .player2).displayName)
        _roundsPerPlayer = State(initialValue: viewModel.selectedRoundsPerPlayer)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                BrandHeader(viewModel: viewModel, subtitle: "Set up a pass-and-play match")
                    .padding(.top, 8)
                ScreenHeading(title: "Meet the players", detail: "Names stay on this iPad and can be changed for the next match.")

                VStack(alignment: .leading, spacing: 18) {
                    nameField("PLAYER 1", text: $playerOneName, symbol: "person.fill")
                    nameField("PLAYER 2", text: $playerTwoName, symbol: "person.2.fill")

                    VStack(alignment: .leading, spacing: 12) {
                        Label("ROUNDS PER PLAYER", systemImage: "arrow.trianglehead.2.clockwise.rotate.90")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .tracking(1.1)
                            .foregroundStyle(HangmanPalette.plum)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                            ForEach(1...10, id: \.self) { roundCount in
                                Button {
                                    viewModel.playUISelection()
                                    roundsPerPlayer = roundCount
                                } label: {
                                    Text("\(roundCount)")
                                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                                        .foregroundStyle(roundsPerPlayer == roundCount ? .white : HangmanPalette.plum)
                                        .frame(maxWidth: .infinity, minHeight: 46)
                                        .background(roundsPerPlayer == roundCount ? HangmanPalette.plum : HangmanPalette.ivory, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("\(roundCount) rounds per player\(roundsPerPlayer == roundCount ? ", selected" : "")")
                                .accessibilityAddTraits(roundsPerPlayer == roundCount ? .isSelected : [])
                            }
                        }
                        Text("\(roundsPerPlayer) round\(roundsPerPlayer == 1 ? "" : "s") each · \(roundsPerPlayer * 2) total rounds")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(HangmanPalette.ink)
                    }

                    PrimaryAction(title: "Start match", symbol: "arrow.right") {
                        viewModel.playUISelection()
                        viewModel.startMatch(
                            playerOneName: playerOneName,
                            playerTwoName: playerTwoName,
                            roundsPerPlayer: roundsPerPlayer
                        )
                    }
                    .padding(.top, 4)
                }
                .padding(22)
                .frame(maxWidth: 700)
                .background(.white.opacity(0.91), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: HangmanPalette.plum.opacity(0.09), radius: 18, y: 8)

                Button("Back to home") {
                    viewModel.playUISelection()
                    viewModel.returnHome()
                }
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(HangmanPalette.plum)
                    .padding(.bottom, 8)
            }
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
    }

    private func nameField(_ title: String, text: Binding<String>, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: symbol)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .tracking(1.1)
                .foregroundStyle(HangmanPalette.plum)
            TextField("Enter a name (optional)", text: text)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .textContentType(.nickname)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .padding(15)
                .background(HangmanPalette.ivory, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

private enum SetupField: Hashable {
    case answer
    case hint
}

private enum SetupSearchPresentation: Identifiable {
    case movieSearch
    case cityBrowser(EmbeddedBrowserLaunch)

    var id: String {
        switch self {
        case .movieSearch: "tmdb-movie-search"
        case .cityBrowser(let launch): "city-browser-\(launch.id.uuidString)"
        }
    }
}

struct SetupScreen: View {
    @ObservedObject var viewModel: GameViewModel
    @State private var category: GameCategory = .bollywoodMovies
    @State private var answer = ""
    @State private var hint = ""
    @State private var selectedMovie: TMDBMovie?
    @State private var searchPresentation: SetupSearchPresentation?
    @FocusState private var focusedField: SetupField?

    private var answerBinding: Binding<String> {
        Binding(
            get: { answer },
            set: { newValue in
                answer = newValue
                // Editing a selected title turns this into a manual answer.
                selectedMovie = nil
            }
        )
    }

    private var canStart: Bool {
        answer.rangeOfCharacter(from: CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")) != nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                BrandHeader(viewModel: viewModel, subtitle: "Set a secret challenge")
                    .padding(.top, 8)
                ScreenHeading(title: "ROUND \(viewModel.currentRoundNumber) OF \(viewModel.totalRounds)", detail: "\(viewModel.playerLabel(for: viewModel.setter)) sets the word for \(viewModel.playerLabel(for: viewModel.guesser)).")

                VStack(alignment: .leading, spacing: 14) {
                    fieldLabel("CATEGORY", symbol: "square.grid.2x2.fill")
                    HStack(spacing: 10) {
                        ForEach(GameCategory.allCases) { option in
                            Button {
                                viewModel.playUISelection()
                                category = option
                                if option != .bollywoodMovies {
                                    selectedMovie = nil
                                }
                            } label: {
                                VStack(spacing: 9) {
                                    Image(systemName: option.symbol)
                                        .font(.system(size: 23, weight: .semibold))
                                    Text(option.rawValue)
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .multilineTextAlignment(.center)
                                        .lineLimit(2)
                                        .minimumScaleFactor(0.82)
                                }
                                .foregroundStyle(category == option ? HangmanPalette.ink : HangmanPalette.plum)
                                .frame(maxWidth: .infinity, minHeight: 88)
                                .padding(8)
                                .background(category == option ? HangmanPalette.lavender : HangmanPalette.ivory, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(category == option ? HangmanPalette.plum.opacity(0.55) : HangmanPalette.lavender, lineWidth: 1.5)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("\(option.rawValue) category\(category == option ? ", selected" : "")")
                            .accessibilityAddTraits(category == option ? .isSelected : [])
                        }
                    }

                    fieldLabel("SECRET ANSWER", symbol: "lock.fill")
                        .padding(.top, 2)
                    TextField("A word or phrase", text: answerBinding, axis: .vertical)
                        .font(.system(size: 19, weight: .semibold, design: .rounded))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .lineLimit(1...2)
                        .submitLabel(.next)
                        .focused($focusedField, equals: .answer)
                        .onSubmit { focusedField = .hint }
                        .padding(15)
                        .background(HangmanPalette.ivory, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .accessibilityHint("The other player will not see this until the round ends.")
                    if category == .bollywoodMovies {
                        browserSearchButton("Search movies on TMDB", symbol: "film") {
                            searchPresentation = .movieSearch
                        }
                    } else if category == .cities {
                        browserSearchButton("Search City Online", symbol: "magnifyingglass") {
                            searchPresentation = .cityBrowser(EmbeddedBrowserLaunch(mode: .googleCities, initialQuery: answer))
                        }
                    }
                    Text("Spaces and punctuation show automatically. Only A to Z letters are guessed.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(HangmanPalette.plum)

                    fieldLabel("OPTIONAL HINT", symbol: "lightbulb.fill")
                        .padding(.top, 2)
                    TextField("Add a gentle clue", text: $hint, axis: .vertical)
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .lineLimit(1...2)
                        .submitLabel(.done)
                        .focused($focusedField, equals: .hint)
                        .padding(15)
                        .background(HangmanPalette.ivory, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    Text("The hint stays hidden until two letter positions remain.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(HangmanPalette.plum)

                    PrimaryAction(title: "Pass the iPad", symbol: "arrow.right") {
                        viewModel.playUISelection()
                        focusedField = nil
                        viewModel.startRound(category: category, answer: answer, hint: hint, selectedMovie: selectedMovie)
                    }
                    .padding(.top, 6)
                    .opacity(canStart ? 1 : 0.65)
                    .disabled(!canStart)
                }
                .padding(22)
                .frame(maxWidth: 760)
                .background(.white.opacity(0.91), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: HangmanPalette.plum.opacity(0.09), radius: 18, y: 8)

                Button("Back to home") {
                    viewModel.playUISelection()
                    viewModel.returnHome()
                }
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(HangmanPalette.plum)
                    .padding(.bottom, 8)
            }
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .sheet(item: $searchPresentation) { presentation in
            switch presentation {
            case .movieSearch:
                TMDBMovieSearchView(initialQuery: answer) { movie in
                    guard let title = movie.answerTitle else { return }
                    viewModel.playUISelection()
                    answer = title
                    selectedMovie = movie
                    focusedField = nil
                }
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
            case .cityBrowser(let launch):
                EmbeddedBrowserView(mode: launch.mode, initialQuery: launch.initialQuery) {
                    viewModel.playUISelection()
                }
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
            }
        }
    }

    private func fieldLabel(_ title: String, symbol: String) -> some View {
        Label(title, systemImage: symbol)
            .font(.system(size: 13, weight: .heavy, design: .rounded))
            .tracking(1.1)
            .foregroundStyle(HangmanPalette.plum)
    }

    private func browserSearchButton(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button {
            viewModel.playUISelection()
            action()
        } label: {
            Label(title, systemImage: symbol)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(HangmanPalette.plum)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(HangmanPalette.lavender.opacity(0.62), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct HandoverScreen: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        if let game = viewModel.game {
            VStack(spacing: 25) {
                BrandHeader(viewModel: viewModel, subtitle: "A little game for two")
                VStack(spacing: 16) {
                    Image(systemName: "ipad.and.arrow.forward")
                        .font(.system(size: 48, weight: .medium))
                        .foregroundStyle(HangmanPalette.plum)
                        .padding(22)
                        .background(HangmanPalette.lavender.opacity(0.6), in: Circle())
                    Text("ROUND \(viewModel.currentRoundNumber) OF \(viewModel.totalRounds)")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .tracking(1.2)
                        .foregroundStyle(HangmanPalette.plum)
                    ScreenHeading(title: "Pass the iPad to \(viewModel.playerLabel(for: game.guesser))", detail: "\(viewModel.playerLabel(for: game.setter)) has set a \(game.category.rawValue.lowercased()) challenge.")
                    Text("When you're ready, tap below. The secret answer stays hidden.")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(HangmanPalette.plum)
                        .multilineTextAlignment(.center)
                    PrimaryAction(title: "I'm ready to guess", symbol: "hand.tap.fill") {
                        viewModel.playUISelection()
                        viewModel.beginGuessing()
                    }
                }
                .padding(30)
                .frame(maxWidth: 640)
                .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 30, style: .continuous))
                .shadow(color: HangmanPalette.plum.opacity(0.1), radius: 20, y: 9)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private enum PendingRoundAction: String, Identifiable {
    case surrender
    case abort

    var id: String { rawValue }
}

struct GuessingScreen: View {
    @ObservedObject var viewModel: GameViewModel
    @State private var showingRoundMenu = false
    @State private var pendingRoundAction: PendingRoundAction?

    private let rows = [Array("ABCDEFG"), Array("HIJKLMN"), Array("OPQRSTU"), Array("VWXYZ")]

    var body: some View {
        if let game = viewModel.game {
            ScrollView {
                VStack(spacing: 13) {
                    HStack {
                        BrandMark(subtitle: "\(viewModel.playerLabel(for: game.guesser))'s turn to guess")
                        Spacer(minLength: 20)
                        Text("ROUND \(viewModel.currentRoundNumber) OF \(viewModel.totalRounds)")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .tracking(0.8)
                            .foregroundStyle(HangmanPalette.plum)
                            .fixedSize()
                        Scoreboard(viewModel: viewModel)
                            .frame(maxWidth: 330)
                        SoundSettingsButton(viewModel: viewModel)
                        Button {
                            viewModel.playUISelection()
                            showingRoundMenu = true
                        } label: {
                            Image(systemName: "ellipsis.circle.fill")
                                .font(.system(size: 25, weight: .semibold))
                                .foregroundStyle(HangmanPalette.plum)
                                .padding(8)
                                .background(.white.opacity(0.85), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Round options")
                    }
                    .padding(.top, 2)

                    HStack(spacing: 20) {
                        VStack(spacing: 3) {
                            Image("HangmanStage_0\(game.stageIndex)")
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 235, maxHeight: 280)
                                .accessibilityLabel("Hangman illustration, \(game.mistakeCount) of seven mistakes")
                        }
                        .frame(maxWidth: 275)

                        VStack(spacing: 17) {
                            HStack(spacing: 8) {
                                Image(systemName: game.category.symbol)
                                Text(game.category.rawValue.uppercased())
                            }
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .tracking(1)
                            .foregroundStyle(HangmanPalette.plum)

                            FloweredAnswerView(displayedAnswer: game.displayedAnswer)
                                .font(.system(size: 31, weight: .bold, design: .rounded).monospaced())
                                .tracking(2)
                                .foregroundStyle(HangmanPalette.ink)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .minimumScaleFactor(0.58)
                                .frame(maxWidth: .infinity, minHeight: 82)

                            VStack(spacing: 7) {
                                HStack(spacing: 5) {
                                    ForEach(Array("HANGMAN".enumerated()), id: \.offset) { index, letter in
                                        Text(String(letter))
                                            .font(.system(size: 24, weight: .black, design: .rounded))
                                            .foregroundStyle(HangmanPalette.ink)
                                            .strikethrough(index < game.mistakeCount, color: HangmanPalette.red)
                                            .accessibilityHidden(true)
                                    }
                                }
                                Text("\(game.mistakeCount) of 7 mistakes")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundStyle(HangmanPalette.plum)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(20)
                        .background(HangmanPalette.ivory.opacity(0.92), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                    .padding(16)
                    .background(.white.opacity(0.87), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .shadow(color: HangmanPalette.plum.opacity(0.08), radius: 15, y: 5)

                    hintPanel(for: game)

                    VStack(spacing: 10) {
                        Text("CHOOSE A LETTER")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .tracking(1.4)
                            .foregroundStyle(HangmanPalette.plum)
                        VStack(spacing: 9) {
                            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                                HStack(spacing: 9) {
                                    ForEach(row, id: \.self) { letter in
                                        LetterKey(letter: letter, state: game.state(for: letter)) {
                                            viewModel.guess(letter)
                                        }
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 17)
                    .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 25, style: .continuous))

                    Text("Vowels are revealed automatically · A–Z only")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(HangmanPalette.plum)
                        .padding(.bottom, 5)
                }
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .confirmationDialog("Round options", isPresented: $showingRoundMenu, titleVisibility: .visible) {
                Button("Surrender Round", role: .destructive) {
                    viewModel.playUISelection()
                    pendingRoundAction = .surrender
                }
                Button("Abort Round", role: .destructive) {
                    viewModel.playUISelection()
                    pendingRoundAction = .abort
                }
                Button("Keep Playing", role: .cancel) { viewModel.playUISelection() }
            } message: {
                Text("Choose an action. Surrender gives the setter one point; abort restarts this round without a point.")
            }
            .alert(item: $pendingRoundAction) { action in
                switch action {
                case .surrender:
                    Alert(
                        title: Text("Surrender this round?"),
                        message: Text("\(viewModel.playerLabel(for: game.guesser)) will forfeit the round. \(viewModel.playerLabel(for: game.setter)) gets one match point."),
                        primaryButton: .destructive(Text("Confirm Surrender")) {
                            viewModel.playUISelection()
                            viewModel.surrenderRound()
                        },
                        secondaryButton: .cancel()
                    )
                case .abort:
                    Alert(
                        title: Text("Abort this round?"),
                        message: Text("No points will be awarded. The same players will replay this round with a fresh challenge."),
                        primaryButton: .destructive(Text("Confirm Abort")) {
                            viewModel.playUISelection()
                            viewModel.abortRound()
                        },
                        secondaryButton: .cancel()
                    )
                }
            }
        }
    }

    @ViewBuilder
    private func hintPanel(for game: HangmanGame) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(HangmanPalette.plum)
            if game.hintWasRevealed {
                VStack(alignment: .leading, spacing: 3) {
                    Text("YOUR HINT")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .tracking(1)
                    Text(game.hint)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(HangmanPalette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(alignment: .leading, spacing: 3) {
                    Text(game.hint.isEmpty ? "NO HINT THIS ROUND" : "NEED A HINT?")
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .tracking(0.8)
                        .foregroundStyle(HangmanPalette.ink)
                    Text(game.hint.isEmpty ? "Keep guessing together" : "Available with two letters left")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(HangmanPalette.plum)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !game.hint.isEmpty {
                    Button {
                        viewModel.playUISelection()
                        viewModel.revealHint()
                    } label: {
                        Text("Reveal")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(game.hintIsAvailable ? .white : HangmanPalette.plum.opacity(0.7))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(game.hintIsAvailable ? HangmanPalette.plum : HangmanPalette.lavender, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(!game.hintIsAvailable)
                    .accessibilityLabel("Reveal hint")
                    .accessibilityHint(game.hintIsAvailable ? "Shows the setter's hint." : "Unlocks when one or two letter positions remain.")
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(maxWidth: 610)
        .background(HangmanPalette.lavender.opacity(0.68), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

private struct FloweredAnswerView: View {
    let displayedAnswer: String

    var body: some View {
        FlowerAnswerLayout(rowSpacing: 3) {
            ForEach(Array(WordFlowerLayout.words(in: displayedAnswer).enumerated()), id: \.offset) { _, word in
                HStack(spacing: 0) {
                    FlowerSeparator()
                    Text(" ")
                    Text(verbatim: word.replacingOccurrences(of: "_", with: "＿"))
                    Text(" ")
                }
                .fixedSize()
            }
            FlowerSeparator()
        }
            .accessibilityLabel("Answer so far: \(displayedAnswer), with decorative flowers")
    }
}

private struct FlowerSeparator: View {
    var body: some View {
        Image("FlowerSeparator")
            .resizable()
            .scaledToFit()
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }
}

private struct FlowerAnswerLayout: Layout {
    var rowSpacing: CGFloat = 3

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let proposedWidth = proposal.width ?? sizes.reduce(0) { $0 + $1.width }
        let rows = arrange(sizes, within: proposedWidth)
        let height = rows.heights.reduce(0, +) + CGFloat(max(rows.heights.count - 1, 0)) * rowSpacing
        return CGSize(width: proposal.width ?? rows.width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let rows = arrange(sizes, within: bounds.width)
        var y = bounds.minY

        for rowIndex in rows.indices.indices {
            let row = rows.indices[rowIndex]
            let rowWidth = rows.widths[rowIndex]
            var x = bounds.minX + max(0, (bounds.width - rowWidth) / 2)
            for itemIndex in row {
                let size = sizes[itemIndex]
                subviews[itemIndex].place(
                    at: CGPoint(x: x, y: y),
                    anchor: .topLeading,
                    proposal: ProposedViewSize(width: size.width, height: size.height)
                )
                x += size.width
            }
            y += rows.heights[rowIndex] + rowSpacing
        }
    }

    private func arrange(_ sizes: [CGSize], within width: CGFloat) -> (indices: [[Int]], widths: [CGFloat], heights: [CGFloat], width: CGFloat) {
        guard !sizes.isEmpty else { return ([], [], [], 0) }

        var indices: [[Int]] = [[]]
        var widths: [CGFloat] = [0]
        var heights: [CGFloat] = [0]

        for (index, size) in sizes.enumerated() {
            let currentRow = indices.count - 1
            if !indices[currentRow].isEmpty, widths[currentRow] + size.width > width {
                indices.append([])
                widths.append(0)
                heights.append(0)
            }

            let row = indices.count - 1
            indices[row].append(index)
            widths[row] += size.width
            heights[row] = max(heights[row], size.height)
        }

        return (indices, widths, heights, widths.max() ?? 0)
    }
}

private struct LetterKey: View {
    let letter: Character
    let state: LetterState
    let action: () -> Void

    private var fill: Color {
        switch state {
        case .unused: HangmanPalette.ivory
        case .revealed: HangmanPalette.sage
        case .incorrect: HangmanPalette.paleRed
        }
    }

    private var foreground: Color {
        state == .incorrect ? HangmanPalette.red : (state == .revealed ? HangmanPalette.sageInk : HangmanPalette.ink)
    }

    private var accessibilityDescription: String {
        switch state {
        case .unused: "unused"
        case .revealed: "revealed"
        case .incorrect: "incorrect guess"
        }
    }

    var body: some View {
        Button(action: action) {
            Text(String(letter))
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundStyle(foreground)
                .frame(minWidth: 48, maxWidth: .infinity, minHeight: 54)
                .background(fill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(state == .incorrect ? HangmanPalette.red.opacity(0.55) : HangmanPalette.lavender, lineWidth: 1.5)
                }
        }
        .buttonStyle(.plain)
        .disabled(state != .unused)
        .accessibilityLabel(Text(verbatim: "Letter \(letter), \(accessibilityDescription)"))
    }
}

struct RoundResultScreen: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        if let result = viewModel.roundResult {
            let didGuesserWin = result.reason == .guessedWord
            ScrollView {
                VStack(spacing: 22) {
                    BrandHeader(viewModel: viewModel, subtitle: "Round complete")
                        .padding(.top, 12)
                    VStack(spacing: 17) {
                        Text("ROUND \(result.roundNumber) COMPLETE")
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .tracking(1.3)
                            .foregroundStyle(HangmanPalette.plum)
                        Image(systemName: didGuesserWin ? "trophy.fill" : "heart.fill")
                            .font(.system(size: 42, weight: .semibold))
                            .foregroundStyle(didGuesserWin ? HangmanPalette.butter : HangmanPalette.red)
                            .padding(20)
                            .background(HangmanPalette.lavender.opacity(0.65), in: Circle())
                        ScreenHeading(
                            title: didGuesserWin ? "Well guessed, \(viewModel.displayName(for: result.winner))!" : "Round to \(viewModel.displayName(for: result.winner))!",
                            detail: result.reason == .sevenIncorrectGuesses
                                ? "Seven misses. The answer is revealed."
                                : (result.reason == .surrendered ? "The guesser surrendered. The setter earns one point." : "A lovely bit of teamwork.")
                        )
                        VStack(spacing: 8) {
                            Text("THE ANSWER WAS")
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .tracking(1.5)
                                .foregroundStyle(HangmanPalette.plum)
                            FloweredAnswerView(displayedAnswer: result.answer)
                                .font(.system(size: 29, weight: .heavy, design: .rounded))
                                .foregroundStyle(HangmanPalette.ink)
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.65)
                                .lineLimit(3)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(20)
                        .background(HangmanPalette.ivory, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                        if let movie = result.selectedMovie {
                            MovieResultPosterCard(movie: movie)
                        }
                        Text("MATCH SCORE")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .tracking(1.2)
                            .foregroundStyle(HangmanPalette.plum)
                        Scoreboard(viewModel: viewModel)
                        Text(viewModel.isMatchComplete
                             ? "Final match scoreboard"
                             : "NEXT: ROUND \(viewModel.currentRoundNumber) OF \(viewModel.totalRounds)")
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .tracking(0.8)
                            .foregroundStyle(HangmanPalette.plum)
                        PrimaryAction(
                            title: viewModel.isMatchComplete ? "View final match result" : "Next round",
                            symbol: "arrow.right"
                        ) {
                            viewModel.playUISelection()
                            viewModel.continueAfterRoundResult()
                        }
                    }
                    .padding(28)
                    .frame(maxWidth: 640)
                    .background(.white.opacity(0.91), in: RoundedRectangle(cornerRadius: 30, style: .continuous))
                    .shadow(color: HangmanPalette.plum.opacity(0.1), radius: 20, y: 8)
                }
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
        }
    }
}

private struct MovieResultPosterCard: View {
    let movie: TMDBMovie

    var body: some View {
        HStack(spacing: 16) {
            TMDBPosterImage(url: movie.posterURL, width: 112, height: 168)
                .accessibilityLabel("Poster for \(movie.displayTitle)")
            VStack(alignment: .leading, spacing: 7) {
                Text("MOVIE REVEALED")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .tracking(1.1)
                    .foregroundStyle(HangmanPalette.plum)
                Text(movie.displayTitle)
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(HangmanPalette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let year = movie.releaseYear {
                    Text(year)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(HangmanPalette.plum)
                }
                if let language = movie.originalLanguage, !language.isEmpty {
                    Text(Locale.current.localizedString(forLanguageCode: language) ?? language.uppercased())
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(HangmanPalette.plum.opacity(0.9))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(HangmanPalette.lavender.opacity(0.42), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(HangmanPalette.lavender, lineWidth: 1.2)
        }
        .accessibilityElement(children: .combine)
    }
}

struct MatchResultScreen: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                BrandHeader(viewModel: viewModel, subtitle: "Match complete")
                    .padding(.top, 12)
                VStack(spacing: 18) {
                    Image(systemName: viewModel.isMatchDraw ? "sparkles" : "trophy.fill")
                        .font(.system(size: 46, weight: .semibold))
                        .foregroundStyle(viewModel.isMatchDraw ? HangmanPalette.plum : HangmanPalette.butter)
                        .padding(22)
                        .background(HangmanPalette.lavender.opacity(0.7), in: Circle())

                    if viewModel.isMatchDraw {
                        ScreenHeading(title: "IT'S A DRAW!", detail: "A perfectly even match. You both played beautifully.")
                    } else if let winner = viewModel.matchWinner {
                        VStack(spacing: 6) {
                            Text("CONGRATULATIONS, \(viewModel.displayName(for: winner).uppercased())!")
                                .font(.system(size: 30, weight: .heavy, design: .rounded))
                                .foregroundStyle(HangmanPalette.ink)
                                .multilineTextAlignment(.center)
                            Text("YOU WON!")
                                .font(.system(size: 25, weight: .black, design: .rounded))
                                .tracking(1.1)
                                .foregroundStyle(HangmanPalette.plum)
                        }
                    }

                    Text("FINAL MATCH SCORE")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .tracking(1.2)
                        .foregroundStyle(HangmanPalette.plum)
                    Scoreboard(viewModel: viewModel)
                    Text("\(viewModel.completedRounds) rounds played")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(HangmanPalette.plum)
                    PrimaryAction(title: "Play again", symbol: "arrow.clockwise") {
                        viewModel.playUISelection()
                        viewModel.playAgain()
                    }
                    Button("Back to home") {
                        viewModel.playUISelection()
                        viewModel.returnHome()
                    }
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(HangmanPalette.plum)
                }
                .padding(28)
                .frame(maxWidth: 680)
                .background(.white.opacity(0.93), in: RoundedRectangle(cornerRadius: 30, style: .continuous))
                .shadow(color: HangmanPalette.plum.opacity(0.12), radius: 22, y: 9)
            }
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
    }
}

struct CelebrationOverlay: View {
    private let colors: [Color] = [
        HangmanPalette.red,
        HangmanPalette.butter,
        HangmanPalette.sage,
        HangmanPalette.lavender,
        HangmanPalette.plum
    ]

    var body: some View {
        GeometryReader { geometry in
            TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: false)) { timeline in
                ZStack {
                    Canvas { context, size in
                        let time = timeline.date.timeIntervalSinceReferenceDate
                        for index in 0..<72 {
                            let fraction = (Double(index) * 0.173 + time * 0.13).truncatingRemainder(dividingBy: 1)
                            let x = CGFloat((index * 47) % 100) / 100 * size.width
                            let y = CGFloat(fraction) * size.height
                            let width: CGFloat = index.isMultiple(of: 3) ? 7 : 4
                            let rect = CGRect(x: x, y: y, width: width, height: width * 1.8)
                            context.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(colors[index % colors.count].opacity(0.64)))
                        }
                    }
                    ForEach(0..<14, id: \.self) { index in
                        let time = timeline.date.timeIntervalSinceReferenceDate
                        let cycle = (Double(index) * 0.219 - time * 0.035).truncatingRemainder(dividingBy: 1)
                        let progress = cycle < 0 ? cycle + 1 : cycle
                        Image(systemName: celebrationSymbol(for: index))
                            .font(.system(size: index.isMultiple(of: 3) ? 32 : 24, weight: .semibold))
                            .foregroundStyle(colors[index % colors.count].opacity(0.76))
                            .position(
                                x: geometry.size.width * CGFloat((index * 31 + 9) % 95 + 3) / 100,
                                y: geometry.size.height * CGFloat(progress)
                            )
                    }
                }
            }
            .ignoresSafeArea()
        }
        .accessibilityHidden(true)
    }

    private func celebrationSymbol(for index: Int) -> String {
        switch index % 4 {
        case 0: "balloon.fill"
        case 1: "star.fill"
        case 2: "sparkles"
        default: "party.popper.fill"
        }
    }
}
