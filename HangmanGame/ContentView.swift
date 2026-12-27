import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = GameViewModel()
    @Environment(\.scenePhase) private var scenePhase

    private var backgroundCategory: GameCategory? {
        viewModel.game?.category
    }

    var body: some View {
        ZStack {
            GameBackdrop(category: backgroundCategory)
            if viewModel.screen == .matchResult {
                CelebrationOverlay()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            Group {
                switch viewModel.screen {
                case .home:
                    HomeScreen(viewModel: viewModel)
                case .matchSetup:
                    MatchSetupScreen(viewModel: viewModel)
                        .id(viewModel.matchSetupID)
                case .setup:
                    SetupScreen(viewModel: viewModel)
                        .id(viewModel.challengeSetupID)
                case .handover:
                    HandoverScreen(viewModel: viewModel)
                case .game:
                    GuessingScreen(viewModel: viewModel)
                case .roundResult:
                    RoundResultScreen(viewModel: viewModel)
                case .matchResult:
                    MatchResultScreen(viewModel: viewModel)
                }
            }
            .frame(maxWidth: 1_080)
            .padding(.horizontal, 28)
            .padding(.vertical, 18)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .preferredColorScheme(.light)
        .sheet(isPresented: $viewModel.isSoundSettingsPresented) {
            SoundSettingsView(viewModel: viewModel)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .onAppear {
            viewModel.setAppActive(scenePhase == .active)
        }
        .onChange(of: scenePhase) { _, newPhase in
            viewModel.setAppActive(newPhase == .active)
        }
    }
}
