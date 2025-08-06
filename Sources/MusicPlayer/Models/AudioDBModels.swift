import Foundation

public struct AudioDBSearchResponse: Codable {
    public let artists: [AudioDBArtist]?
}

public struct AudioDBAlbumResponse: Codable {
    public let album: [AudioDBAlbum]?
}

public struct AudioDBTrackResponse: Codable {
    public let track: [AudioDBTrack]?
}

public struct AudioDBDiscographyResponse: Codable {
    public let album: [AudioDBDiscography]?
}

public struct AudioDBMusicVideoResponse: Codable {
    public let mvids: [AudioDBMusicVideo]?
}


public struct AudioDBArtist: Codable, Identifiable {
    public let idArtist: String?
    public let strArtist: String?
    public let strArtistStripped: String?
    public let strArtistAlternate: String?
    public let strLabel: String?
    public let idLabel: String?
    public let intFormedYear: String?
    public let intBornYear: String?
    public let intDiedYear: String?
    public let strDisbanded: String?
    public let strStyle: String?
    public let strGenre: String?
    public let strMood: String?
    public let strWebsite: String?
    public let strFacebook: String?
    public let strTwitter: String?
    public let strBiographyEN: String?
    public let strGender: String?
    public let intMembers: String?
    public let strCountry: String?
    public let strCountryCode: String?
    public let strArtistThumb: String?
    public let strArtistLogo: String?
    public let strArtistCutout: String?
    public let strArtistClearart: String?
    public let strArtistWideThumb: String?
    public let strArtistFanart: String?
    public let strArtistFanart2: String?
    public let strArtistFanart3: String?
    public let strArtistFanart4: String?
    public let strArtistBanner: String?
    public let strMusicBrainzID: String?
    public let strISNIcode: String?
    public let strLastFMChart: String?
    public let strLocked: String?
    
    public var id: String { idArtist ?? UUID().uuidString }
    
    public var name: String { strArtist ?? "Unknown Artist" }
    public var genre: String { strGenre ?? "Unknown" }
    public var country: String { strCountry ?? "Unknown" }
    public var formedYear: Int? { 
        guard let yearString = intFormedYear else { return nil }
        return Int(yearString)
    }
    public var biography: String { strBiographyEN ?? "" }
    public var thumbnailURL: URL? {
        guard let urlString = strArtistThumb else { return nil }
        return URL(string: urlString)
    }
    public var smallThumbnailURL: URL? {
        guard let urlString = strArtistThumb else { return nil }
        return URL(string: "\(urlString)/small")
    }
}

public struct AudioDBAlbum: Codable, Identifiable {
    public let idAlbum: String?
    public let idArtist: String?
    public let idLabel: String?
    public let strAlbum: String?
    public let strAlbumStripped: String?
    public let strArtist: String?
    public let strArtistStripped: String?
    public let intYearReleased: String?
    public let strStyle: String?
    public let strGenre: String?
    public let strLabel: String?
    public let strReleaseFormat: String?
    public let intSales: String?
    public let strAlbumThumb: String?
    public let strAlbumThumbHQ: String?
    public let strAlbumThumbBack: String?
    public let strAlbumCDart: String?
    public let strAlbumSpine: String?
    public let strAlbum3DCase: String?
    public let strAlbum3DFlat: String?
    public let strAlbum3DFace: String?
    public let strAlbum3DThumb: String?
    public let strDescriptionEN: String?
    public let intLoved: String?
    public let intScore: String?
    public let intScoreVotes: String?
    public let strReview: String?
    public let strMood: String?
    public let strTheme: String?
    public let strSpeed: String?
    public let strLocation: String?
    public let strMusicBrainzID: String?
    public let strMusicBrainzArtistID: String?
    public let strAllMusicID: String?
    public let strBBCReviewID: String?
    public let strRateYourMusicID: String?
    public let strDiscogsID: String?
    public let strWikidataID: String?
    public let strWikipediaID: String?
    public let strGeniusID: String?
    public let strLyricFind: String?
    public let strMusicMozID: String?
    public let strItunesID: String?
    public let strAmazonID: String?
    public let strLocked: String?
    
    public var id: String { idAlbum ?? UUID().uuidString }
    
