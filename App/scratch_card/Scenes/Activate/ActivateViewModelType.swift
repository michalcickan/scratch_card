import Foundation

protocol ActivateViewModelInput {
    func didLoadView()
}

protocol ActivateViewModelOutput: ObservableObject, LoadingIndicatable {
    var title: String { get }
    var bottomButtons: [ButtonViewModel] { get }
    var serviceCard: ServiceCardViewModel { get }
}

protocol ActivateViewModelType: ObservableObject {
    var output: any ActivateViewModelOutput { get }
    var input: ActivateViewModelInput { get }
}
