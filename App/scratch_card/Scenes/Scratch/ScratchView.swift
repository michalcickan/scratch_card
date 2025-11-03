import SwiftUI

struct ScratchView<ViewModel: ScratchViewModelType>: View {
    @StateObject var viewModel: ViewModel
    
    var body: some View {
        BodyContainer(isLoading: viewModel.output.isLoading) {
            ServiceCardView(
                viewModel: viewModel.output.serviceCard
            )
            BottomButtonsView(viewModel.output.bottomButtons)
        }
        .navigationTitle(viewModel.output.title)
        .onAppear() {
            self.viewModel.input.didLoadView()
        }
    }
}

#Preview {
    ScratchView(viewModel: ScratchViewModel())
}
