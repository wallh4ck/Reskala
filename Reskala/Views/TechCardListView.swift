import SwiftUI

struct TechCardListView: View {
    @EnvironmentObject private var store: TechCardStore
    @State private var isCreating = false

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(CardCategory.allCases) { category in
                        NavigationLink {
                            CategoryTechCardsView(category: category)
                        } label: {
                            CategoryFolderRow(
                                category: category,
                                count: store.cards.filter { $0.category == category }.count
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
            .background(Color.reskalaBackground.ignoresSafeArea())
            .navigationTitle("Техкарты")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink {
                        DataTransferView()
                    } label: {
                        Image(systemName: "arrow.up.arrow.down.circle")
                    }
                    .accessibilityLabel("Импорт и экспорт")
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isCreating = true
                    } label: {
                        Image(systemName: "plus.circle.fill").font(.title2)
                    }
                    .accessibilityLabel("Добавить техкарту")
                }
            }
            .toolbarBackground(Color.reskalaBackground.opacity(0.92), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .navigationDestination(isPresented: $isCreating) {
                TechCardEditorView(card: nil)
            }
        }
    }

}

private struct CategoryFolderRow: View {
    let category: CardCategory
    let count: Int

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "folder.fill")
                .font(.title2)
                .foregroundStyle(.reskalaMintText)
                .frame(width: 52, height: 44)
                .background(Color.reskalaMint, in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                Text(category.rawValue)
                    .font(.headline)
                    .foregroundStyle(.reskalaText)
                Text("\(count) \(cardWord(for: count))")
                    .font(.subheadline)
                    .foregroundStyle(.reskalaSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.reskalaSecondary)
        }
        .padding(16)
        .reskalaCard()
    }

    private func cardWord(for count: Int) -> String {
        if (11...14).contains(count % 100) { return "техкарт" }
        switch count % 10 {
        case 1: return "техкарта"
        case 2...4: return "техкарты"
        default: return "техкарт"
        }
    }
}

struct CategoryTechCardsView: View {
    @EnvironmentObject private var store: TechCardStore
    let category: CardCategory
    @State private var searchText = ""
    @State private var isCreating = false
    @State private var deleteError: String?

    private var cards: [TechCard] {
        store.cards.filter { $0.category == category }
    }

    private var filteredCards: [TechCard] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return cards }
        return cards.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.ingredients.contains { $0.name.localizedCaseInsensitiveContains(query) }
        }
    }

    var body: some View {
        Group {
            if filteredCards.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "folder")
                        .font(.system(size: 42))
                        .foregroundColor(.reskalaSecondary)
                    Text(searchText.isEmpty ? "В папке пока пусто" : "Ничего не найдено")
                        .font(.title2.bold())
                        .foregroundColor(.reskalaText)
                    Text(searchText.isEmpty ? "Нажмите +, чтобы добавить техкарту." : "Попробуйте изменить запрос.")
                        .foregroundColor(.reskalaSecondary)
                }
                .padding(30)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(filteredCards) { card in
                        NavigationLink {
                            TechCardDetailView(card: card)
                        } label: {
                            TechCardRow(card: card)
                        }
                        .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                    .onDelete(perform: deleteCards)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .background(Color.reskalaBackground.ignoresSafeArea())
        .navigationTitle(category.rawValue)
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Название или ингредиент")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { isCreating = true } label: {
                    Image(systemName: "plus.circle.fill").font(.title2)
                }
                .accessibilityLabel("Добавить техкарту в \(category.rawValue)")
            }
        }
        .toolbarBackground(Color.reskalaBackground.opacity(0.92), for: .navigationBar)
        .navigationDestination(isPresented: $isCreating) {
            TechCardEditorView(card: nil, defaultCategory: category)
        }
        .alert("Не удалось удалить", isPresented: Binding(
            get: { deleteError != nil },
            set: { if !$0 { deleteError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(deleteError ?? "")
        }
    }

    private func deleteCards(at offsets: IndexSet) {
        do {
            for index in offsets { try store.delete(filteredCards[index]) }
        } catch {
            deleteError = error.localizedDescription
        }
    }
}

private struct TechCardRow: View {
    let card: TechCard

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 9) {
                CategoryBadge(category: card.category)
                Text(card.name)
                    .font(.headline)
                    .foregroundStyle(.reskalaText)
                Text(card.yieldDescription())
                    .font(.subheadline)
                    .foregroundStyle(.reskalaSecondary)
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.reskalaSecondary)
        }
        .padding(16)
        .reskalaCard()
        .contentShape(Rectangle())
    }
}
