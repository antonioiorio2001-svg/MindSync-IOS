import SwiftUI
import PhotosUI
import Combine

// 1. MODELLO
struct GalleryItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var moodEmoji: String
    var date: Date
    var title: String
    var location: String
    var description: String
    var rotationAngle: Double
    var uiImage: UIImage? = nil
    
    enum CodingKeys: String, CodingKey {
        case id, moodEmoji, date, title, location, description, rotationAngle
    }
}

// 2. VIEWMODEL
class GalleryViewModel: ObservableObject {
    @Published var items: [GalleryItem] = []
    @Published var justAddedItem: GalleryItem? = nil
    private let itemsFileName = "memories_data.json"
    init() { loadData() }
    func addPhotoFromGallery(image: UIImage, emoji: String) {
        let newId = UUID()
        saveImageToDisk(image: image, id: newId)
        let newItem = GalleryItem(id: newId, moodEmoji: emoji, date: Date(), title: "New Memory", location: "Saved Memory", description: "Tap to write description...", rotationAngle: Double.random(in: -2...2), uiImage: image)
        withAnimation(.spring()) { items.insert(newItem, at: 0); justAddedItem = newItem }
        saveItemsToJSON()
    }
    func deleteItem(_ item: GalleryItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            deleteImageFromDisk(id: item.id); withAnimation(.spring()) { items.remove(at: index) }; saveItemsToJSON()
        }
    }
    private func getDocumentsDirectory() -> URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0] }
    private func saveImageToDisk(image: UIImage, id: UUID) { if let data = image.jpegData(compressionQuality: 0.7) { try? data.write(to: getDocumentsDirectory().appendingPathComponent("\(id.uuidString).jpg")) } }
    private func deleteImageFromDisk(id: UUID) { try? FileManager.default.removeItem(at: getDocumentsDirectory().appendingPathComponent("\(id.uuidString).jpg")) }
    private func loadImageFromDisk(id: UUID) -> UIImage? { if let data = try? Data(contentsOf: getDocumentsDirectory().appendingPathComponent("\(id.uuidString).jpg")) { return UIImage(data: data) }; return nil }
    func saveItemsToJSON() { if let encoded = try? JSONEncoder().encode(items) { try? encoded.write(to: getDocumentsDirectory().appendingPathComponent(itemsFileName)) } }
    func loadData() {
        let url = getDocumentsDirectory().appendingPathComponent(itemsFileName)
        if let data = try? Data(contentsOf: url), var decoded = try? JSONDecoder().decode([GalleryItem].self, from: data) {
            for i in 0..<decoded.count { decoded[i].uiImage = loadImageFromDisk(id: decoded[i].id) }
            self.items = decoded.sorted(by: { $0.date > $1.date })
        }
    }
}

