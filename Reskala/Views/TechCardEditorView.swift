import SwiftUI

struct TechCardEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: TechCardStore
    @StateObject private var draft: TechCardDraft
    @State private var showsValidationError = false
    @State private var saveError: String?

    private let originalCard: TechCard?

    init(card: TechCard?, defaultCategory: CardCategory = .coffee) {
        originalCard = card
        _draft = StateObject(wrappedValue: TechCardDraft(card: card, defaultCategory: defaultCategory))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                section(title: "Основное") {
                    VStack(alignment: .leading, spacing: 16) {
                        labeledField("Название") {
                            TextField("Например, фильтр V60", text: $draft.name)
                        }
                        labeledField("Режим выхода") {
                            Picker("Режим выхода", selection: $draft.yieldMode) {
                                ForEach(YieldMode.allCases) { mode in
                                    Text(mode.title).tag(mode)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                        labeledField(draft.yieldMode == .grams ? "Базовый выход, г" : "Базовый выход, порций") {
                            TextField("1", text: $draft.baseYield).keyboardType(.numberPad)
                        }
                        labeledField("Итоговый вес готового продукта, г") {
                            TextField("Укажите вручную", text: $draft.outputWeight)
                                .keyboardType(.decimalPad)
                        }
                        labeledField("Категория") {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 105), spacing: 8)], alignment: .leading, spacing: 8) {
                                ForEach(CardCategory.allCases) { category in
                                    Button {
                                        draft.category = category
                                    } label: {
                                        Text(category.rawValue)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(draft.category == category ? .reskalaMintText : .reskalaSecondary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 9)
                                            .background(draft.category == category ? .reskalaMint : .reskalaBackground, in: Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }

                section(title: "Ингредиенты на базовый выход") {
                    VStack(spacing: 12) {
                        ForEach($draft.ingredients) { $ingredient in
                            VStack(spacing: 9) {
                                HStack {
                                    TextField("Ингредиент", text: $ingredient.name)
                                        .textInputAutocapitalization(.sentences)
                                    if draft.ingredients.count > 1 {
                                        Button(role: .destructive) {
                                            draft.removeIngredient(id: ingredient.id)
                                        } label: {
                                            Image(systemName: "minus.circle.fill")
                                        }
                                        .accessibilityLabel("Удалить ингредиент")
                                    }
                                }
                                HStack(spacing: 12) {
                                    TextField("Количество", text: $ingredient.amount)
                                        .keyboardType(.decimalPad)
                                        .multilineTextAlignment(.trailing)
                                        .monospacedDigit()
                                    Picker("Единица", selection: $ingredient.unit) {
                                        Text("г").tag(IngredientUnit.grams)
                                        Text("мл").tag(IngredientUnit.milliliters)
                                        Text("шт. / шот").tag(IngredientUnit.pieces)
                                    }
                                    .pickerStyle(.menu)
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                                }
                            }
                            .padding(.vertical, 3)
                            if ingredient.id != draft.ingredients.last?.id { Divider() }
                        }

                        Button(action: draft.addIngredient) {
                            Label("Добавить ингредиент", systemImage: "plus")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .tint(.reskalaAccent)
                        .padding(.top, 4)
                    }
                }

                section(title: "Приготовление") {
                    VStack(spacing: 12) {
                        ForEach($draft.steps) { $step in
                            let index = draft.steps.firstIndex(where: { $0.id == step.id }) ?? 0
                            VStack(spacing: 8) {
                                HStack(alignment: .top, spacing: 10) {
                                    Text("\(index + 1).")
                                        .font(.headline)
                                        .foregroundStyle(.reskalaAccent)
                                        .padding(.top, 2)
                                    TextField("Описание шага", text: $step.text, axis: .vertical)
                                        .lineLimit(1...5)
                                }
                                HStack {
                                    Spacer()
                                    Button {
                                        draft.moveStep(id: step.id, offset: -1)
                                    } label: {
                                        Image(systemName: "arrow.up")
                                    }
                                    .disabled(index == 0)
                                    .accessibilityLabel("Переместить шаг выше")
                                    Button {
                                        draft.moveStep(id: step.id, offset: 1)
                                    } label: {
                                        Image(systemName: "arrow.down")
                                    }
                                    .disabled(index == draft.steps.count - 1)
                                    .accessibilityLabel("Переместить шаг ниже")
                                    Button(role: .destructive) {
                                        draft.removeStep(id: step.id)
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                    .accessibilityLabel("Удалить шаг")
                                }
                            }
                            if step.id != draft.steps.last?.id { Divider() }
                        }

                        Button(action: draft.addStep) {
                            Label("Добавить шаг", systemImage: "plus")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .tint(.reskalaAccent)
                    }
                }
            }
            .padding(20)
        }
        .background(Color.reskalaBackground.ignoresSafeArea())
        .navigationTitle(originalCard == nil ? "Новая техкарта" : "Редактирование")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Сохранить", action: save).fontWeight(.semibold)
            }
        }
        .toolbarBackground(Color.reskalaBackground.opacity(0.92), for: .navigationBar)
        .alert("Проверьте поля", isPresented: $showsValidationError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Заполните выход, итоговый вес, все ингредиенты и непустые этапы приготовления.")
        }
        .alert("Не удалось сохранить", isPresented: Binding(
            get: { saveError != nil },
            set: { if !$0 { saveError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveError ?? "")
        }
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.headline).foregroundStyle(.reskalaText)
            content().padding(16).reskalaCard()
        }
    }

    private func labeledField<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(.caption).foregroundStyle(.reskalaSecondary)
            content().foregroundStyle(.reskalaText)
        }
    }

    private func save() {
        guard let valid = draft.validated() else {
            showsValidationError = true
            return
        }
        let ingredients = valid.ingredients.enumerated().map { index, value in
            Ingredient(id: value.0, name: value.1, amount: value.2, unit: value.3, sortOrder: index)
        }
        let steps = valid.steps.enumerated().map { index, value in
            PreparationStep(id: value.0, text: value.1, sortOrder: index)
        }
        let card = TechCard(
            id: originalCard?.id ?? UUID(),
            name: valid.name,
            category: draft.category,
            yieldMode: draft.yieldMode,
            baseYield: valid.baseYield,
            outputWeight: valid.outputWeight,
            modifiedAt: Date(),
            ingredients: ingredients,
            preparationSteps: steps
        )
        do {
            try store.save(card)
            dismiss()
        } catch {
            saveError = error.localizedDescription
        }
    }
}
