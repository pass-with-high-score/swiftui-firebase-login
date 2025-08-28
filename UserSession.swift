//
//  UserSession.swift
//  FirebaseLogin
//
//  Created by Nguyen Quang Minh on 8/27/25.
//

import SwiftUI
import FirebaseAuth

final class UserSession: ObservableObject {
    @Published var user: User? = Auth.auth().currentUser
    private var handle: AuthStateDidChangeListenerHandle?
    
    init() {
        handle = Auth.auth().addStateDidChangeListener { _, user in
            self.user = user
        }
    }
    deinit {
        if let h = handle { Auth.auth().removeStateDidChangeListener(h) }
    }
    
    func reload() async {
        guard let u = Auth.auth().currentUser else { return }
        try? await u.reload()
        self.user = Auth.auth().currentUser // cập nhật lại sau reload
    }
    
    func sendEmailVerification() async throws {
        guard let u = Auth.auth().currentUser else { return }
        try await u.sendEmailVerification()
    }
    
    func signOut() {
        try? Auth.auth().signOut()
    }
}
