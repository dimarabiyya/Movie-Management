import SwiftUI
import AppKit
import AVKit
import UniformTypeIdentifiers

// MARK: - Struktur Data Bantu untuk Jobdesk
struct CrewItem: Identifiable {
    let id = UUID()
    var jobdesk: String
    var name: String
}

struct AdminVideoManagementView: View {
    @State private var videos: [VideoModel] = []
    @State private var kelasList: [String] = []
    
    // Form Tambah/Edit Video
    @State private var newKodeVideo = ""
    @State private var newTitle = ""
    @State private var newDesc = ""
    @State private var newGenre = "Edukasi"
    @State private var newDirector = ""
    @State private var newKelas = ""
    
    // Fitur Baru: List Kru Dinamis
    @State private var crewList: [CrewItem] = []
    @State private var selectedJobdesk = "Asisten Sutradara"
    @State private var newCrewName = ""
    let jobdeskOptions = ["Asisten Sutradara", "Videografer", "Video Editor", "Artistik", "Pemeran", "Penulis Naskah", "Lainnya"]
    
    @State private var newCreators = ""
    @State private var selectedFilePath = ""
    @State private var showUploadSheet = false
    @State private var editingVideo: VideoModel? = nil
    @State private var newThumbnailPath = ""
    
    // Kelola Kelas
    @State private var showKelasManager = false
    @State private var newKelasInput = ""
    
    // Pemutar Video
    @State private var selectedVideo: VideoModel? = nil
    @State private var activePlayer: AVPlayer? = nil
    @State private var showPlayerSheet = false
    
