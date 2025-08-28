//
//  ForgotPassword.swift
//  FirebaseLogin
//
//  Created by Nguyen Quang Minh on 8/27/25.
//

import SwiftUI
import FirebaseAuth

/// Forgot Passowrd  View
struct ForgotPassword: View {
    /// Properties
    @State private var email: String = ""
    @State private var isPerforming: Bool = false
    @State private var alert: AlertModal = .init(message: "")
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Forgot Password?")
                    .font(.title)
                
                Text("Don't worry! We'll send you a link to reset it.")
                    .textScale(.secondary)
                    .foregroundStyle(.gray)
            }
            .fontWeight(.medium)
            .padding(.top, 16)
            
            IconTextField(
                hint: "Email Address",
                symbol: "envelope",
                value: $email
            ).padding(.top, 10)
            
            TaskButton(title: "Send Reset Link") {
                isFocused = false
                await sendResetPassword()
                
            } onStatusChange: { isLoading in
                isPerforming = isLoading
                
            }.padding(.top, 15)
                .disabled(!isResetLinkEnabled)
        }.frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        ).padding([.horizontal, .top], 20)
            .padding(.bottom, isiOS26 ? 0 : 10)
            .allowsTightening(!isPerforming)
            .opacity(isPerforming ? 0.7 : 1.0)
            .focused($isFocused)
            .customAlert($alert)
            /// Disable interaction when performing
            .interactiveDismissDisabled(isPerforming || isFocused)
        
        var isResetLinkEnabled: Bool {
            return !email.isEmpty
        }
    }
    
    private func sendResetPassword() async {
        do {
            let auth = Auth.auth()
            try await auth.sendPasswordReset(withEmail: email)
            alert = .init(icon: "checkmark.circle.fill", title: "Email Sent!", message: "Check your email for a link to reset your password.", show: true, action: {
                dismiss()
            })
        } catch {
            alert.message = error.localizedDescription
            alert.show = true
        }
    }
}
#Preview {
    ForgotPassword()
}
