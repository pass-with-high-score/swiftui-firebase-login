//
//  LoginKit.swift
//  FirebaseLogin
//
//  Created by Nguyen Quang Minh on 8/27/25.
//

import SwiftUI
import FirebaseAuth

struct LoginKit<Content: View>: View {
    init(_ appStorageID: String, @ViewBuilder content: @escaping () -> Content) {
        self._isLoggedIn = .init(wrappedValue: false, appStorageID)
        
        
        /// After Login Content
        self.content = content()
    }
    
    private var content: Content
    @AppStorage private var isLoggedIn: Bool
    @State private var handle: AuthStateDidChangeListenerHandle?
    
    var body: some View {
        Group(content: {
            if isLoggedIn {
                content
            } else {
                LoginView(isLoggedIn: $isLoggedIn)
            }
        })
        .onAppear {
            // Đồng bộ hóa với Firebase: user != nil && verified → in
            handle = Auth.auth().addStateDidChangeListener { _, user in
                let verified = user?.isEmailVerified ?? false
                self.isLoggedIn = (user != nil) && verified
            }
        }
        .onDisappear {
            if let h = handle { Auth.auth().removeStateDidChangeListener(h) }
        }
    }
}

#Preview {
    ContentView()
}
