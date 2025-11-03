import Foundation
import SwiftUI

enum ButtonType {
    case primary, secondary
}

struct ButtonViewModel {
    typealias DidTap = () -> Void
    
    let title: String
    let didTap: DidTap
    let type: ButtonType
    
    static func activateButton(_ didTap: @escaping DidTap, type: ButtonType = .primary) -> ButtonViewModel {
        ButtonViewModel(
            title: String(localizable: .commonActivateButton),
            didTap: didTap,
            type: type
        )
    }
    
    static func scratchButton(_ didTap: @escaping DidTap, type: ButtonType = .primary) -> ButtonViewModel {
        ButtonViewModel(
            title: String(localizable: .commonScratchButton),
            didTap: didTap,
            type: type
        )
    }
}

struct ButtonView: View {
    let viewModel: ButtonViewModel
    
    var body: some View {
        Button(action: viewModel.didTap) {
            Text(viewModel.title)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
                .background(viewModel.type.shapeStyle)
        }
        .tint(viewModel.type.tintColor)
    }
}

fileprivate extension ButtonType {
    var tintColor: Color {
        switch self {
        case .primary: return .accentColor
        case .secondary: return .primary
        }
    }
    
    var shapeStyle: Color {
        switch self {
        case .primary: return .primary
        case .secondary: return .secondary
        }
    }
}
