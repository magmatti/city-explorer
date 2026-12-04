import SwiftUI

struct AllowsLandscape: ViewModifier {
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                OrientationLock.shared.mask = .allButUpsideDown
            }
            .onDisappear {
                OrientationLock.shared.mask = .portrait
            }
    }
}

extension View {
    
    func allowsLandscape() -> some View {
        modifier(AllowsLandscape())
    }
}
