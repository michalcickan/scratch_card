import SwiftUI
import Combine

struct AlertPresenter: ViewModifier {
    @Binding var alertData: AlertData?
    
    func body(content: Content) -> some View {
        content
            .alert(
                alertData?.title ?? "",
                isPresented: Binding(
                    get: { alertData != nil },
                    set: { _ in alertData = nil }
                ),
                presenting: alertData
            ) { data in
                Group {
                    if data.actions.isEmpty {
                        Button("OK", role: .cancel) { alertData = nil }
                    } else {
                        ForEach(data.actions) { action in
                            Button(
                                action.title,
                                role: action.role.convert,
                                action: action.handler ?? { }
                            )
                        }
                    }
                }
            } message: { d in
                if let msg = d.message { Text(msg) }
            }
    }
}

fileprivate extension AlertAction.Role {
    var convert: ButtonRole? {
        switch self {
        case .cancel: return .cancel
        case .destructive: return .destructive
        case .none: return nil
        }
    }
}

extension View {
    func alert(for alertData: Binding<AlertData?>) -> some View {
        modifier(AlertPresenter(alertData: alertData))
    }
}
