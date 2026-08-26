import Foundation
import SQLite

// Struct Pembantu untuk Statistik Grafik
struct LoginStat: Identifiable {
    let id = UUID()
    let label: String
    let count: Int
    let role: String
}

class DatabaseManager {
    static let shared = DatabaseManager()
    var db: Connection?

    // 1. Tabel Users
    let users = Table("users")
    let userId = Expression<Int>("id")
    let username = Expression<String>("username")
    let email = Expression<String>("email")
    let phone = Expression<String>("phone")
    let password = Expression<String>("password")
    let role = Expression<String>("role")

    // 2. Tabel Videos
    let videos = Table("videos")
    let videoId = Expression<Int>("id")
    let title = Expression<String>("title")
    let description = Expression<String>("description")
    let genre = Expression<String>("genre")
    let director = Expression<String>("director")
    let videoPath = Expression<String>("video_path")
    let kelas = Expression<String>("kelas")
    let creators = Expression<String>("creators")
    let thumbnailPath = Expression<String>("thumbnail_path")
    let kodeVideo = Expression<String>("kode_video")

    // 3. Tabel Messages
    let messages = Table("messages")
    let messageId = Expression<Int>("id")
    let dosenId = Expression<Int>("dosen_id")
    let messageText = Expression<String>("message_text")
    let date = Expression<Date>("date")

    // 4. Tabel Ratings
    let ratings = Table("ratings")
    let ratingId = Expression<Int>("id")
    let ratedVideoId = Expression<Int>("video_id")
    let ratingDosenId = Expression<Int>("dosen_id")
    let score = Expression<Int>("score")

    // 5. Tabel Kelas
    let kelasTable = Table("kelas")
    let kelasId = Expression<Int>("id")
    let kelasName = Expression<String>("name")
    
    // 6. Tabel Comments
    let comments = Table("comments")
    let commentId = Expression<Int>("id")
    let commentVideoId = Expression<Int>("video_id")
    let commentUserName = Expression<String>("user_name")
    let commentText = Expression<String>("comment_text")
    let commentDate = Expression<Date>("created_at")

    // 7. Tabel Login Logs (ANALITIK)
    let loginLogs = Table("login_logs")
    let logId = Expression<Int>("id")
    let logUsername = Expression<String>("username")
    let logRole = Expression<String>("role")
    let logDate = Expression<Date>("date")

    // 8. Tabel Video Views (ANALITIK)
    let videoViews = Table("video_views")
    let viewId = Expression<Int>("id")
    let viewVideoId = Expression<Int>("video_id")
    let viewUsername = Expression<String>("username")
    let viewDate = Expression<Date>("date")

    // 9. Tabel Favorites (BARU - FITUR NETFLIX)
    let favorites = Table("favorites")
    let favId = Expression<Int>("id")
    let favVideoId = Expression<Int>("video_id")
    let favUsername = Expression<String>("username")

    private init() {
        do {
            let documentDirectory = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            let fileUrl = documentDirectory.appendingPathComponent("MovieManagement.sqlite3")

            db = try Connection(fileUrl.path)
            createTables()
            print("Sukses! Database siap di: \(fileUrl.path)")
        } catch {
            print("Gagal membuat koneksi database: \(error)")
        }
    }

