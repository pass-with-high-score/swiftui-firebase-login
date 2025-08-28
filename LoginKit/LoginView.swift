//
//  LoginView.swift
//  FirebaseLogin
//
//  Created by Nguyen Quang Minh on 8/27/25.
//

import SwiftUI
import FirebaseAuth

/// Login View
struct LoginView: View {
    /// Properties
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isPerforming: Bool = false
    @State private var isCreateAccount: Bool = false
    @State private var isForgotPassword: Bool = false
    @State private var userNotVerified: Bool = false
    @State private var alert: AlertModal = .init(message: "")
    @FocusState private var isFocused: Bool
    @Environment(\.dismiss) private var dismiss
    @Binding var isLoggedIn: Bool
    
    init(isLoggedIn: Binding<Bool> = .constant(false)) {
        self._isLoggedIn = isLoggedIn
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Welcome Back")
                    .font(.largeTitle)
                
                Text("Please Sign in to continue.")
                    .font(.callout)
            }
            .fontWeight(.medium)
            .padding(.top, 5)
            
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
            
            Button{
                isForgotPassword.toggle()
            } label: {
                Text("Forgot Password?")
                    .underline()
            }
            .padding(.top, 10)
            .frame(maxWidth: .infinity, alignment: .trailing)
            
            TaskButton(title: "Sign In") {
                isFocused = false
                await login()
                
            } onStatusChange: { isLoading in
                isPerforming = isLoading
                
            }.padding(.top, 15)
                .disabled(!isSignInButtonEnabeled)
            
            HStack(spacing: 4) {
                Text("Don't have an account?")
                
                Button {
                    isCreateAccount.toggle()
                } label: {
                    Text("Sign Up Here")
                        .underline()
                }
                
            }.font(.callout)
                .fontWeight(.medium)
                .foregroundStyle(Color.primary)
                .frame(maxWidth: .infinity)
            
            Spacer()
            
            /// Your Terms and Privacy Policy
            HStack(alignment:.center, spacing: 4) {
                Link( destination:URL(string: "https://apple.com")!) {
                    Text("Terms of Service")
                        .underline()
                }
                .underline()
                Text("&")
                Link( destination:URL(string: "https://apple.com")!) {
                    Text("Privacy Policy")
                        .underline()
                }
            }.font(.callout)
                .fontWeight(.medium)
                .foregroundStyle(.primary.secondary)
                .frame(maxWidth: .infinity)
        }.frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        ).padding([.horizontal, .top], 20)
            .padding(.bottom, isiOS26 ? 0 : 10)
            .allowsTightening(!isPerforming)
            .opacity(isPerforming ? 0.7 : 1.0)
            .sheet(isPresented: $isCreateAccount) {
                RegisterAccount(
                    isCreatedAccount: $isLoggedIn
                )
                    .presentationDetents([.height(420)])
                    .presentationBackground(.background)
                /// Since iOS 26 adapts its corner radius to it's device's conner radius?
                    .presentationCornerRadius(isiOS26 ? nil : 30 )
                
            }
            .sheet(isPresented: $isForgotPassword) {
                ForgotPassword()
                    .presentationDetents([.height(230)])
                    .presentationBackground(.background)
                /// Since iOS 26 adapts its corner radius to it's device's conner radius?
                    .presentationCornerRadius(isiOS26 ? nil : 30 )
                
            }
            .sheetAlert(
                isPresented: $userNotVerified,
                prominentSymbol: "envelope.badge",
                title: "Email Verification",
                message: "We have sent a verification email to\nyour address. Please check you inbox.",
                buttonTitle: "Verified?",
                buttonAction: {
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
                                    self.isLoggedIn = true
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
            .customAlert($alert)
            .focused($isFocused)
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .interactiveDismissDisabled(isPerforming || isFocused)
        
        var isSignInButtonEnabeled: Bool {
            return !email.isEmpty && !password.isEmpty && password.count >= 6
        }
    }
    
    private func login() async {
        do {
            let auth = Auth.auth()
            let result = try await auth.signIn(withEmail: email, password: password)
            if result.user.isEmailVerified {
                userNotVerified = false
                alert = .init(
                    icon: "checkmark.circle.fill",
                    title: "Login Successful!",
                    message: "Welcome back.",
                    show: true,
                    action: {
                        dismiss()
                    })
            } else {
                userNotVerified = true
                try auth.signOut()
                alert = .init(
                    icon: "exclamationmark.triangle.fill",
                    title: "Email Not Verified",
                    message: "Please verify your email before signing in.",
                    show: true
                )
            }
        } catch {
            alert.message = error.localizedDescription
            alert.show = true
        }
    }
}

#Preview {
    LoginView()
}
