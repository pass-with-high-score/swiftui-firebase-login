//
//  TaskButton.swift
//  FirebaseLogin
//
//  Created by Nguyen Quang Minh on 8/27/25.
//

import SwiftUI

/// Custom Task Button, which will disable it's button action till it's is completed!
struct TaskButton: View {
    var title: String
    var task: () async -> ()
    var onStatusChange: (Bool) -> () = {_ in}
    @State private var isLoading: Bool = false
    var body: some View {
        Button{
            Task {
                isLoading = true
                await task()
                try? await Task.sleep(for: .seconds(0.1))
                isLoading = false
            }
        } label: {
            Text(title)
                .font(.callout)
                .fontWeight(.semibold)
                .opacity(isLoading ? 0 : 1.0)
                .overlay(content: {
                    ProgressView()
                        .opacity(isLoading ? 1.0 : 0)
                })
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }
        .tint(.primary)
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .animation(.easeOut(duration: 0.25), value: isLoading)
        /// Disable the button when it's performing its action
        .disabled(isLoading)
        .onChange(of: isLoading) { oldValue, newValue in
            withAnimation(.easeInOut(duration: 0.25)) {
                onStatusChange(newValue)
            }
            
        }
    }
}

#Preview {
    TaskButton(
        title: "Sign In",
        task: {
            try? await Task.sleep(for: .seconds(2))
        },
        onStatusChange: { isLoading in
            print("Is Loading: \(isLoading)")
        }
    )
}