// 3. COMPONENTI UI
struct EmojiPickerView: View {
    var onSelect: (String) -> Void
    @Environment(\.dismiss) var dismiss
    let emojis = ["🥰", "😂", "🔥", "🥺", "😎", "😴", "🥳", "😭", "🧘‍♂️", "👀", "🍕", "🚀", "💀", "🌈", "❤️"]
    var body: some View {
        ZStack { Color(hex: "0f0c29").ignoresSafeArea(); VStack(spacing: 20) { Text("How did you feel?").font(.title2.bold()).foregroundColor(.white).padding(.top, 30); LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 20) { ForEach(emojis, id: \.self) { emoji in Button(action: { onSelect(emoji); dismiss() }) { Text(emoji).font(.system(size: 40)).frame(width: 70, height: 70).background(Color.white.opacity(0.1)).clipShape(Circle()).overlay(Circle().stroke(Color.white.opacity(0.2), lineWidth: 1)) } } }.padding(); Spacer() } }
    }
}
struct WaveBackground: View {
    let amplitude: CGFloat; let totalHeight: CGFloat
    var body: some View { ResponsiveInfinityLine(amplitude: amplitude).stroke(LinearGradient(colors: [.clear, .white.opacity(0.3), .clear], startPoint: .top, endPoint: .bottom), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [5, 10])).frame(height: max(totalHeight, 900)).frame(maxWidth: .infinity) }
}
struct ResponsiveInfinityLine: Shape {
    let amplitude: CGFloat
    func path(in rect: CGRect) -> Path { var path = Path(); let midX = rect.width / 2; path.move(to: CGPoint(x: midX, y: -200)); for y in stride(from: -200, to: rect.height + 200, by: 5) { path.addLine(to: CGPoint(x: midX + (amplitude * sin(y * 0.012)), y: y)) }; return path }
}
struct VineConnector: Shape {
    let start: CGPoint; let end: CGPoint
    func path(in rect: CGRect) -> Path { var path = Path(); path.move(to: start); path.addCurve(to: end, control1: start, control2: CGPoint(x: end.x - (start.x < end.x ? 30 : -30), y: end.y + 40)); return path }
}
struct SmartImageView: View {
    let item: GalleryItem; var contentMode: ContentMode = .fill
    var body: some View { ZStack { if let uiImage = item.uiImage { Image(uiImage: uiImage).resizable().aspectRatio(contentMode: contentMode) } else { Color.white.opacity(0.1) } } }
}
struct TimelineRow: View {
    let item: GalleryItem; let index: Int; let prevItem: GalleryItem?
    let screenWidth: CGFloat; let amplitude: CGFloat; let xOffset: CGFloat; let cardSize: CGFloat
    var namespace: Namespace.ID; let isExpanded: Bool; let onTap: () -> Void; var primaryColor: Color
    var body: some View {
        let rowHeight: CGFloat = 180; let yPos = CGFloat(index) * rowHeight + 100; let midX = screenWidth / 2; let lineX = midX + (amplitude * sin(yPos * 0.012)); let isRight = index % 2 == 0; let photoX = lineX + (isRight ? xOffset : -xOffset)
        ZStack {
            if index == 0 || !item.date.isSameDay(as: prevItem?.date) {
                Text(item.date.formattedPill()).font(.system(size: 11, weight: .bold)).tracking(1).foregroundColor(.white).padding(.horizontal, 12).padding(.vertical, 6).background(primaryColor.opacity(0.85)).clipShape(Capsule()).position(x: lineX, y: yPos - 90)
            }
            if !isExpanded {
                VineConnector(start: CGPoint(x: lineX, y: yPos), end: CGPoint(x: photoX, y: yPos + 10)).stroke(Color.white.opacity(0.4), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                Circle().fill(Color.white).frame(width: 8, height: 8).overlay(Circle().stroke(primaryColor, lineWidth: 2)).position(x: lineX, y: yPos)
                VStack(spacing: 0) {
                    SmartImageView(item: item, contentMode: .fill).frame(width: cardSize, height: cardSize * 1.1).overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.3), lineWidth: 1)).background(Color.black).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)).overlay(alignment: .bottomTrailing) { ZStack { Circle().fill(Color.white.opacity(0.9)).frame(width: 32, height: 32); Text(item.moodEmoji).font(.system(size: 20)) }.shadow(radius: 4).offset(x: 8, y: 8) }.overlay(alignment: .topLeading) { Text(item.title.uppercased()).font(.system(size: 10, weight: .bold)).tracking(1).foregroundColor(.black).padding(.horizontal, 8).padding(.vertical, 4).background(Color.white.opacity(0.9), in: Capsule()).padding(8) }.shadow(color: .black.opacity(0.4), radius: 10, y: 6).matchedGeometryEffect(id: "img\(item.id)", in: namespace)
                }.rotationEffect(.degrees(item.rotationAngle)).position(x: photoX, y: yPos).onTapGesture(perform: onTap)
            }
        }.frame(width: screenWidth, height: 100)
    }
}