    private func createTables() {
        do {
            try db?.run(users.create(ifNotExists: true) { t in
                t.column(userId, primaryKey: .autoincrement)
                t.column(username, unique: true)
                t.column(email, defaultValue: "")
                t.column(phone, defaultValue: "")
                t.column(password)
                t.column(role)
            })

            try db?.run(videos.create(ifNotExists: true) { t in
                t.column(videoId, primaryKey: .autoincrement)
                t.column(title)
                t.column(description)
                t.column(genre)
                t.column(director, defaultValue: "Tidak Diketahui")
                t.column(videoPath)
                t.column(kelas, defaultValue: "")
                t.column(creators, defaultValue: "")
                t.column(thumbnailPath, defaultValue: "")
                t.column(kodeVideo, defaultValue: "")
            })

            try db?.run(messages.create(ifNotExists: true) { t in
                t.column(messageId, primaryKey: .autoincrement)
                t.column(dosenId)
                t.column(messageText)
                t.column(date)
            })

            try db?.run(ratings.create(ifNotExists: true) { t in
                t.column(ratingId, primaryKey: .autoincrement)
                t.column(ratedVideoId)
                t.column(ratingDosenId)
                t.column(score)
            })

            try db?.run(kelasTable.create(ifNotExists: true) { t in
                t.column(kelasId, primaryKey: .autoincrement)
                t.column(kelasName, unique: true)
            })
            
            try db?.run(comments.create(ifNotExists: true) { t in
                t.column(commentId, primaryKey: .autoincrement)
                t.column(commentVideoId)
                t.column(commentUserName)
                t.column(commentText)
                t.column(commentDate)
            })

            try db?.run(loginLogs.create(ifNotExists: true) { t in
                t.column(logId, primaryKey: .autoincrement)
                t.column(logUsername)
                t.column(logRole)
                t.column(logDate)
            })

            try db?.run(videoViews.create(ifNotExists: true) { t in
                t.column(viewId, primaryKey: .autoincrement)
                t.column(viewVideoId)
                t.column(viewUsername)
                t.column(viewDate)
            })

            // TABEL FAVORIT BARU
            try db?.run(favorites.create(ifNotExists: true) { t in
                t.column(favId, primaryKey: .autoincrement)
                t.column(favVideoId)
                t.column(favUsername)
            })

            // MIGRASI KOLOM BARU
            try? db?.run(videos.addColumn(kelas, defaultValue: ""))
            try? db?.run(videos.addColumn(creators, defaultValue: ""))
            try? db?.run(videos.addColumn(thumbnailPath, defaultValue: ""))
            try? db?.run(videos.addColumn(kodeVideo, defaultValue: ""))
            try? db?.run(users.addColumn(email, defaultValue: ""))
            try? db?.run(users.addColumn(phone, defaultValue: ""))

        } catch {
            print("Gagal membuat tabel: \(error)")
        }
    }

    // MARK: - FUNGSI CRUD USER
    func addUser(usernameValue: String, emailValue: String, phoneValue: String, passwordValue: String, roleValue: String) -> Bool {
        do {
            let insert = users.insert(
                username <- usernameValue, email <- emailValue, phone <- phoneValue,
                password <- passwordValue, role <- roleValue
            )
            try db?.run(insert)
            return true
        } catch { return false }
    }

    func getAllUsers() -> [UserModel] {
        var userList = [UserModel]()
        do {
            for user in try db!.prepare(users) {
                userList.append(UserModel(
                    id: user[userId], username: user[username], email: user[email],
                    phone: user[phone], role: user[role]
                ))
            }
        } catch {}
        return userList
    }

    func deleteUser(idValue: Int) -> Bool {
        do {
            let userToDelete = users.filter(userId == idValue)
            try db?.run(userToDelete.delete())
            return true
        } catch { return false }
    }
    
    func deleteVideo(idValue: Int) -> Bool {
    do {
    let videoToDelete = videos.filter(videoId == idValue)
    try db?.run(videoToDelete.delete())
    return true
    } catch {
    print("Gagal menghapus video: \(error)")
    return false
    }
    }
    
    func authenticateUser(loginID: String, passwordValue: String) -> UserModel? {
        do {
            let query = users.filter((username == loginID || email == loginID) && password == passwordValue)
            if let user = try db?.pluck(query) {
                return UserModel(
                    id: user[userId], username: user[username], email: user[email],
                    phone: user[phone], role: user[role]
                )
            }
        } catch {}
        return nil
    }

    // MARK: - FUNGSI CRUD VIDEO
    func addVideo(titleVal: String, descVal: String, genreVal: String, directorVal: String, pathVal: String, kelasVal: String, creatorsVal: String, thumbnailVal: String, kodeVal: String) -> Bool {
        do {
            let insert = videos.insert(
                title <- titleVal, description <- descVal, genre <- genreVal, director <- directorVal,
                videoPath <- pathVal, kelas <- kelasVal, creators <- creatorsVal, thumbnailPath <- thumbnailVal, kodeVideo <- kodeVal
            )
            try db?.run(insert)
            return true
        } catch { return false }
    }

