import SwiftUI

struct SoundSettingsView: View {
    @ObservedObject var viewModel: GameViewModel

    private let ink = Color(red: 0.27, green: 0.18, blue: 0.34)
    private let plum = Color(red: 0.45, green: 0.30, blue: 0.53)
    private let lavender = Color(red: 0.88, green: 0.82, blue: 0.94)
    private let ivory = Color(red: 1.00, green: 0.98, blue: 0.92)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    Text("Choose the sounds that make your match feel just right.")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(plum)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)

                    settingsCard(
                        title: "BACKGROUND MUSIC",
                        detail: "Gentle music plays while Hangman is open.",
                        symbol: "music.note",
                        isEnabled: Binding(
                            get: { viewModel.backgroundMusicEnabled },
                            set: { viewModel.setBackgroundMusicEnabled($0) }
                        ),
                        volume: Binding(
                            get: { viewModel.backgroundMusicVolume },
                            set: { viewModel.setBackgroundMusicVolume($0) }
                        ),
                        defaultVolumeText: "28%"
                    )

                    settingsCard(
                        title: "SOUND EFFECTS",
                        detail: "Letter, round and interface sounds.",
                        symbol: "speaker.wave.2.fill",
                        isEnabled: Binding(
                            get: { viewModel.soundEffectsEnabled },
                            set: { viewModel.setSoundEffectsEnabled($0) }
                        ),
                        volume: Binding(
                            get: { viewModel.soundEffectsVolume },
                            set: { viewModel.setSoundEffectsVolume($0) }
                        ),
                        defaultVolumeText: "75%"
                    )

                    VStack(alignment: .leading, spacing: 12) {
                        Text("ABOUT TMDB")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .tracking(1)
                            .foregroundStyle(plum)
                        Image("TMDBLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 82, height: 60)
                            .accessibilityLabel("TMDB logo")
                        Text("This product uses the TMDB API but is not endorsed or certified by TMDB.")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(.white.opacity(0.95), in: RoundedRectangle(cornerRadius: 23, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 23, style: .continuous)
                            .stroke(lavender, lineWidth: 1.4)
                    }
                }
                .padding(22)
                .frame(maxWidth: 680)
                .frame(maxWidth: .infinity)
            }
            .background(Color(red: 0.98, green: 0.95, blue: 0.97).ignoresSafeArea())
            .navigationTitle("Sound Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { viewModel.closeSoundSettings() }
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(plum)
                        .accessibilityLabel("Close sound settings")
                }
            }
        }
        .tint(plum)
    }

    private func settingsCard(
        title: String,
        detail: String,
        symbol: String,
        isEnabled: Binding<Bool>,
        volume: Binding<Double>,
        defaultVolumeText: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(plum)
                    .frame(width: 42, height: 42)
                    .background(lavender.opacity(0.7), in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .tracking(1)
                        .foregroundStyle(plum)
                    Text(detail)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Toggle(title, isOn: isEnabled)
                    .labelsHidden()
                    .tint(plum)
                    .accessibilityLabel(title == "BACKGROUND MUSIC" ? "Background music on or off" : "Sound effects on or off")
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Volume")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(ink)
                    Spacer()
                    Text("\(Int((volume.wrappedValue * 100).rounded()))%")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundStyle(plum)
                        .monospacedDigit()
                        .accessibilityLabel("\(Int((volume.wrappedValue * 100).rounded())) percent")
                }
                Slider(value: volume, in: 0...1, onEditingChanged: { isEditing in
                    if !isEditing {
                        viewModel.playUISelection()
                    }
                })
                .tint(plum)
                .accessibilityLabel(title == "BACKGROUND MUSIC" ? "Background music volume" : "Sound effects volume")
                .accessibilityValue("\(Int((volume.wrappedValue * 100).rounded())) percent")
                Text("Default level: \(defaultVolumeText)")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(plum.opacity(0.85))
            }
            .disabled(!isEnabled.wrappedValue)
            .opacity(isEnabled.wrappedValue ? 1 : 0.5)
        }
        .padding(18)
        .background(.white.opacity(0.95), in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 23, style: .continuous)
                .stroke(lavender, lineWidth: 1.4)
        }
    }
}
