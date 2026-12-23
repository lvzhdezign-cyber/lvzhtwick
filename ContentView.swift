import SwiftUI
import PhotosUI

struct ContentView: View {
    @State private var pickerItem: PhotosPickerItem?
    @State private var overlayImage: UIImage?
    @State private var status = "Выбери картинку для экрана пароля"

    private let grid = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                LazyVGrid(columns: grid, spacing: 12) {
                    ForEach([1, 2, 3, 4, 5, 6, 7, 8, 9], id: \.self) { d in
                        TileView(digit: d, image: overlayImage)
                    }
                }
                TileView(digit: 0, image: overlayImage)

                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Text("Выбрать картинку (lvzhtwick)")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .onChange(of: pickerItem) { item in
                    Task {
                        if let data = try? await item?.loadTransferable(type: Data.self),
                           let img = UIImage(data: data) {
                            overlayImage = img
                            status = "Готово к экспорту"
                        }
                    }
                }

                Button("Сохранить нарезку 0–9") {
                    guard let img = overlayImage else { return }
                    do {
                        let files = try PasscodeEngine.shared.exportOverlayTiles(overlayImage: img)
                        status = "Сохранено файлов: \(files.count)"
                    } catch {
                        status = error.localizedDescription
                    }
                }
                .disabled(overlayImage == nil)

                Text(status).font(.footnote).foregroundStyle(.secondary)
            }
            .padding()
            .navigationTitle("lvzhtwick")
        }
    }
}

private struct TileView: View {
    let digit: Int
    let image: UIImage?

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: PasscodeEngine.shared.cropFromOverlay(overlayImage: image, digit: digit, size: CGSize(width: 140, height: 140)))
                    .resizable()
                    .scaledToFill()
            } else {
                Circle().fill(.gray.opacity(0.25))
            }
            Text("\(digit)").foregroundStyle(.white).bold()
        }
        .frame(width: 72, height: 72)
        .clipShape(Circle())
    }
}
