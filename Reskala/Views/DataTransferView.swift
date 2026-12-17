import SwiftUI

struct DataTransferView: View {
    @EnvironmentObject private var store: TechCardStore
    @StateObject private var model = DataTransferViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Резервная копия")
                        .font(.title2.bold())
                        .foregroundStyle(.reskalaText)
                    Text("Файл появится в Files → На iPhone → Reskala.")
                        .font(.subheadline)
                        .foregroundStyle(.reskalaSecondary)
                    Button {
                        model.export(cards: store.cards)
                    } label: {
                        Label("Экспорт", systemImage: "square.and.arrow.up")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.reskalaAccent)
                }
                .padding(16)
                .reskalaCard()

                VStack(alignment: .leading, spacing: 12) {
                    Text("JSON в папке Reskala")
                        .font(.title2.bold())
                        .foregroundStyle(.reskalaText)
                    Text("Импорт полностью заменяет текущую базу.")
                        .font(.subheadline)
                        .foregroundStyle(.reskalaSecondary)

                    if model.jsonFiles.isEmpty {
                        Text("Положите JSON-файлы в Files → Reskala и вернитесь на этот экран.")
                            .foregroundStyle(.reskalaSecondary)
                            .padding(.vertical, 12)
                    } else {
                        ForEach(model.jsonFiles, id: \.self) { url in
                            VStack(alignment: .leading, spacing: 10) {
                                Text(url.lastPathComponent)
                                    .font(.headline)
                                    .foregroundStyle(.reskalaText)
                                Button {
                                    model.importFile(url, store: store)
                                } label: {
                                    Text("Импортировать")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(Color.reskalaAccent, in: RoundedRectangle(cornerRadius: 10))
                                }
                            }
                            .padding(14)
                            .background(Color.reskalaBackground, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
                .padding(16)
                .reskalaCard()
            }
            .padding(20)
        }
        .background(Color.reskalaBackground.ignoresSafeArea())
        .navigationTitle("Данные")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.reskalaBackground.opacity(0.92), for: .navigationBar)
        .onAppear { model.reload() }
        .alert(item: $model.alert) { value in
            Alert(title: Text(value.title), message: Text(value.message), dismissButton: .default(Text("OK")))
        }
    }
}