// 5. RESPONSIVE GALLERY VIEW
struct ResponsiveGalleryView: View {
    @ObservedObject var vm: GalleryViewModel;
    @Binding var showGallery: Bool
    @Binding var newCapturedImage: UIImage?
    init(vm: GalleryViewModel, showGallery: Binding<Bool>, newCapturedImage: Binding<UIImage?> = .constant(nil)) {
        self.vm = vm; self._showGallery = showGallery; self._newCapturedImage = newCapturedImage
    }
    @EnvironmentObject var userData: UserData; @Namespace private var namespace
    @State private var selectedItem: GalleryItem? = nil
    @State private var pickerSelection: PhotosPickerItem? = nil
    @State private var showEmojiPicker = false
    @State private var tempImageProcessing: UIImage? = nil
    
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width; let config = (amp: w * 0.12, offset: w * 0.22, size: w * 0.28)
            ZStack {
                LinearGradient(colors: [Color(hex: "0f0c29"), Color(hex: "302b63"), Color(hex: "24243e")], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                VStack(spacing: 0) {
                    if vm.items.isEmpty {
                        // GALLERIA VUOTA: "Libro"
                        VStack(spacing: 20) {
                            Spacer()
                            Image("Libro") // <-- NOME ASSET CORRETTO
                                .resizable().scaledToFit().frame(width: 140, height: 140)
                                .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
                            Text("No memories yet")
                                .font(.title2.bold()).foregroundColor(.white)
                            Spacer()
                            Spacer()
                        }
                    } else {
                        ScrollView(showsIndicators: false) {
                            ZStack(alignment: .top) {
                                WaveBackground(amplitude: config.amp, totalHeight: CGFloat(vm.items.count) * 180 + 400)
                                ForEach(Array(vm.items.enumerated()), id: \.element.id) { index, item in
                                    TimelineRow(item: item, index: index, prevItem: index > 0 ? vm.items[index-1] : nil, screenWidth: w, amplitude: config.amp, xOffset: config.offset, cardSize: config.size, namespace: namespace, isExpanded: selectedItem?.id == item.id, onTap: { withAnimation(.spring()) { selectedItem = item } }, primaryColor: .blue)
                                        .zIndex(selectedItem?.id == item.id ? 999 : Double(vm.items.count - index))
                                        .frame(maxWidth: w).padding(.bottom, 150).padding(.top, 20).opacity(selectedItem == nil || selectedItem?.id == item.id ? 1 : 0)
                                }
                            }.padding(.bottom, 100)
                        }
                    }
                }
                if let item = selectedItem, let index = vm.items.firstIndex(where: { $0.id == item.id }) {
                    DraggableDetailView(item: $vm.items[index], vm: vm, namespace: namespace) { withAnimation { selectedItem = nil }; vm.saveItemsToJSON() }.zIndex(1000)
                }
            }
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Close") { showGallery = false }.foregroundColor(.white) }
                ToolbarItem(placement: .principal) { Text("YOUR ALBUM").font(.headline).bold().foregroundColor(.white) }
                ToolbarItem(placement: .navigationBarTrailing) { PhotosPicker(selection: $pickerSelection, matching: .images) { Image(systemName: "plus").font(.system(size: 18, weight: .bold)).foregroundColor(.white).padding(8).background(Color.blue, in: Circle()) } }
            }
            .onReceive(vm.$justAddedItem) { newItem in if let newItem { selectedItem = newItem; vm.justAddedItem = nil } }
            .onAppear { if let img = newCapturedImage { tempImageProcessing = img; newCapturedImage = nil; showEmojiPicker = true } }
            .onChange(of: newCapturedImage) { img in if let img { tempImageProcessing = img; newCapturedImage = nil; showEmojiPicker = true } }
            .onChange(of: pickerSelection) { newItem in if let newItem { Task { if let data = try? await newItem.loadTransferable(type: Data.self), let uiImage = UIImage(data: data) { tempImageProcessing = uiImage; pickerSelection = nil; showEmojiPicker = true } } } }
            .sheet(isPresented: $showEmojiPicker) { EmojiPickerView { emoji in if let img = tempImageProcessing { vm.addPhotoFromGallery(image: img, emoji: emoji) }; showEmojiPicker = false; tempImageProcessing = nil }.presentationDetents([.height(350)]) }
        }
    }
}

