//
//  HomeView.swift
//  FirebaseLogin
//
//  Created by Nguyen Quang Minh on 8/27/25.
//

import SwiftUI
import FirebaseAuth

struct HomeView: View {
    var body: some View {
        TabView {
            Text("Home Screen")
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            Text("Search Screen")
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
            
            ProfileTab()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
    }
}

struct ProfileTab: View {
    @EnvironmentObject var session: UserSession
    @State private var toast: String?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Avatar + tên
                HStack(spacing: 16) {
                    AvatarView(url: session.user?.photoURL)
                        .frame(width: 64, height: 64)
                        .clipShape(Circle())
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(session.user?.displayName ?? "No display name")
                            .font(.title3).fontWeight(.semibold)
                        Text(session.user?.email ?? "No email")
                            .foregroundColor(.secondary)
                            .textSelection(.enabled)
                    }
                    Spacer()
                }
                
                // Trạng thái xác minh
                StatusBadge(isVerified: session.user?.isEmailVerified == true)
                
                // Thông tin chi tiết
                InfoCard {
                    InfoRow(label: "UID", value: session.user?.uid ?? "-") {
                        Button("Copy") {
                            if let uid = session.user?.uid {
                                UIPasteboard.general.string = uid
                                toast = "Copied UID"
                            }
                        }
                    }

                    InfoRow(label: "Provider",
                            value: session.user?.providerData.first?.providerID ?? "-")
                    InfoRow(label: "Phone",
                            value: session.user?.phoneNumber ?? "-")
                    InfoRow(label: "Created",
                            value: session.user?.metadata.creationDate?.formatted(date: .abbreviated, time: .shortened) ?? "-")
                    InfoRow(label: "Last sign-in",
                            value: session.user?.metadata.lastSignInDate?.formatted(date: .abbreviated, time: .shortened) ?? "-")
                }
                
                // Actions
                VStack(spacing: 12) {
                    HStack {
                        Button {
                            Task { await session.reload(); toast = "Refreshed" }
                        } label: {
                            Label("Refresh profile", systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(.bordered)
                        
                        if session.user?.isEmailVerified == false {
                            Button {
                                Task {
                                    do {
                                        try await session.sendEmailVerification()
                                        toast = "Verification email sent"
                                    } catch {
                                        toast = error.localizedDescription
                                    }
                                }
                            } label: {
                                Label("Resend verify", systemImage: "envelope.badge")
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    
                    Button(role: .destructive) {
                        session.signOut() // LoginKit listener sẽ tự đưa về Login
                    } label: {
                        Label("Log out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
        }
        .overlay(alignment: .bottom) {
            if let toast {
                Text(toast)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.bottom, 20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                            withAnimation { self.toast = nil }
                        }
                    }
            }
        }
        .animation(.spring(), value: toast)
    }
}

// MARK: - Small UI pieces
private struct AvatarView: View {
    let url: URL?
    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { img in
                    img.resizable().scaledToFill()
                } placeholder: {
                    ProgressView()
                }
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .resizable().scaledToFit()
                    .foregroundStyle(.secondary)
            }
        }
        .background(Color.gray.opacity(0.1))
    }
}

private struct StatusBadge: View {
    let isVerified: Bool
    var body: some View {
        Label(isVerified ? "Email verified" : "Email not verified",
              systemImage: isVerified ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
        .padding(.vertical, 8).padding(.horizontal, 12)
        .background(isVerified ? Color.green.opacity(0.15) : Color.yellow.opacity(0.15), in: Capsule())
        .foregroundColor(isVerified ? .green : .orange)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct InfoCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            content
        }
        .padding(14)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
private struct InfoRow: View {
    let label: String
    let value: String
    let trailing: AnyView?
    
    init(label: String, value: String) {
        self.label = label
        self.value = value
        self.trailing = nil
    }
    
    init(label: String, value: String, @ViewBuilder trailing: () -> some View) {
        self.label = label
        self.value = value
        self.trailing = AnyView(trailing())
    }
    
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).foregroundColor(.secondary)
            Spacer(minLength: 12)
            Text(value)
                .font(.callout)
                .textSelection(.enabled)
            
            if let trailing {
                Spacer(minLength: 8)
                trailing
            }
        }
        .padding(.vertical, 4)
    }
}



#Preview {
    HomeView()
}