    func updateVideo(idValue: Int, titleVal: String, descVal: String, genreVal: String, directorVal: String, kelasVal: String, creatorsVal: String, kodeVal: String) -> Bool {
        do {
            let videoToUpdate = videos.filter(videoId == idValue)
            let updateQuery = videoToUpdate.update(
                title <- titleVal, description <- descVal, genre <- genreVal, director <- directorVal,
                kelas <- kelasVal, creators <- creatorsVal, kodeVideo <- kodeVal
            )
            try db?.run(updateQuery)
            return true
        } catch { return false }
    }

    func getAllVideos() -> [VideoModel] {
        var videoList = [VideoModel]()
        do {
            for video in try db!.prepare(videos) {
                let currentId = video[videoId]
                let avg = getAverageRating(for: currentId)
                videoList.append(VideoModel(
                    id: currentId, title: video[title], description: video[description],
                    genre: video[genre], director: video[director], videoPath: video[videoPath],
                    averageRating: avg, kelas: video[kelas], creators: video[creators],
                    kodeVideo: video[kodeVideo], thumbnailPath: video[thumbnailPath]
                ))
            }
        } catch {}
        return videoList
    }
    
    // MARK: - FUNGSI MASTER DATA KELAS
    func addKelas(nameValue: String) -> Bool {
        do {
            let insert = kelasTable.insert(kelasName <- nameValue)
            try db?.run(insert)
            return true
        } catch { return false }
    }

    func getAllKelas() -> [String] {
        var list = [String]()
        do { for row in try db!.prepare(kelasTable.order(kelasName.asc)) { list.append(row[kelasName]) } } catch {}
        return list
    }

    func deleteKelas(nameValue: String) -> Bool {
        do {
            let toDelete = kelasTable.filter(kelasName == nameValue)
            try db?.run(toDelete.delete())
            return true
        } catch { return false }
    }

    // MARK: - FUNGSI RATING & KOMENTAR
        func addRating(videoId: Int, dosenId: Int = 1, scoreValue: Int) -> Bool {
            do {
                // Cek apakah dosen ini sudah pernah memberi rating pada video tersebut
                let existingRating = ratings.filter(ratedVideoId == videoId && ratingDosenId == dosenId)
                
                if try db?.pluck(existingRating) != nil {
                    // Jika sudah ada, update score-nya saja (mengubah rating)
                    let updateQuery = existingRating.update(score <- scoreValue)
                    try db?.run(updateQuery)
                    print("Rating video ID \(videoId) berhasil DIPERBARUI menjadi \(scoreValue) bintang!")
                } else {
                    // Jika belum ada, masukkan data baru
                    let insert = ratings.insert(ratedVideoId <- videoId, ratingDosenId <- dosenId, score <- scoreValue)
                    try db?.run(insert)
                    print("Rating \(scoreValue) bintang berhasil DISIMPAN untuk video ID \(videoId)!")
                }
                return true
            } catch {
                print("Gagal menyimpan rating: \(error)")
                return false
            }
        }
    
    func getAverageRating(for videoIdValue: Int) -> Double {
        var totalScore = 0; var count = 0
        do {
            let query = ratings.filter(ratedVideoId == videoIdValue)
            for row in try db!.prepare(query) { totalScore += row[score]; count += 1 }
        } catch {}
        return count > 0 ? Double(totalScore) / Double(count) : 0.0
    }
    
    func addComment(videoId: Int, userName: String, text: String) -> Bool {
        do {
            let insert = comments.insert(commentVideoId <- videoId, commentUserName <- userName, commentText <- text, commentDate <- Date())
            try db?.run(insert)
            return true
        } catch { return false }
    }

    func getComments(for videoIdValue: Int) -> [CommentModel] {
        var list = [CommentModel]()
        do {
            let query = comments.filter(commentVideoId == videoIdValue).order(commentDate.desc)
            for row in try db!.prepare(query) {
                list.append(CommentModel(id: row[commentId], videoId: row[commentVideoId], userName: row[commentUserName], commentText: row[commentText], date: row[commentDate]))
            }
        } catch {}
        return list
    }

