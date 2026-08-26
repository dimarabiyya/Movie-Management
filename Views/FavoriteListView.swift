import SwiftUI

struct FavoriteListView: View {
    var role: String
    @Environment(\.dismiss) var dismiss
    @State private var favoriteVideos: [VideoModel] = []
    
    let columns = [GridItem(.adaptive(minimum: 190), spacing: 20)]

    var body: some View {
        ZStack {
            Color.nfBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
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

                    Text("Daftar Favorit Saya")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                        .padding(.leading, 20)
                    
                    Spacer()
                }
                .padding()

                Divider().background(Color.white.opacity(0.1))

                ScrollView {
                    if favoriteVideos.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "heart.slash")
                                .font(.system(size: 40))
                                .foregroundColor(.nfGray)
                            Text("Anda belum memiliki film favorit.")
                                .foregroundColor(.nfGray)
                        }
                        .padding(.top, 100)
                        .frame(maxWidth: .infinity)
                    } else {
                        LazyVGrid(columns: columns, spacing: 24) {
                            ForEach(favoriteVideos) { video in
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
        .onAppear {
            let activeUser = UserDefaults.standard.string(forKey: "loggedInUsername") ?? ""
            favoriteVideos = DatabaseManager.shared.getFavoriteVideos(for: activeUser)
        }
    }
}