    let genres = ["Edukasi", "Dokumenter", "Fiksi", "Materi Kuliah", "Lainnya"]
    let columns = [GridItem(.adaptive(minimum: 190), spacing: 20)]
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.nfBackground.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Manajemen Konten Video")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        Text("\(videos.count) judul tersedia")
                            .font(.subheadline)
                            .foregroundColor(.nfGray)
                    }
                    Spacer()
                    
                    Button {
                        showKelasManager = true
                    } label: {
                        Label("Kelola Tahun", systemImage: "list.bullet")
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    .background(Color.nfCard)
                    .foregroundColor(.white)
                    .cornerRadius(6)
                    
                    Button {
                        openAddSheet()
                    } label: {
                        Label("Tambah Video", systemImage: "plus")
                            .fontWeight(.semibold)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    .background(Color.nfRed)
                    .foregroundColor(.white)
                    .cornerRadius(6)
                }
                .padding(.horizontal, 30)
                .padding(.top, 30)
                
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 24) {
                        ForEach(videos) { video in
                            VideoPosterCard(
                                video: video,
                                onEdit: { openEditSheet(video) },
                                onPlay: { playVideo(video) },
                                onDelete: {
                                    if DatabaseManager.shared.deleteVideo(idValue: video.id) {
                                        loadVideos()
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 30)
                }
            }
        }
        .sheet(isPresented: $showUploadSheet) { uploadSheet }
        .sheet(isPresented: $showKelasManager, onDismiss: { loadKelas() }) { kelasManagerSheet }
        .sheet(isPresented: $showPlayerSheet, onDismiss: {
            activePlayer?.pause()
            activePlayer = nil
            selectedVideo = nil
        }) {
            playerSheet
        }
        .onAppear {
            loadVideos()
            loadKelas()
        }
    }
    
    // MARK: - Sheet Tambah / Edit Video
    private var uploadSheet: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(editingVideo == nil ? "Tambah Video Baru" : "Edit Video")
                .font(.title2.bold())
                .foregroundColor(.white)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    VStack(spacing: 12) {
                        TextField("Kode Video (Misal: A320)", text: $newKodeVideo).textFieldStyle(.roundedBorder)
                        TextField("Judul Film", text: $newTitle).textFieldStyle(.roundedBorder)
                        TextField("Sutradara Utama", text: $newDirector).textFieldStyle(.roundedBorder)
                        
                        HStack {
                            Picker("Genre", selection: $newGenre) {
                                ForEach(genres, id: \.self) { Text($0) }
                            }
                            .pickerStyle(.menu)
                            
                            if kelasList.isEmpty {
                                Text("Belum ada Tahun.").font(.caption).foregroundColor(.nfRed)
                            } else {
                                Picker("Tahun", selection: $newKelas) {
                                    Text("Pilih Tahun").tag("")
                                    ForEach(kelasList, id: \.self) { Text($0).tag($0) }
                                }
                                .pickerStyle(.menu)
                            }
                        }
                        TextField("Deskripsi Singkat", text: $newDesc).textFieldStyle(.roundedBorder)
                    }
                    
                    Divider().background(Color.white.opacity(0.2))
                    
                    // --- SEKSI MANAJEMEN KRU ---
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Manajemen Tim (Kru & Pemeran)")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        HStack {
                            Picker("", selection: $selectedJobdesk) {
                                ForEach(jobdeskOptions, id: \.self) { Text($0) }
                            }
                            .pickerStyle(.menu)
                            .frame(width: 150)
                            
                            TextField("Nama Anggota", text: $newCrewName)
                                .textFieldStyle(.roundedBorder)
                            
                            Button(action: {
                                guard !newCrewName.isEmpty else { return }
                                crewList.append(CrewItem(jobdesk: selectedJobdesk, name: newCrewName))
                                newCrewName = ""
                            }) {
                                Image(systemName: "plus.app.fill")
                                    .font(.title2)
                                    .foregroundColor(.nfRed)
                            }
                            .buttonStyle(.plain)
                        }
                        
                        if !crewList.isEmpty {
                            VStack(spacing: 8) {
                                ForEach(crewList) { crew in
                                    HStack {
                                        Text(crew.jobdesk)
                                            .font(.caption).bold()
                                            .foregroundColor(.nfGray)
                                            .frame(width: 120, alignment: .leading)
                                        Text(crew.name)
                                            .font(.subheadline)
                                            .foregroundColor(.white)
                                        Spacer()
                                        Button(action: {
                                            crewList.removeAll { $0.id == crew.id }
                                        }) {
                                            Image(systemName: "trash.fill")
                                                .foregroundColor(.nfRed)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    .padding(8)
                                    .background(Color.black.opacity(0.3))
                                    .cornerRadius(6)
                                }
                            }
                        }
                    }
                    
                    Divider().background(Color.white.opacity(0.2))
                    
                    // 1. INPUT VIDEO
                    HStack {
                        Text(selectedFilePath.isEmpty
                             ? (editingVideo == nil ? "Belum ada video yang dipilih" : "Video lama tetap dipakai (opsional ganti)")
                             : selectedFilePath)
                            .foregroundColor(selectedFilePath.isEmpty ? (editingVideo == nil ? .nfRed : .nfGray) : .nfLightGray)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Spacer()
                        Button("Pilih File .mp4") { selectVideoFile() }
                            .buttonStyle(.bordered)
                    }
                    
                    // 2. INPUT POSTER (GAMBAR)
                    HStack {
                        Text(newThumbnailPath.isEmpty
                             ? (editingVideo == nil ? "Belum ada gambar poster (opsional)" : "Poster lama tetap dipakai")
                             : newThumbnailPath)
                            .foregroundColor(newThumbnailPath.isEmpty ? .nfGray : .nfLightGray)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Spacer()
                        Button("Pilih Gambar Poster") { selectImageFile() }
                            .buttonStyle(.bordered)
                    }
                }
                .padding(.trailing, 4)
            }
            .frame(maxHeight: 450)
            
            HStack {
                Spacer()
                Button("Batal") { showUploadSheet = false }.buttonStyle(.bordered)
                Button(editingVideo == nil ? "Upload & Simpan" : "Simpan Perubahan") {
                    saveVideo()
                }
                .buttonStyle(.borderedProminent)
                .tint(.nfRed)
                .disabled(newTitle.isEmpty || (editingVideo == nil && selectedFilePath.isEmpty))
            }
        }
        .padding(24)
        .frame(width: 480)
        .background(Color.nfCard)
    }
    
    // MARK: - Sheet Kelola Kelas
    private var kelasManagerSheet: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Kelola Daftar Kelas/Tahun")
                .font(.title2.bold())
                .foregroundColor(.white)
            HStack {
                TextField("Nama (misal: 2024)", text: $newKelasInput)
                    .textFieldStyle(.roundedBorder)
                Button("Tambah") {
                    guard !newKelasInput.isEmpty else { return }
                    if DatabaseManager.shared.addKelas(nameValue: newKelasInput) {
                        newKelasInput = ""
                        loadKelas()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.nfRed)
            }
            List {
                ForEach(kelasList, id: \.self) { k in
                    HStack {
                        Text(k).foregroundColor(.white)
                        Spacer()
                        Button(role: .destructive) {
                            if DatabaseManager.shared.deleteKelas(nameValue: k) {
                                loadKelas()
                            }
                        } label: {
                            Image(systemName: "trash").foregroundColor(.nfRed)
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowBackground(Color.nfCard)
                }
            }
            .scrollContentBackground(.hidden)
            .frame(height: 220)
            HStack {
                Spacer()
                Button("Tutup") { showKelasManager = false }.buttonStyle(.bordered)
            }
        }
        .padding(24)
        .frame(width: 380)
        .background(Color.nfBackground)
    }
    
    private var playerSheet: some View {
        VStack(spacing: 0) {
            HStack {
                Text(selectedVideo?.title ?? "")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                Button("Tutup") { showPlayerSheet = false }
                    .buttonStyle(.bordered)
                    .tint(.nfRed)
            }
            .padding()
            .background(Color.nfCard)
            if let activePlayer {
                FullscreenVideoPlayer(player: activePlayer)
                    .background(Color.black)
            } else {
                Color.black
            }
        }
        .frame(width: 900, height: 560)
        .background(Color.nfBackground)
    }
    
    private func saveVideo() {
        newCreators = crewList.map { "\($0.jobdesk): \($0.name)" }.joined(separator: " • ")
        if let editing = editingVideo {
            let success = DatabaseManager.shared.updateVideo(
                idValue: editing.id, titleVal: newTitle, descVal: newDesc,
                genreVal: newGenre, directorVal: newDirector, kelasVal: newKelas,
                creatorsVal: newCreators, kodeVal: newKodeVideo
            )
            if success { loadVideos(); resetForm(); showUploadSheet = false }
        } else {
            let success = DatabaseManager.shared.addVideo(
                titleVal: newTitle, descVal: newDesc, genreVal: newGenre, directorVal: newDirector,
                pathVal: selectedFilePath, kelasVal: newKelas, creatorsVal: newCreators,
                thumbnailVal: newThumbnailPath, kodeVal: newKodeVideo
            )
            if success { loadVideos(); resetForm(); showUploadSheet = false }
        }
    }
    
    private func openAddSheet() { editingVideo = nil; resetForm(); showUploadSheet = true }
    
    private func openEditSheet(_ video: VideoModel) {
        editingVideo = video
        newKodeVideo = video.kodeVideo
        newTitle = video.title
        newDesc = video.description
        newGenre = video.genre
        newDirector = video.director
        newKelas = video.kelas
        selectedFilePath = ""
        newThumbnailPath = ""
        
        crewList = []
        let components = video.creators.components(separatedBy: " • ")
        for comp in components {
            let parts = comp.components(separatedBy: ": ")
            if parts.count == 2 {
                crewList.append(CrewItem(jobdesk: parts[0], name: parts[1]))
            } else if !comp.isEmpty {
                crewList.append(CrewItem(jobdesk: "Lainnya", name: comp))
            }
        }
        showUploadSheet = true
    }
    
    private func playVideo(_ video: VideoModel) {
        let documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURL = documentDirectory.appendingPathComponent(video.videoPath)
        selectedVideo = video
        activePlayer = AVPlayer(url: fileURL)
        showPlayerSheet = true
    }
    
    private func selectVideoFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.mpeg4Movie, .movie, .quickTimeMovie]
        if panel.runModal() == .OK, let url = panel.url {
            let documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let destinationURL = documentDirectory.appendingPathComponent(url.lastPathComponent)
            do {
                if FileManager.default.fileExists(atPath: destinationURL.path) {
                    try FileManager.default.removeItem(at: destinationURL)
                }
                try FileManager.default.copyItem(at: url, to: destinationURL)
                selectedFilePath = url.lastPathComponent
            } catch { print("Gagal mengkopi file video: \(error)") }
        }
    }
    
    private func selectImageFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.image, .png, .jpeg]
        if panel.runModal() == .OK, let url = panel.url {
            let documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let destinationURL = documentDirectory.appendingPathComponent(url.lastPathComponent)
            do {
                if FileManager.default.fileExists(atPath: destinationURL.path) {
                    try FileManager.default.removeItem(at: destinationURL)
                }
                try FileManager.default.copyItem(at: url, to: destinationURL)
                newThumbnailPath = url.lastPathComponent
            } catch { print("Gagal mengkopi file gambar poster: \(error)") }
        }
    }
    
    private func loadVideos() { videos = DatabaseManager.shared.getAllVideos() }
    private func loadKelas() { kelasList = DatabaseManager.shared.getAllKelas() }
    
    private func resetForm() {
        newKodeVideo = ""; newTitle = ""; newDesc = ""; newDirector = ""
        newKelas = ""; newCreators = ""; selectedFilePath = ""
        newThumbnailPath = ""; crewList = []; newCrewName = ""
    }
}

