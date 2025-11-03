import SwiftUI

struct ActivateView<ViewModel: ActivateViewModelType>: View {
    @StateObject var viewModel: ViewModel
    
    var body: some View {
        BodyContainer {
            ServiceCardView(viewModel: viewModel.output.serviceCard)
            BottomButtonsView(viewModel.output.bottomButtons)
        }
        .navigationTitle(viewModel.output.title)
    }
}

#Preview {
    ActivateView(viewModel: ActivateViewModel())
}
