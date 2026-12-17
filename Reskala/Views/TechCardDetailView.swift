import SwiftUI

private enum DetailField: Hashable {
    case yield
    case ingredient(UUID)
}

struct TechCardDetailView: View {
    @EnvironmentObject private var store: TechCardStore
    @State private var desiredYield: Double
    @State private var yieldText: String
    @State private var ingredientInputs: [UUID: String] = [:]
    @State private var lastFocusedField: DetailField?
    @FocusState private var focusedField: DetailField?

    private let cardID: UUID
    private let maximumYield = 100_000

    init(card: TechCard) {
        cardID = card.id
        _desiredYield = State(initialValue: Double(card.baseYield))
        _yieldText = State(initialValue: String(card.baseYield))
    }

    var body: some View {
        Group {
            if let card = store.card(id: cardID) {
                detail(card: card)
            } else {
                Text("Техкарта удалена").foregroundColor(.reskalaSecondary)
            }
        }
        .background(Color.reskalaBackground.ignoresSafeArea())
    }

    private func detail(card: TechCard) -> some View {
        let sliderUpperBound = min(
            Double(maximumYield),
            max(100, max(Double(card.baseYield) * 3, desiredYield))
        )

        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    CategoryBadge(category: card.category)
                    Text(card.name)
                        .font(.largeTitle.bold())
                        .foregroundStyle(.reskalaText)
                }

                if card.yieldMode == .grams {
                    VStack(spacing: 14) {
                        Text(card.yieldMode.sliderTitle)
                            .font(.headline)
                            .foregroundStyle(.reskalaSecondary)
                        HStack(alignment: .firstTextBaseline, spacing: 7) {
                            Text("\(Int(desiredYield))")
                                .font(.system(size: 52, weight: .bold, design: .rounded))
                                .monospacedDigit()
                            Text("г").font(.title2.bold())
                        }
                        .foregroundStyle(.reskalaAccent)
                        HStack(spacing: 12) {
                            Slider(value: Binding(
                                get: { desiredYield },
                                set: { newValue in
                                    desiredYield = newValue
                                    yieldText = String(Int(newValue))
                                    resetIngredientFields(card: card)
                                }
                            ), in: 1...sliderUpperBound, step: 1)
                            .tint(.reskalaAccent)
                            .accessibilityLabel(card.yieldMode.sliderTitle)
                            TextField("г", text: $yieldText)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .monospacedDigit()
                                .foregroundStyle(.reskalaAccent)
                                .frame(width: 90)
                                .padding(8)
                                .background(Color.reskalaBackground, in: RoundedRectangle(cornerRadius: 8))
                                .focused($focusedField, equals: .yield)
                                .onSubmit { focusedField = nil }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(22)
                    .reskalaCard()
                }

                Text("Ингредиенты")
                    .font(.title2.bold())
                    .foregroundStyle(.reskalaText)

                VStack(spacing: 10) {
                    ForEach(card.sortedIngredients) { ingredient in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(ingredient.name)
                                .foregroundStyle(.reskalaText)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            if card.yieldMode == .grams {
                                TextField("введите своё количество", text: Binding(
                                    get: {
                                        ingredientInputs[ingredient.id] ??
                                            String(card.scaledAmount(for: ingredient, desiredYield: desiredYield))
                                    },
                                    set: { ingredientInputs[ingredient.id] = $0 }
                                ))
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .monospacedDigit()
                                .foregroundStyle(.reskalaAccent)
                                .frame(minWidth: 100, maxWidth: 130)
                                .focused($focusedField, equals: .ingredient(ingredient.id))
                                .onSubmit { focusedField = nil }
                                Text(ingredient.unit.shortName(ingredientName: ingredient.name))
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(.reskalaAccent)
                                    .frame(minWidth: 30, alignment: .leading)
                            } else {
                                Text("\(card.scaledAmount(for: ingredient, desiredYield: desiredYield)) \(ingredient.unit.shortName(ingredientName: ingredient.name))")
                                    .font(.body.weight(.semibold))
                                    .monospacedDigit()
                                    .foregroundStyle(.reskalaAccent)
                                    .frame(minWidth: 82, alignment: .trailing)
                            }
                        }
                        .padding(16)
                        .reskalaCard()
                    }

                    if card.outputWeight > 0 {
                        HStack {
                            Text("Итого").font(.headline).foregroundStyle(.reskalaText)
                            Spacer()
                            Text("\(card.scaledOutputWeight(desiredYield: desiredYield)) г")
                                .font(.headline)
                                .monospacedDigit()
                                .foregroundStyle(.reskalaAccent)
                        }
                        .padding(.horizontal, 4)
                        .padding(.top, 6)
                    }
                }

                if !card.sortedSteps.isEmpty {
                    Text("Приготовление")
                        .font(.title2.bold())
                        .foregroundStyle(.reskalaText)
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(Array(card.sortedSteps.enumerated()), id: \.element.id) { index, step in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(index + 1)")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.reskalaMintText)
                                    .frame(width: 28, height: 28)
                                    .background(Color.reskalaMint, in: Circle())
                                Text(step.text)
                                    .foregroundStyle(.reskalaText)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .padding(16)
                    .reskalaCard()
                }

            }
            .padding(20)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink {
                    TechCardEditorView(card: card)
                } label: {
                    Text("Изменить")
                }
            }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Готово") { focusedField = nil }
            }
        }
        .toolbarBackground(Color.reskalaBackground.opacity(0.92), for: .navigationBar)
        .onChange(of: focusedField) { newFocus in
            if let previous = lastFocusedField, previous != newFocus {
                apply(previous, card: card)
            }
            lastFocusedField = newFocus
        }
        .onChange(of: card.baseYield) { newValue in
            desiredYield = Double(newValue)
            yieldText = String(newValue)
            resetIngredientFields(card: card)
        }
        .animation(.easeOut(duration: 0.15), value: desiredYield)
    }

    private func apply(_ field: DetailField, card: TechCard) {
        guard card.yieldMode == .grams else { return }
        switch field {
        case .yield:
            guard let value = Int(yieldText), value > 0 else {
                yieldText = String(Int(desiredYield))
                return
            }
            desiredYield = Double(min(value, maximumYield))
            yieldText = String(Int(desiredYield))
            resetIngredientFields(card: card)
        case .ingredient(let id):
            guard let ingredient = card.ingredients.first(where: { $0.id == id }),
                  let text = ingredientInputs[id],
                  let enteredAmount = Double(text.replacingOccurrences(of: ",", with: ".")),
                  enteredAmount > 0,
                  enteredAmount.isFinite,
                  ingredient.amount > 0 else {
                if let ingredient = card.ingredients.first(where: { $0.id == id }) {
                    ingredientInputs[id] = String(card.scaledAmount(for: ingredient, desiredYield: desiredYield))
                }
                return
            }
            let coefficient = enteredAmount / ingredient.amount
            let newYield = (Double(card.baseYield) * coefficient).rounded()
            desiredYield = min(Double(maximumYield), max(1, newYield))
            yieldText = String(Int(desiredYield))
            resetIngredientFields(card: card)
        }
    }

    private func resetIngredientFields(card: TechCard) {
        for ingredient in card.ingredients {
            ingredientInputs[ingredient.id] = String(
                card.scaledAmount(for: ingredient, desiredYield: desiredYield)
            )
        }
    }
}
