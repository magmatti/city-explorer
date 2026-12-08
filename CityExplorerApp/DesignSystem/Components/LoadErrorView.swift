import SwiftUI

struct LoadErrorView: View {
    
    let retry: () -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            Text("Couldn't load. Check your connection and try again.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Try again", action: retry)
                .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}

#Preview {
    LoadErrorView {}
}
