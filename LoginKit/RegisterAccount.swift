//
//  RegisterAccount.swift
//  FirebaseLogin
//
//  Created by Nguyen Quang Minh on 8/27/25.
//

import SwiftUI
import FirebaseAuth

/// Register Account View
struct RegisterAccount: View {
    /// Properties
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var passwordConfirmation: String = ""
    @State private var isPerforming: Bool = false
    @State private var userVerificatioModal: Bool = false
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isFocused: Bool
    @State private var alert: AlertModal = .init(message: "")
    @Binding var isCreatedAccount: Bool
    
    init(isCreatedAccount: Binding<Bool> = .constant(false)) {
        self._isCreatedAccount = isCreatedAccount
    }
    
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Let's get you started!")
                    .font(.title)
                
                Text("It's quick and easy.")
                    .textScale(.secondary)
            }
            .fontWeight(.medium)
            .padding(.top, 16)
            
            IconTextField(
                hint: "Email Address",
                symbol: "envelope",
                value: $email
            ).padding(.top, 10)
            
            IconTextField(
                hint: "Password",
                symbol: "lock",
                isPassword: true,
                value: $password
            )
            
            IconTextField(
                hint: "Confirm Password",
                symbol: "lock",
                isPassword: true,
                value: $passwordConfirmation
            )
            
            TaskButton(title: "Create Account") {
                isFocused = false
                await createAccount()
                
            } onStatusChange: { isLoading in
                isPerforming = isLoading
                
            }.padding(.top, 15)
                .disabled(!isCreateAccountEnabled)
            
            Spacer()
            
            /// Your other links for account Creation
            HStack(alignment:.center, spacing: 4) {
                Link( destination:URL(string: "https://apple.com")!) {
                    Text("By creating an account, you agree to\nour terms of use and privacy policy.")
                        .font(.caption)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.center)
                        .underline()
                }
                .underline()
            }.font(.callout)
                .fontWeight(.medium)
                .foregroundStyle(.primary.secondary)
                .frame(maxWidth: .infinity)
        }.frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
        .padding([.horizontal, .top], 20)
        .padding(.bottom, isiOS26 ? 0 : 10)
        .allowsTightening(!isPerforming)
        .opacity(isPerforming ? 0.7 : 1.0)
        .focused($isFocused)
        .customAlert($alert)
        .sheetAlert(
            isPresented: $userVerificatioModal,
            prominentSymbol: "envelope.badge",
            title: "Email Verification",
            message: "We have sent a verification email to\nyour address. Please check you inbox.",
            buttonTitle: "Verified?",
            buttonAction: {
                /// Checking if the user has verified their email
                if let user = Auth.auth().currentUser {
                    try? await user.reload()
                    if user.isEmailVerified {
                        alert = .init(
                            icon: "checkmark.circle.fill",
                            title: "Email Verified!",
                            message:"Thank you for verifying your email address.",
                            show: true,
                            action: {
                                dismiss()
                                isCreatedAccount = true
                            })
                    } else {
                        alert = .init(
                            icon: "xmark.octagon.fill",
                            title: "Not Verified",
                            message: "Your email is not verified yet. Please check your inbox.",
                            show: true)
                    }
                }
            }
        )
        /// Disable interaction when performing
        .interactiveDismissDisabled(isPerforming || isFocused)
        
        var isCreateAccountEnabled: Bool {
            return !email.isEmpty && !password.isEmpty && password.count >= 6 && password == passwordConfirmation
        }
    }
    
    private func createAccount() async {
        do {
            let auth = Auth.auth()
            let result =   try await auth
                .createUser(withEmail: email, password: password)
            
            try await result.user.sendEmailVerification()
            userVerificatioModal = true
        } catch {
            /// if failed to send email, delete the created user
            if let user = Auth.auth().currentUser {
                try? await user.delete()
            }
            alert.message = error.localizedDescription
            alert.show = true
        }
    }
}


#Preview {
    RegisterAccount()
}
