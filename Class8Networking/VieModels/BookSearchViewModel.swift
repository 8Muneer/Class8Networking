
import Foundation
import Combine

@MainActor
final class BookSearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published private(set) var books: [BookDoc] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?

    private var page: Int = 1
    private let limit: Int = 20
    private var canLoadMore: Bool = true
    private var cancellables = Set<AnyCancellable>()

    init() {
        $query
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .removeDuplicates()
            .debounce(for: .milliseconds(400), scheduler: RunLoop.main)
            .sink { [weak self] newQuery in
                guard let self else { return }
                Task { await self.startNewSearch(newQuery) }
            }
            .store(in: &cancellables)
    }

    private func startNewSearch(_ newQuery: String) async {
        errorMessage = nil
        page = 1
        canLoadMore = true
        books = []

        guard !newQuery.isEmpty else { return }
        await loadNextPage()
    }

    func loadMoreIfNeeded(currentItem: BookDoc) async {
        guard currentItem == books.last else { return }
        await loadNextPage()
    }

    func refresh() async {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        await startNewSearch(q)
    }

    private func loadNextPage() async {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        guard !isLoading, canLoadMore else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await OpenLibraryAPI.search(query: q, page: page, limit: limit)
            if response.docs.isEmpty {
                canLoadMore = false
                return
            }
            books.append(contentsOf: response.docs)
            page += 1

            if let total = response.numFound, books.count >= total {
                canLoadMore = false
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