    public var name: String { strAlbum ?? "Unknown Album" }
    public var artist: String { strArtist ?? "Unknown Artist" }
    public var year: Int? {
        guard let yearString = intYearReleased else { return nil }
        return Int(yearString)
    }
    public var genre: String { strGenre ?? "Unknown" }
    public var description: String { strDescriptionEN ?? "" }
    public var thumbnailURL: URL? {
        guard let urlString = strAlbumThumb else { return nil }
        return URL(string: urlString)
    }
    public var smallThumbnailURL: URL? {
        guard let urlString = strAlbumThumb else { return nil }
        return URL(string: "\(urlString)/small")
    }
}

public struct AudioDBTrack: Codable, Identifiable {
    public let idTrack: String?
    public let idAlbum: String?
    public let idArtist: String?
    public let idLyric: String?
    public let idIMVDB: String?
    public let strTrack: String?
    public let strAlbum: String?
    public let strArtist: String?
    public let strArtistAlternate: String?
    public let intCD: String?
    public let intDuration: String?
    public let strGenre: String?
    public let strMood: String?
    public let strStyle: String?
    public let strTheme: String?
    public let strDescriptionEN: String?
    public let strTrackThumb: String?
    public let strTrack3DCase: String?
    public let strTrackLyrics: String?
    public let strMusicVid: String?
    public let strMusicVidDirector: String?
    public let strMusicVidCompany: String?
    public let strMusicVidScreen1: String?
    public let strMusicVidScreen2: String?
    public let strMusicVidScreen3: String?
    public let intMusicVidViews: String?
    public let intMusicVidLikes: String?
    public let intMusicVidDislikes: String?
    public let intMusicVidFavorites: String?
    public let intMusicVidComments: String?
    public let intTrackNumber: String?
    public let intLoved: String?
    public let intScore: String?
    public let intScoreVotes: String?
    public let strMusicBrainzID: String?
    public let strMusicBrainzAlbumID: String?
    public let strMusicBrainzArtistID: String?
    public let strLocked: String?
    
    public var id: String { idTrack ?? UUID().uuidString }
    
    public var name: String { strTrack ?? "Unknown Track" }
    public var album: String { strAlbum ?? "Unknown Album" }
    public var artist: String { strArtist ?? "Unknown Artist" }
    public var trackNumber: Int? {
        guard let trackString = intTrackNumber else { return nil }
        return Int(trackString)
    }
    public var duration: TimeInterval {
        guard let durationString = intDuration,
              let durationMs = Double(durationString) else { return 0 }
        return durationMs / 1000.0 // Convert milliseconds to seconds
    }
    public var genre: String { strGenre ?? "Unknown" }
    public var description: String { strDescriptionEN ?? "" }
    public var lyrics: String { strTrackLyrics ?? "" }
    public var musicVideoURL: URL? {
        guard let urlString = strMusicVid else { return nil }
        return URL(string: urlString)
    }
    public var thumbnailURL: URL? {
        guard let urlString = strTrackThumb else { return nil }
        return URL(string: urlString)
    }
}

public struct AudioDBDiscography: Codable, Identifiable {
    public let strAlbum: String?
    public let intYearReleased: String?
    
    public var id: String { strAlbum ?? UUID().uuidString }
    
    public var name: String { strAlbum ?? "Unknown Album" }
    public var year: Int? {
        guard let yearString = intYearReleased else { return nil }
        return Int(yearString)
    }
}

public struct AudioDBMusicVideo: Codable, Identifiable {
    public let idArtist: String?
    public let idAlbum: String?
    public let idTrack: String?
    public let strTrack: String?
    public let strTrackThumb: String?
    public let strMusicVid: String?
    public let strDescriptionEN: String?
    
    public var id: String { idTrack ?? UUID().uuidString }
    
    public var trackName: String { strTrack ?? "Unknown Track" }
    public var description: String { strDescriptionEN ?? "" }
    public var videoURL: URL? {
        guard let urlString = strMusicVid else { return nil }
        return URL(string: urlString)
    }
    public var thumbnailURL: URL? {
        guard let urlString = strTrackThumb else { return nil }
        return URL(string: urlString)
    }
}


extension AudioDBTrack {
    public func toSong() -> Song {
        return Song(
            title: name,
            artist: artist,
            album: album,
            duration: duration,
            artworkURL: thumbnailURL,
            sourceURL: musicVideoURL
        )
    }
}

extension AudioDBAlbum {
    public func toSong() -> Song {
        return Song(
            title: name,
            artist: artist,
            album: name,
            duration: 180.0, // Default duration
            artworkURL: thumbnailURL,
            sourceURL: nil
        )
    }
}