// 6. DETTAGLIO
struct DraggableDetailView: View {
    @Binding var item: GalleryItem; var vm: GalleryViewModel; var namespace: Namespace.ID; var onDismiss: () -> Void
    @State private var dragOffset: CGSize = .zero; @State private var showDeleteAlert = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(dragOffset.height > 0 ? (0.95 - Double(dragOffset.height / 500)) : 0.95).ignoresSafeArea()
            VStack(spacing: 0) {
                // HEADER BUTTONS
                HStack {
                    Button(action: { showDeleteAlert = true }) {
                        Image(systemName: "trash").font(.system(size: 18, weight: .semibold)).foregroundColor(.white)
                            .frame(width: 44, height: 44).background(.ultraThinMaterial).background(Color.white.opacity(0.1)).clipShape(Circle())
                    }
                    Spacer()
                    Button(action: { vm.saveItemsToJSON(); onDismiss() }) {
                        Image(systemName: "checkmark").font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                            .frame(width: 44, height: 44).background(.ultraThinMaterial).background(Color.white.opacity(0.1)).clipShape(Circle())
                    }
                }.padding(.top, 10).padding(.horizontal, 24).padding(.bottom, 10)
                
                ScrollView {
                    VStack(spacing: 24) {
                        ZStack(alignment: .bottomTrailing) {
                            SmartImageView(item: item, contentMode: .fit).clipShape(RoundedRectangle(cornerRadius: 24)).matchedGeometryEffect(id: "img\(item.id)", in: namespace).shadow(radius: 30)
                            ZStack { Circle().fill(Color.white.opacity(0.9)).frame(width: 60, height: 60); Text(item.moodEmoji).font(.system(size: 40)) }.shadow(radius: 5).padding(16).offset(x: 10, y: 10)
                        }.padding(.top, 10)
                        VStack(alignment: .leading, spacing: 16) {
                            TextField("Title", text: $item.title).font(.system(size: 32, weight: .bold)).foregroundColor(.white).matchedGeometryEffect(id: "title\(item.id)", in: namespace)
                            HStack { Label(item.location, systemImage: "mappin.and.ellipse"); Spacer(); Text(item.date.fullDateDisplay()) }.font(.subheadline).foregroundColor(.gray)
                            TextField("Write here...", text: $item.description, axis: .vertical).font(.body).foregroundColor(.white).padding(20).background(Color.white.opacity(0.08)).cornerRadius(20)
                        }.padding(.horizontal, 24)
                    }
                }
            }
            .offset(y: dragOffset.height)
            .gesture(DragGesture().onChanged { v in if v.translation.height > 0 { dragOffset = v.translation } }.onEnded { v in if v.translation.height > 100 { onDismiss() } else { withAnimation { dragOffset = .zero } } })
            .alert("Delete Memory?", isPresented: $showDeleteAlert) { Button("Delete", role: .destructive) { onDismiss(); DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { vm.deleteItem(item) } }; Button("Cancel", role: .cancel) {} }
            .onDisappear { vm.saveItemsToJSON() }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// 7. EXTENSIONS DATE
extension Date {
    func formattedPill() -> String { if Calendar.current.isDateInToday(self) { return "TODAY" } else { let f = DateFormatter(); f.dateFormat = "MMM d, yyyy"; return f.string(from: self).uppercased() } }
    func fullDateDisplay() -> String { let f = DateFormatter(); f.dateStyle = .full; return f.string(from: self) }
    func isSameDay(as other: Date?) -> Bool { guard let other else { return false }; return Calendar.current.isDate(self, inSameDayAs: other) }
}

