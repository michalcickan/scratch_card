import SwiftUI

struct BodyContainer<Content: View>: View {
    let isLoading: Bool
    let content: Content
    
    init(isLoading: Bool = false,
         @ViewBuilder content: () -> Content) {
        self.isLoading = isLoading
        self.content = content()
    }
    
    var body: some View {
        if isLoading {
            ProgressView()
                .progressViewStyle(.circular)
        } else {
            VStack {
                content
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    BodyContainer {
        Text("Hello, World!")
    }
}
