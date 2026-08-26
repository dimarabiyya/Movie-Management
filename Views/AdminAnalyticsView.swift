import SwiftUI
import Charts

struct AdminAnalyticsView: View {
    @State private var loginStats: [LoginStat] = []
    @State private var topViewedVideos: [(title: String, views: Int)] = []
    @State private var topRatedVideos: [VideoModel] = []
    @State private var mostActiveUsers: [(username: String, role: String, logins: Int)] = []

    var body: some View {
        ZStack {
            Color.nfBackground.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    
                    // HEADER
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Dashboard Analitik & Performa")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        Text("Ringkasan aktivitas pengguna, statistik film, dan keterlibatan sistem.")
                            .font(.subheadline)
                            .foregroundColor(.nfGray)
                    }

                    // --- RINGKASAN CARDS ---
                    HStack(spacing: 16) {
                        StatCard(title: "Total Pengunjung", value: "\(loginStats.reduce(0) { $0 + $1.count })", icon: "person.3.fill", color: .blue)
                        StatCard(title: "Total Tontonan", value: "\(topViewedVideos.reduce(0) { $0 + $1.views })", icon: "play.tv.fill", color: .red)
                        StatCard(title: "Film Rating Tertinggi", value: topRatedVideos.first?.title ?? "-", icon: "star.fill", color: .yellow)
                        StatCard(title: "User Teraktif", value: mostActiveUsers.first?.username ?? "-", icon: "crown.fill", color: .purple)
                    }

                    // --- GRAFIK PENGUNJUNG HARIAN ---
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Grafik Aktivitas Login Pengunjung (7 Hari Terakhir)")
                            .font(.title3.bold())
                            .foregroundColor(.white)

                        Chart(loginStats) { stat in
                            BarMark(
                                x: .value("Hari", stat.label),
                                y: .value("Jumlah", stat.count)
                            )
                            .foregroundStyle(by: .value("Role", stat.role))
                        }
                        .chartForegroundStyleScale([
                            "Dosen": Color.blue,
                            "Mahasiswa": Color.green
                        ])
                        .frame(height: 240)
                        .padding()
                        .background(Color.nfCard)
                        .cornerRadius(12)
                    }

                    // --- GRID DUA KOLOM METRIK FILM & USER ---
                    HStack(alignment: .top, spacing: 20) {
                        
                        // KOLOM KIRI: FILM TERPOPULER & RATING TINGGI
                        VStack(alignment: .leading, spacing: 20) {
                            
                            // Film Paling Banyak Ditonton
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Film Paling Banyak Ditonton", systemImage: "flame.fill")
                                    .font(.headline)
                                    .foregroundColor(.orange)

                                if topViewedVideos.isEmpty {
                                    Text("Belum ada data tontonan.").font(.caption).foregroundColor(.nfGray)
                                } else {
                                    ForEach(topViewedVideos.prefix(5), id: \.title) { item in
                                        HStack {
                                            Text(item.title)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundColor(.white)
                                            Spacer()
                                            Text("\(item.views)x ditonton")
                                                .font(.caption)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Color.nfRed.opacity(0.3))
                                                .foregroundColor(.nfRed)
                                                .cornerRadius(6)
                                        }
                                        Divider().background(Color.white.opacity(0.1))
                                    }
                                }
                            }
                            .padding()
                            .background(Color.nfCard)
                            .cornerRadius(12)

                            // Film Rating Tertinggi
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Film Rating Tertinggi", systemImage: "star.leadinghalf.filled")
                                    .font(.headline)
                                    .foregroundColor(.yellow)

                                if topRatedVideos.isEmpty {
                                    Text("Belum ada data rating.").font(.caption).foregroundColor(.nfGray)
                                } else {
                                    ForEach(topRatedVideos.prefix(5)) { video in
                                        HStack {
                                            Text(video.title)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundColor(.white)
                                            Spacer()
                                            HStack(spacing: 2) {
                                                Image(systemName: "star.fill").font(.caption)
                                                Text(String(format: "%.1f", video.averageRating)).bold()
                                            }
                                            .foregroundColor(.yellow)
                                        }
                                        Divider().background(Color.white.opacity(0.1))
                                    }
                                }
                            }
                            .padding()
                            .background(Color.nfCard)
                            .cornerRadius(12)
                        }

                        // KOLOM KANAN: USER PALING AKTIF
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Pengguna Paling Aktif (Login)", systemImage: "person.line.dotted.person.fill")
                                .font(.headline)
                                .foregroundColor(.green)

                            if mostActiveUsers.isEmpty {
                                Text("Belum ada aktivitas login.").font(.caption).foregroundColor(.nfGray)
                            } else {
                                ForEach(mostActiveUsers, id: \.username) { user in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(user.username)
                                                .font(.subheadline.weight(.bold))
                                                .foregroundColor(.white)
                                            Text(user.role.capitalized)
                                                .font(.caption2)
                                                .foregroundColor(.nfGray)
                                        }
                                        Spacer()
                                        Text("\(user.logins) kali login")
                                            .font(.caption.bold())
                                            .foregroundColor(.green)
                                    }
                                    Divider().background(Color.white.opacity(0.1))
                                }
                            }
                        }
                        .padding()
                        .background(Color.nfCard)
                        .cornerRadius(12)
                    }
                }
                .padding(30)
            }
        }
        .onAppear { loadAnalytics() }
    }

    private func loadAnalytics() {
        loginStats = DatabaseManager.shared.GetDailyLogins()
        topViewedVideos = DatabaseManager.shared.getMostViewedVideos()
        topRatedVideos = DatabaseManager.shared.getAllVideos().sorted { $0.averageRating > $1.averageRating }
        mostActiveUsers = DatabaseManager.shared.getMostActiveUsers()
    }
}

// MARK: - Komponen Kartu Ringkasan Statistik
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(color)
                .frame(width: 50, height: 50)
                .background(color.opacity(0.15))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.nfGray)
                Text(value)
                    .font(.title3.bold())
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding()
        .background(Color.nfCard)
        .cornerRadius(12)
    }
}