// MARK: - Komponen Kartu Poster (Milik Admin)
struct VideoPosterCard: View {
    let video: VideoModel
    let onEdit: () -> Void
    let onPlay: () -> Void
    let onDelete: () -> Void
    @State private var isHovering = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .top) {
                VideoThumbnailImage(thumbnailPath: video.thumbnailPath, fallbackColors: genreColors(video.genre), height: 285)
                    .overlay(
                        isHovering ?
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.white)
                            .shadow(radius: 4)
                        : nil
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { onPlay() }
                
                if isHovering {
                    HStack {
                        Spacer()
                        Button(action: onEdit) {
                            Image(systemName: "pencil")
                                .font(.caption)
                                .padding(8)
                                .background(Color.black.opacity(0.6))
                                .foregroundColor(.white)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        
                        Button(action: onDelete) {
                            Image(systemName: "trash.fill")
                                .font(.caption)
                                .padding(8)
                                .background(Color.black.opacity(0.6))
                                .foregroundColor(.nfRed)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(8)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(video.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .padding(.top, 4)
                
                Text("Sutradara: \(video.director)")
                    .font(.caption)
                    .foregroundColor(.nfGray)
                    .lineLimit(1)
                
                HStack(spacing: 6) {
                    if !video.kodeVideo.isEmpty {
                        Text(video.kodeVideo)
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.nfRed.opacity(0.8))
                            .foregroundColor(.white)
                            .cornerRadius(4)
                    }
                    
                    Text(video.genre.uppercased())
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.nfRed)
                    
                    if !video.kelas.isEmpty {
                        Text(video.kelas)
                            .font(.system(size: 10, weight: .semibold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.nfGray.opacity(0.2))
                            .foregroundColor(.nfLightGray)
                            .cornerRadius(4)
                    }
                }
            }
            .padding(10)
        }
        .background(Color.nfCard)
        .cornerRadius(8)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(isHovering ? Color.nfRed : Color.clear, lineWidth: 2))
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) { isHovering = hovering }
        }
    }
    
    private func genreColors(_ genre: String) -> [Color] {
        switch genre {
        case "Edukasi": return [.blue, .purple]
        case "Dokumenter": return [.green, .teal]
        case "Fiksi": return [.orange, .red]
        case "Materi Kuliah": return [.indigo, .blue]
        default: return [.gray, .black]
        }
    }
}
