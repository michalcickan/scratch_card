import Foundation

protocol HomeViewModelInput {
    func didLoadView()
    func didTapReset()
}

protocol HomeViewModelOutput: ObservableObject {
    var title: String { get }
    var serviceCard: ServiceCardViewModel { get }
    var bottomButtons: [ButtonViewModel] { get }
}

protocol HomeViewModelType: ObservableObject {
    var output: any HomeViewModelOutput { get }
    var input: HomeViewModelInput { get }
}
