import SwiftUI
import AVKit

struct VideoDetailView: View {
    var video: VideoModel
    var role: String

    @Environment(\.dismiss) var dismiss
    @State private var showRatingSheet = false
    @State private var player: AVPlayer?
    
    // STATE UNTUK KOMENTAR & FAVORIT
    @State private var commentsList: [CommentModel] = []
    @State private var newCommentInput = ""
    @State private var isFavorite = false

    var body: some View {
        ZStack {
            Color.nfBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // TOMBOL KEMBALI
                HStack {
                    Button(action: { dismiss() }) {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("Kembali").font(.headline)
                        }
                        .foregroundColor(.white)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(Color.nfCard)
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
                .padding()

                // PEMUTAR VIDEO (NATIVE VIDEOPLAYER UNTUK MENGAKTIFKAN KONTROL FULLSCREEN)
                VideoPlayer(player: player ?? AVPlayer())
                    .frame(height: 450)
                    .background(Color.black)
                    .onAppear {
                        if player == nil {
                            let documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                            let fileURL = documentDirectory.appendingPathComponent(video.videoPath)
                            player = AVPlayer(url: fileURL)
                        }
                    }
                    .onDisappear {
                        player?.pause()
                    }

                // INFORMASI & SEKSI KOMENTAR
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        
                        // 1. DETAIL DESKRIPSI FILM
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(video.title)
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)

                                HStack(spacing: 15) {
                                    Text("98% Match")
                                        .foregroundColor(.green).bold()
                                    
                                    Text(video.genre)
                                        .foregroundColor(.nfLightGray)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 2)
                                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.nfGray, lineWidth: 1))

                                    HStack(spacing: 2) {
                                        Image(systemName: "star.fill")
                                        Text("\(String(format: "%.1f", video.averageRating))")
                                    }
                                    .foregroundColor(.yellow)
                                }
                                .font(.headline)

                                Text("Sinopsis")
                                    .font(.title2.bold())
                                    .foregroundColor(.white)
                                    .padding(.top, 15)

                                Text(video.description)
                                    .font(.title3)
                                    .foregroundColor(.nfLightGray)
                                    .padding(.bottom, 10)

                                Text("Sutradara: \(video.director)")
                                    .font(.subheadline)
                                    .foregroundColor(.nfGray)

                                if !video.creators.isEmpty {
                                    Text("Kru & Pemeran: \(video.creators)")
                                        .font(.subheadline)
                                        .foregroundColor(.nfGray)
                                }

                                if !video.kelas.isEmpty {
                                    Text("Tahun/Kelas: \(video.kelas)")
                                        .font(.subheadline)
                                        .foregroundColor(.nfGray)
                                }
                            }

                            Spacer()

                            // KUMPULAN TOMBOL (FAVORIT & RATING)
                            VStack(spacing: 12) {
                                // TOMBOL FAVORIT DINAMIS BERDASARKAN AKUN AKTIF
                                Button(action: {
                                    let activeUser = UserDefaults.standard.string(forKey: "loggedInUsername") ?? ""
                                    isFavorite = DatabaseManager.shared.toggleFavorite(videoId: video.id, username: activeUser)
                                }) {
                                    Label("My List", systemImage: isFavorite ? "checkmark" : "plus")
                                        .frame(width: 120)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(isFavorite ? .nfGray : .white)
                                .foregroundColor(isFavorite ? .white : .black)
                                .controlSize(.large)

                                // TOMBOL RATING (Khusus Dosen)
                                if role == "dosen" {
                                    Button(action: { showRatingSheet = true }) {
                                        Label("Beri Rating", systemImage: "star")
                                            .frame(width: 120)
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .tint(.yellow)
                                    .controlSize(.large)
                                }
                            }
                        }

                        Divider().background(Color.white.opacity(0.15))

                        // 2. SEKSI DISKUSI & KOMENTAR
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Diskusi & Catatan (\(commentsList.count))")
                                .font(.title2.bold())
                                .foregroundColor(.white)

                            if role == "dosen" {
                                VStack(alignment: .trailing, spacing: 10) {
                                    TextEditor(text: $newCommentInput)
                                        .frame(height: 80)
                                        .padding(8)
                                        .background(Color.nfCard)
                                        .cornerRadius(8)
                                        .foregroundColor(.white)

                                    Button("Kirim Komentar") {
                                        guard !newCommentInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                                        let success = DatabaseManager.shared.addComment(
                                            videoId: video.id,
                                            userName: "Dosen",
                                            text: newCommentInput
                                        )
                                        if success {
                                            newCommentInput = ""
                                            loadComments()
                                        }
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .tint(.nfPurple)
                                    .disabled(newCommentInput.isEmpty)
                                }
                                .padding()
                                .background(Color.nfCard.opacity(0.5))
                                .cornerRadius(10)
                            } else {
                                Text("💡 Hanya Dosen yang dapat menambahkan komentar/catatan evaluasi.")
                                    .font(.caption)
                                    .foregroundColor(.nfGray)
                            }

                            if commentsList.isEmpty {
                                Text("Belum ada komentar pada video ini.")
                                    .foregroundColor(.nfGray)
                                    .italic()
                                    .padding(.vertical, 10)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(commentsList) { item in
                                        VStack(alignment: .leading, spacing: 6) {
                                            HStack {
                                                Text(item.userName)
                                                    .font(.headline)
                                                    .foregroundColor(.nfPurple)
                                                Spacer()
                                                Text(item.formattedDate)
                                                    .font(.caption)
                                                    .foregroundColor(.nfGray)
                                            }
                                            Text(item.commentText)
                                                .font(.body)
                                                .foregroundColor(.white)
                                        }
                                        .padding()
                                        .background(Color.nfCard)
                                        .cornerRadius(8)
                                    }
                                }
                            }
                        }
                    }
                    .padding(24)
                }
            }
        }
        .onAppear {
            loadComments()
            DatabaseManager.shared.recordVideoView(videoId: video.id, username: role)
            
            let activeUser = UserDefaults.standard.string(forKey: "loggedInUsername") ?? ""
            isFavorite = DatabaseManager.shared.checkIsFavorite(videoId: video.id, username: activeUser)
        }
        .sheet(isPresented: $showRatingSheet) {
            RatingModalView(video: video, isPresented: $showRatingSheet)
        }
    }

    private func loadComments() {
        commentsList = DatabaseManager.shared.getComments(for: video.id)
    }
}
