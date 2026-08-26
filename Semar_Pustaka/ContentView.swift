import SwiftUI

struct ContentView: View {
    @State private var loggedInRole: String = ""

    var body: some View {
        Group {
            if loggedInRole == "admin" {
                AdminDashboard(role: $loggedInRole)
            } else if loggedInRole == "mahasiswa" {
                MahasiswaDashboard(role: $loggedInRole)
            } else if loggedInRole == "dosen" {
                DosenDashboard(role: $loggedInRole)
            } else {
                LoginView(role: $loggedInRole)
            }
        }
        .frame(minWidth: 900, minHeight: 600)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Login Form
struct LoginView: View {
    @Binding var role: String
    
    @State private var inputID = ""
    @State private var inputPassword = ""
    @State private var errorMessage = ""
    @State private var isHovering = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.black, Color.nfBackground], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 32) {
                HStack(spacing: 15) {
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 60)
                    
                    Text("SEMAR PUSTAKA")
                        .font(.system(size: 48, weight: .heavy))
                        .foregroundColor(.nfPurple)
                        .tracking(2)
                }

                VStack(spacing: 20) {
                    Text("Masuk")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 10)

                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(.callout)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.nfDarkPurple.opacity(0.8))
                            .cornerRadius(6)
                    }

                    TextField("Username atau Email", text: $inputID)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(Color.nfBackground)
                        .cornerRadius(6)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.nfGray.opacity(0.5), lineWidth: 1))
                        .foregroundColor(.white)

                    SecureField("Password", text: $inputPassword)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(Color.nfBackground)
                        .cornerRadius(6)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.nfGray.opacity(0.5), lineWidth: 1))
                        .foregroundColor(.white)

                    Button(action: handleLogin) {
                        Text("Masuk")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isHovering ? Color.nfLightPurple : Color.nfPurple)
                            .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                    .onHover { hovering in
                        withAnimation(.easeInOut(duration: 0.2)) { isHovering = hovering }
                        if hovering { NSCursor.pointingHand.push() } else { NSCursor.pop() }
                    }
                }
                .padding(40)
                .frame(width: 400)
                .background(Color.nfCard)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.5), radius: 20, x: 0, y: 10)
            }
        }
    }
    
    private func handleLogin() {
        errorMessage = ""
        
        if inputID.lowercased() == "admin" && inputPassword == "admin123" {
            role = "admin"
            UserDefaults.standard.set("admin", forKey: "loggedInUsername")
            return
        }
        
        if let loggedInUser = DatabaseManager.shared.authenticateUser(loginID: inputID, passwordValue: inputPassword) {
            role = loggedInUser.role
            DatabaseManager.shared.recordLogin(username: loggedInUser.username, role: loggedInUser.role)
            // Simpan sesi aktif ke memori lokal
            UserDefaults.standard.set(loggedInUser.username, forKey: "loggedInUsername")
        } else {
            errorMessage = "Maaf, Username/Email atau Password Anda salah."
        }
    }
}

// MARK: - Admin Dashboard (sidebar style)
struct AdminDashboard: View {
    @Binding var role: String
    @State private var selectedTab: AdminTab = .analytics

    enum AdminTab { case analytics, video, user }

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text("SEMAR PUSTAKA")
                    .font(.system(size: 18, weight: .heavy))
                    .foregroundColor(.nfPurple)
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 30)

                SidebarButton(title: "Dashboard Analitik", icon: "chart.bar.xaxis", isSelected: selectedTab == .analytics) { selectedTab = .analytics }
                SidebarButton(title: "Manajemen Video", icon: "film.fill", isSelected: selectedTab == .video) { selectedTab = .video }
                SidebarButton(title: "Manajemen User", icon: "person.2.fill", isSelected: selectedTab == .user) { selectedTab = .user }

                Spacer()

                SidebarButton(title: "Logout", icon: "rectangle.portrait.and.arrow.right", isSelected: false) { role = "" }
                    .padding(.bottom, 20)
            }
            .frame(width: 220)
            .background(Color.black)

            Group {
                switch selectedTab {
                case .analytics: AdminAnalyticsView()
                case .video: AdminVideoManagementView()
                case .user: AdminUserManagementView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color.nfBackground)
    }
}

struct SidebarButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon).frame(width: 20)
                Text(title).font(.system(size: 14, weight: .medium))
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(isSelected ? Color.nfPurple.opacity(0.15) : (isHovering ? Color.white.opacity(0.05) : Color.clear))
            .foregroundColor(isSelected ? .nfPurple : .white)
        }
        .buttonStyle(.plain)
        .onHover { hovering in isHovering = hovering }
    }
}
