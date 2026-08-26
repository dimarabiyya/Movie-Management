//
//  AdminUserManagementView.swift
//  Semar_Pustaka
//
//  Created by Dimitry on 27/08/26.
//

import SwiftUI

struct AdminUserManagementView: View {
    @State private var users: [UserModel] = []
    
    // Form Input
    @State private var newUsername = ""
    @State private var newEmail = ""
    @State private var newPhone = ""
    @State private var newPassword = ""
    @State private var newRole = "mahasiswa"
    let roles = ["mahasiswa", "dosen"]
    
    var body: some View {
        ZStack {
            Color.nfBackground.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 24) {
                Text("Manajemen Pengguna")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 30)
                    .padding(.horizontal, 30)
                
                // FORM INPUT (Dibuat 2 baris agar rapi)
                VStack(spacing: 16) {
                    HStack(spacing: 12) {
                        TextField("Username", text: $newUsername).textFieldStyle(.roundedBorder)
                        TextField("Email", text: $newEmail).textFieldStyle(.roundedBorder)
                        TextField("No. HP", text: $newPhone).textFieldStyle(.roundedBorder)
                    }
                    HStack(spacing: 12) {
                        SecureField("Password", text: $newPassword).textFieldStyle(.roundedBorder)
                        Picker("Role", selection: $newRole) {
                            ForEach(roles, id: \.self) { Text($0.capitalized) }
                        }
                        .frame(width: 150)
                        
                        Spacer()
                        
                        Button("Tambah User") {
                            let success = DatabaseManager.shared.addUser(
                                usernameValue: newUsername,
                                emailValue: newEmail,
                                phoneValue: newPhone,
                                passwordValue: newPassword,
                                roleValue: newRole
                            )
                            if success {
                                loadUsers()
                                newUsername = ""; newEmail = ""; newPhone = ""; newPassword = ""
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.nfPurple)
                        .disabled(newUsername.isEmpty || newEmail.isEmpty || newPassword.isEmpty)
                    }
                }
                .padding()
                .background(Color.nfCard)
                .cornerRadius(10)
                .padding(.horizontal, 30)
                
                // TABEL PENGGUNA
                VStack(spacing: 0) {
                    HStack {
                        Text("ID").bold().frame(width: 40, alignment: .leading)
                        Text("Username").bold().frame(width: 140, alignment: .leading)
                        Text("Email").bold().frame(maxWidth: .infinity, alignment: .leading)
                        Text("No. HP").bold().frame(width: 120, alignment: .leading)
                        Text("Role").bold().frame(width: 100, alignment: .leading)
                        Text("Aksi").bold().frame(width: 50, alignment: .center)
                    }
                    .foregroundColor(.nfGray)
                    .font(.caption)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    
                    Divider().background(Color.white.opacity(0.1))
                    
                    ScrollView {
                        ForEach(users) { user in
                            HStack {
                                Text("\(user.id)").frame(width: 40, alignment: .leading)
                                Text(user.username).frame(width: 140, alignment: .leading)
                                Text(user.email).frame(maxWidth: .infinity, alignment: .leading)
                                Text(user.phone).frame(width: 120, alignment: .leading)
                                Text(user.role.capitalized)
                                    .font(.caption.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(user.role == "dosen" ? Color.blue.opacity(0.2) : Color.green.opacity(0.2))
                                    .foregroundColor(user.role == "dosen" ? .blue : .green)
                                    .cornerRadius(4)
                                    .frame(width: 100, alignment: .leading)
                                
                                Button(role: .destructive) {
                                    if DatabaseManager.shared.deleteUser(idValue: user.id) { loadUsers() }
                                } label: {
                                    Image(systemName: "trash").foregroundColor(.nfPurple)
                                        .frame(width: 50, alignment: .center)
                                }
                                .buttonStyle(.plain)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            Divider().background(Color.white.opacity(0.05))
                        }
                    }
                }
                .background(Color.nfCard)
                .cornerRadius(10)
                .padding(.horizontal, 30)
                .padding(.bottom, 30)
            }
        }
        .onAppear { loadUsers() }
    }
    
    private func loadUsers() {
        users = DatabaseManager.shared.getAllUsers()
    }
}
