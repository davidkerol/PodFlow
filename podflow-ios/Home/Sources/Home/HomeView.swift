import SwiftUI
import DesignSystem
import CoreModels

public struct HomeView: View {
    @State private var viewModel: HomeViewModel
    @State private var manualTasteInput: String = ""
    @State private var pulse = false

    /// Home doesn't know Episode Detail exists — per the architecture's rule
    /// that feature modules never import each other. It just reports that an
    /// episode was picked; the App composition root decides what to do with
    /// that. This is the callback `pendingEffect` was waiting for since
    /// Milestone 2.
    private let onEpisodeSelected: (Episode) -> Void

    public init(viewModel: HomeViewModel = HomeViewModel(), onEpisodeSelected: @escaping (Episode) -> Void = { _ in }) {
        self._viewModel = State(initialValue: viewModel)
        self.onEpisodeSelected = onEpisodeSelected
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PFSpacing.sectionGap) {
                content
            }
            .padding(PFSpacing.screenMargin)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(PFColor.canvas)
        .task { viewModel.handle(.onAppear) }
        .onChange(of: viewModel.pendingEffect) { _, effect in
            guard case .episodeSelected(let episode) = effect else { return }
            onEpisodeSelected(episode)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state.phase {
        case .loading:
            loadingState

        case .ready:
            if let pick = viewModel.state.currentPick {
                HeroCardView(
                    episode: pick,
                    onTap: { viewModel.handle(.selectHero) },
                    onNotThisOne: { viewModel.handle(.notThisOne) }
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            if !viewModel.state.alternates.isEmpty {
                AlternatePickRow(alternates: viewModel.state.alternates) { episode in
                    viewModel.handle(.selectAlternate(episode))
                }
            }

        case .noTasteSignal:
            noTasteSignalState

        case .offline:
            offlineState

        case .alternatesExhausted:
            if let pick = viewModel.state.currentPick {
                HeroCardView(
                    episode: pick,
                    onTap: { viewModel.handle(.selectHero) },
                    onNotThisOne: {} // nothing left to advance to
                )
            }
            closingState
        }
    }

    // MARK: - Empty / loading states

    private var loadingState: some View {
        PFCard(style: .hero) {
            VStack(spacing: PFSpacing.sm) {
                Circle()
                    .fill(PFColor.ember400)
                    .frame(width: 32, height: 32)
                    .opacity(pulse ? 0.4 : 1.0)
                    .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulse)
                    .onAppear { pulse = true }
                Text("Finding today's pick")
                    .pfCallout()
                    .foregroundStyle(PFColor.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, PFSpacing.xl)
        }
        .accessibilityLabel("Finding today's pick")
    }

    private var noTasteSignalState: some View {
        PFCard(style: .hero) {
            VStack(alignment: .leading, spacing: PFSpacing.md) {
                Text("Tell us one show or host you like")
                    .pfTitle2()
                    .foregroundStyle(PFColor.textPrimary)

                TextField("A show, a host, anything", text: $manualTasteInput)
                    .pfBody()
                    .padding(PFSpacing.sm)
                    .background(PFColor.surfaceElevated)
                    .pfCornerRadius(PFRadius.sm)

                PFButton("Get my first pick", variant: .primary, isEnabled: !manualTasteInput.isEmpty) {
                    viewModel.handle(.retry)
                }
            }
        }
    }

    private var offlineState: some View {
        PFCard(style: .hero) {
            VStack(alignment: .leading, spacing: PFSpacing.sm) {
                Text("You're offline")
                    .pfHeadline()
                    .foregroundStyle(PFColor.textPrimary)
                Text("We'll find today's pick as soon as you're back online.")
                    .pfCallout()
                    .foregroundStyle(PFColor.textSecondary)
                PFButton("Try again", variant: .secondary) {
                    viewModel.handle(.retry)
                }
            }
        }
    }

    private var closingState: some View {
        Text("That's today's picks — check back tomorrow.")
            .pfFootnote()
            .foregroundStyle(PFColor.textTertiary)
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
    }
}

#Preview {
    HomeView()
}