    // MARK: - FUNGSI ANALITIK
    func recordLogin(username: String, role: String) {
        do {
            let insert = loginLogs.insert(logUsername <- username, logRole <- role, logDate <- Date())
            try db?.run(insert)
        } catch {}
    }

    func recordVideoView(videoId: Int, username: String) {
        do {
            let insert = videoViews.insert(viewVideoId <- videoId, viewUsername <- username, viewDate <- Date())
            try db?.run(insert)
        } catch {}
    }

    func GetDailyLogins() -> [LoginStat] {
        var stats = [LoginStat]()
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"

        for i in (0..<7).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -i, to: Date()) else { continue }
            let dayLabel = formatter.string(from: date)
            let startOfDay = calendar.startOfDay(for: date)
            guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { continue }

            for roleName in ["dosen", "mahasiswa"] {
                let count = (try? db?.scalar(loginLogs.filter(logRole == roleName && logDate >= startOfDay && logDate < endOfDay).count)) ?? 0
                stats.append(LoginStat(label: dayLabel, count: count, role: roleName.capitalized))
            }
        }
        return stats
    }

    func getMostViewedVideos(limit: Int = 5) -> [(title: String, views: Int)] {
        var results = [(title: String, views: Int)]()
        let allVideos = getAllVideos()
        for video in allVideos {
            let count = (try? db?.scalar(videoViews.filter(viewVideoId == video.id).count)) ?? 0
            results.append((title: video.title, views: count))
        }
        return results.sorted { $0.views > $1.views }.prefix(limit).map { $0 }
    }

    func getMostActiveUsers(limit: Int = 5) -> [(username: String, role: String, logins: Int)] {
        var userCounts = [String: (role: String, count: Int)]()
        do {
            for row in try db!.prepare(loginLogs) {
                let uname = row[logUsername]; let rname = row[logRole]
                let current = userCounts[uname] ?? (role: rname, count: 0)
                userCounts[uname] = (role: rname, count: current.count + 1)
            }
        } catch {}
        return userCounts.map { (username: $0.key, role: $0.value.role, logins: $0.value.count) }.sorted { $0.logins > $1.logins }.prefix(limit).map { $0 }
    }

    // MARK: - FUNGSI FAVORIT / MY LIST (BARU)
    
    // Fungsi untuk menambah jika belum ada, atau menghapus jika sudah ada
    func toggleFavorite(videoId: Int, username: String) -> Bool {
        do {
            let query = favorites.filter(favVideoId == videoId && favUsername == username)
            if try db?.pluck(query) != nil {
                try db?.run(query.delete())
                return false // Status: Bukan Favorit lagi
            } else {
                let insert = favorites.insert(favVideoId <- videoId, favUsername <- username)
                try db?.run(insert)
                return true // Status: Menjadi Favorit
            }
        } catch { return false }
    }

    // Fungsi mengecek apakah film ini difavoritkan oleh user tertentu
    func checkIsFavorite(videoId: Int, username: String) -> Bool {
        do {
            let query = favorites.filter(favVideoId == videoId && favUsername == username)
            return try db?.pluck(query) != nil
        } catch { return false }
    }

    // Fungsi mengambil daftar film yang difavoritkan oleh user
    func getFavoriteVideos(for usernameValue: String) -> [VideoModel] {
        var videoList = [VideoModel]()
        do {
            let query = favorites.filter(favUsername == usernameValue)
            for fav in try db!.prepare(query) {
                let vidId = fav[favVideoId]
                
                // Cari info detail film berdasarkan ID yang disimpan
                if let videoRow = try db?.pluck(videos.filter(videoId == vidId)) {
                    let avg = getAverageRating(for: vidId)
                    videoList.append(VideoModel(
                        id: vidId, title: videoRow[title], description: videoRow[description],
                        genre: videoRow[genre], director: videoRow[director], videoPath: videoRow[videoPath],
                        averageRating: avg, kelas: videoRow[kelas], creators: videoRow[creators],
                        kodeVideo: videoRow[kodeVideo], thumbnailPath: videoRow[thumbnailPath]
                    ))
                }
            }
        } catch {}
        return videoList
    }
}
