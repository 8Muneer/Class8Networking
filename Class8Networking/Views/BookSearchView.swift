import SwiftUI

struct BookSearchView: View {
    @StateObject private var vm = BookSearchViewModel()

    var body: some View {
        NavigationStack {
            List {
                if !vm.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                   vm.books.isEmpty,
                   !vm.isLoading {
                    ContentUnavailableView(
                        "No results",
                        systemImage: "book",
                        description: Text("Try a different query.")
                    )
                }

                ForEach(vm.books) { book in
                    BookRow(book: book)
                        .onAppear {
                            Task { await vm.loadMoreIfNeeded(currentItem: book) }
                        }
                }

                if vm.isLoading && !vm.books.isEmpty {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                }
            }
            .navigationTitle("Book Search")
            .searchable(text: $vm.query, prompt: "Search books")
            .refreshable { await vm.refresh() }
            .overlay(alignment: .top) {
                if let msg = vm.errorMessage {
                    Text(msg)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .padding(.horizontal)
                        .padding(.top, 8)
                }
            }
        }
    }
}

private struct BookRow: View {
    let book: BookDoc

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: book.coverURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                default:
                    Image(systemName: "book.closed")
                        .resizable()
                        .scaledToFit()
                        .padding(10)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 50, height: 72)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(book.title ?? "Untitled")
                    .font(.headline)
                    .lineLimit(2)

                Text(book.authorText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text("Year: \(book.yearText)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}
