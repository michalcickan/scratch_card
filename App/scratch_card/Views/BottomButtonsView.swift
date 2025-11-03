import Foundation
import SwiftUI

struct BottomButtonsView: View {
    let bottomButtons: [ButtonViewModel]
    
    init(_ bottomButtons: [ButtonViewModel]) {
        self.bottomButtons = bottomButtons
    }
    
    var body: some View {
        return HStack {
            ForEach(bottomButtons, id: \.title) { viewModel in
                ButtonView(viewModel: viewModel)
            }
        }
    }
}
