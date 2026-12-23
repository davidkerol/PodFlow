# PodFlow iOS — Milestones 1, 2 & 3

## What's here

- `DesignSystem/` — tokens and five reusable components (`PFButton`, `PFCard`, `PFChip`, `PFAvatar`, `PFTabBar`). No dependencies on anything else.
- `CoreModels/` — new in Milestone 3: `Episode`, `Show`, `Creator`, `Clip`, extracted from `Home` once Content, Search, and Home all needed the same types. `Show` now carries a real `Creator` (name + bio) instead of a bare `hostName: String`.
- `Authentication/` — `AuthSession` (guest by default, never blocking), Sign in with Apple via async/await, Keychain persistence.
- `Home/` — the daily pick + bounded 3-item alternate row. Now depends on `CoreModels` instead of owning its own copy of `Episode`/`Show`.
- `Content/` — new in Milestone 3: `EpisodeDetailView` (the Preview/Detail screen Home's hero has been waiting to navigate to since Milestone 2), `ShowPageView` (episodes + clips for a show, follow action), `CreatorProfileView` (bio + hosted shows — deliberately no follower counts or vanity metrics, matching the Creator Dashboard spec's restraint).
- `Search/` — new in Milestone 3: full implementation of the Search spec — recent searches, a trending fallback shown only when there's little personal history, live results grouped Shows → Hosts → Episodes, debounced so per-keystroke motion never fires, a single character deliberately shows nothing.
- `App/` — composition root. `RootContentView.swift` is new: the one file allowed to import every feature package, wiring Home → Episode Detail → Show → Creator navigation, plus a temporary search icon (see below).

## The one manual step

1. Xcode → File → New → Project → iOS App, name it `PodFlow`, iOS 17 minimum deployment target.
2. File → Add Package Dependencies → Add Local... → add in this order: `DesignSystem`, `CoreModels`, `Authentication`, `Home`, `Content`, `Search`. (Order matters — later ones depend on earlier ones.)
3. Delete the default `ContentView.swift`, drag in the five files from `App/`.
4. Add the "Sign in with Apple" capability in Signing & Capabilities.
5. Build and run. You'll land on Home; tapping the daily pick now actually navigates to Episode Detail, and from there to the Show page and Creator profile.

## What actually changed this milestone

**Models moved to `CoreModels`.** `Home/Sources/Home/Models/Episode.swift` is now an empty file with a comment, not deleted — files already written to the shared output folder can't be removed, only edited, so that's the honest way to represent "this moved," not silently leaving a stale duplicate type behind.

**Navigation is real now, within the boundary that exists.** Home's `pendingEffect` now actually pushes to Episode Detail via `RootContentView`. From there, tapping the show name or host pushes to the Show page or Creator profile, and both of those can push right back to another episode. Watching an episode still doesn't do anything — `EpisodeDetailView`'s `onWatch` closure is wired but empty, because the Player doesn't exist yet. Same honest-boundary pattern as Milestone 2, just one screen further along.

**Search's entry point is temporary.** Its real home is an icon on Discover, per its own spec — Discover doesn't exist yet, so it's reachable from a toolbar icon on Home for now, called out explicitly in `RootContentView.swift` so it doesn't get mistaken for the intended final placement.

## Running tests

```
cd DesignSystem && swift test
cd ../CoreModels && swift test
cd ../Authentication && swift test
cd ../Home && swift test
cd ../Content && swift test
cd ../Search && swift test
```

Worth reading closely: `ShowPageViewModelTests` (follow/unfollow persists through the repository, not just local state), `EpisodeDetailViewModelTests` (thumbs up/down are mutually exclusive and toggle off on re-tap), and `SearchViewModelTests` (the single-character suppression and the debounce not firing a search early — this one is the most async-sensitive test in the codebase, and its `waitForSettled` helper polls for a terminal phase specifically to avoid catching the transient `.searching` state and asserting against it).

All 56 Swift files verified structurally (brace/paren/bracket balance) plus a targeted grep confirming no leftover `hostName` usages after the model refactor. Still no Swift toolchain in this sandbox to actually compile — that's on you before moving to Milestone 4.

## Next milestone

The Player — the last piece `EpisodeDetailView.onWatch` is waiting for.
