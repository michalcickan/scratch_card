import SwiftUI

struct ServiceCardViewModel {
    @State var status: PersistentStatus
    @State var title: String
}

struct ServiceCardView: View {
    let viewModel:  ServiceCardViewModel
    
    var body: some View {
        VStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(viewModel.color)
                .frame(height: 120)
                .overlay(Text(viewModel.title)
                    .foregroundColor(.white).bold())
        }
    }
}

fileprivate extension ServiceCardViewModel {
    var color: Color {
        switch status {
        case .active:
             Color.green
        case .scratched, .unscratched:
            Color.gray
        }
    }
}
