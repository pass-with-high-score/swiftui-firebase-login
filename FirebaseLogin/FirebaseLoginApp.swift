//
//  FirebaseLoginApp.swift
//  FirebaseLogin
//
//  Created by Nguyen Quang Minh on 8/27/25.
//

import SwiftUI
import Firebase

@main
struct FirebaseLoginApp: App {
    @StateObject private var session = UserSession()
    
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .environmentObject(session)
    }
}
