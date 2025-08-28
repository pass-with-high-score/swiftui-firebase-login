//
//  ContentView.swift
//  FirebaseLogin
//
//  Created by Nguyen Quang Minh on 8/27/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        LoginKit("user_login_status") {
            HomeView()
        }
    }
}

#Preview {
    ContentView()
}
