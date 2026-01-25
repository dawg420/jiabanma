//
//  UserAvatarView.swift
//  Vibe Coded 加班吗
//
//  Created by ByteDance on 25/1/26.
//
import SwiftUI
/// Reusable user avatar view component
struct UserAvatarView: View {
    let user: User?
    let size: CGFloat
    
    var body: some View {
        if let avatarURL = user?.avatarURL,
           let url = URL(string: avatarURL) {
            // Show user's uploaded avatar
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: size, height: size)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: size, height: size)
                        .clipShape(Circle())
                case .failure:
                    defaultAvatar
                @unknown default:
                    defaultAvatar
                }
            }
        } else {
            // Show default avatar with initial
            defaultAvatar
        }
    }
    
    @ViewBuilder
    private var defaultAvatar: some View {
        Circle()
            .fill(Constants.Colors.primary.opacity(0.2))
            .frame(width: size, height: size)
            .overlay(
                Text(user?.displayName.prefix(1).uppercased() ?? "?")
                    .font(.system(size: size * 0.4, weight: .bold))
                    .foregroundColor(Constants.Colors.primary)
            )
    }
}
