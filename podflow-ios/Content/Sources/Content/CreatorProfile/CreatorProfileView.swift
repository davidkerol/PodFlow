import SwiftUI
import DesignSystem
import CoreModels

public struct CreatorProfileView: View {
    @State private var viewModel: CreatorProfileViewModel
    private let onShowSelected: (Show) -> Void

    public init(creator: Creator, onShowSelected: @escaping (Show) -> Void = { _ in }) {
        self._viewModel = State(initialValue: CreatorProfileViewModel(creator: creator))
        self.onShowSelected = onShowSelected
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PFSpacing.sectionGap) {
                VStack(alignment: .leading, spacing: PFSpacing.sm) {
                    PFAvatar(name: viewModel.creator.name, size: 64)
                    Text(viewModel.creator.name).pfTitle1().foregroundStyle(PFColor.textPrimary)
                    if !viewModel.creator.bio.isEmpty {
                        Text(viewModel.creator.bio).pfBody().foregroundStyle(PFColor.textSecondary)
                    }
                }

                switch viewModel.state.phase {
                case .loading:
                    ProgressView().tint(PFColor.ember500).frame(maxWidth: .infinity).padding(.vertical, PFSpacing.xxl)

                case .error:
                    VStack(spacing: PFSpacing.sm) {
                        Text("Couldn't load this profile").pfCallout().foregroundStyle(PFColor.textSecondary)
                        PFButton("Try again", variant: .secondary) { viewModel.handle(.retry) }
                    }
                    .frame(maxWidth: .infinity)

                case .ready:
                    VStack(alignment: .leading, spacing: PFSpacing.sm) {
                        Text("Shows").pfCaption().foregroundStyle(PFColor.textTertiary)
                        ForEach(viewModel.state.shows) { show in
                            Button { viewModel.handle(.selectShow(show)) } label: {
                                PFCard(style: .standard) {
                                    Text(show.name).pfSubhead().foregroundStyle(PFColor.textPrimary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(PFSpacing.screenMargin)
        }
        .background(PFColor.canvas)
        .task { viewModel.handle(.onAppear) }
        .onChange(of: viewModel.pendingEffect) { _, effect in
            guard case .showSelected(let show) = effect else { return }
            onShowSelected(show)
        }
    }
}
