//
//  ProfileMenu.swift
//  Semar_Pustaka
//
//  Created by Dimitry on 27/08/26.
//

import SwiftUI

struct ProfileMenu: View {
    let initial: String
    let displayName: String
    let onLogout: () -> Void

    var body: some View {
        Menu {
            Text(displayName)
            Divider()
            Button(role: .destructive, action: onLogout) {
                Label("Logout", systemImage: "rectangle.portrait.and.arrow.right")
            }
        } label: {
            Circle()
                .fill(Color.nfPurple)
                .frame(width: 36, height: 36)
                .overlay(
                    Text(initial)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                )
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
    }
}
