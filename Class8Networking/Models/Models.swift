
import Foundation

struct OpenLibrarySearchResponse: Decodable {
    let start: Int?
    let numFound: Int?
    let docs: [BookDoc]

    enum CodingKeys: String, CodingKey {
        case start
        case numFound = "num_found"
        case docs
    }
}

struct BookDoc: Decodable, Identifiable, Equatable {
    let key: String
    let title: String?
    let authorName: [String]?
    let firstPublishYear: Int?
    let editionCount: Int?
    let coverI: Int?

    enum CodingKeys: String, CodingKey {
        case key
        case title
        case authorName = "author_name"
        case firstPublishYear = "first_publish_year"
        case editionCount = "edition_count"
        case coverI = "cover_i"
    }

    var id: String { key }

    var authorText: String {
        if let authorName, !authorName.isEmpty {
            return authorName.joined(separator: ", ")
        }
        return "Unknown author"
    }

    var yearText: String {
        firstPublishYear.map(String.init) ?? "—"
    }

    var coverURL: URL? {
        guard let coverI else { return nil }
        return URL(string: "https://covers.openlibrary.org/b/id/\(coverI)-M.jpg")
    }
}
