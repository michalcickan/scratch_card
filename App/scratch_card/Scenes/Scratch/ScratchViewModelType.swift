import Foundation

protocol ScratchViewModelInput {
    func didLoadView()
}

protocol ScratchViewModelOutput: ObservableObject, LoadingIndicatable {
    var title: String { get }
    var serviceCard: ServiceCardViewModel { get }
    var bottomButtons: [ButtonViewModel] { get }
}

protocol ScratchViewModelType: ObservableObject {
    var output: any ScratchViewModelOutput { get }
    var input: ScratchViewModelInput { get }
}
