import SwiftUI

struct HomeView<ViewModel: HomeViewModelType>: View {
    @StateObject var viewModel: ViewModel
    
    var body: some View {
        BodyContainer {
            ServiceCardView(
                viewModel: viewModel.output.serviceCard
            )
            BottomButtonsView(viewModel.output.bottomButtons)
        }
        .navigationBarTitle(viewModel.output.title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(String(localizable: .commonResetButton)) {
                    viewModel.input.didTapReset()
                }
            }
        }
        .onAppear() {
            viewModel.input.didLoadView()
        }
    }
}

#Preview {
    HomeView(
        viewModel: HomeViewModel()
    )
}
