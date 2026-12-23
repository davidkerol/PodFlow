import CoreModels

public enum SearchIntent {
    case onAppear
    case queryChanged(String)
    case selectRecent(String)
    case removeRecent(String)
    case clear
    case selectShow(Show)
    case selectHost(Creator)
    case selectEpisode(Episode)
}

public enum SearchEffect: Equatable {
    case showSelected(Show)
    case creatorSelected(Creator)
    case episodeSelected(Episode)
}
