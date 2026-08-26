import SwiftUI
import AVKit

struct MahasiswaDashboard: View {
    @Binding var role: String
    @State private var videos: [VideoModel] = []
    
    let columns = [GridItem(.adaptive(minimum: 190), spacing: 20)]

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color.nfBackground.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 0) {
                    // HEADER
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("SEMAR PUSTAKA")
                                .font(.system(size: 28, weight: .heavy))
                                .foregroundColor(.nfPurple)
                                .tracking(1)
                            Text("Selamat Menonton!")
                                .foregroundColor(.nfGray)
                        }
                        Spacer()

                        NavigationLink(destination: FavoriteListView(role: role)) {
                            Text("Favorit")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Color.nfCard)
                                .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                        .padding(.trailing, 15)

                        ProfileMenu(
                            initial: String(role.prefix(1)).uppercased(),
                            displayName: role.capitalized,
                            onLogout: { role = "" }
                        )
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 30)
                    .padding(.bottom, 20)

                    Divider().background(Color.white.opacity(0.1))

                    // DAFTAR FILM
                    ScrollView {
                        if videos.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "film")
                                    .font(.system(size: 40))
                                    .foregroundColor(.nfGray)
                                Text("Belum ada video yang diupload oleh Admin.")
                                    .foregroundColor(.nfGray)
                            }
                            .padding(.top, 80)
                            .frame(maxWidth: .infinity)
                        } else {
                            LazyVGrid(columns: columns, spacing: 24) {
                                ForEach(videos) { video in
                                    NavigationLink(value: video.id) {
                                        VideoCardView(video: video)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(30)
                        }
                    }
                }
            }
            .navigationDestination(for: Int.self) { vidId in
                if let selectedVid = videos.first(where: { $0.id == vidId }) {
                    VideoDetailView(video: selectedVid, role: role)
                }
            }
        }
        .onAppear { loadVideos() }
    }
    
    private func loadVideos() {
        videos = DatabaseManager.shared.getAllVideos()
    }
}
