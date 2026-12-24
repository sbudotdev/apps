import SwiftUI

/// The question before an action of the Chiave. On iPhone the dialog is a bubble over the row,
/// which at the accessibility sizes breaks every word in half; there the screen-wide alert asks
/// instead, as `SbuButton` does.
private struct KeyConfirmation: ViewModifier {
    let title: LocalizedStringKey
    @Binding var isPresented: Bool
    let button: LocalizedStringKey
    let role: ButtonRole?
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        content
            .confirmationDialog(title, isPresented: isPresentedIn(bubble: true), titleVisibility: .visible) {
                Button(button, role: role, action: action)
                Button("Annulla", role: .cancel) {}
            }
            .alert(title, isPresented: isPresentedIn(bubble: false)) {
                Button(button, role: role, action: action)
                Button("Annulla", role: .cancel) {}
            }
    }

    private func isPresentedIn(bubble: Bool) -> Binding<Bool> {
        dynamicTypeSize.isAccessibilitySize == bubble ? .constant(false) : $isPresented
    }
}

extension View {
    func keyConfirmation(_ title: LocalizedStringKey, isPresented: Binding<Bool>, button: LocalizedStringKey,
                         role: ButtonRole? = nil, action: @escaping () -> Void) -> some View {
        modifier(KeyConfirmation(title: title, isPresented: isPresented, button: button, role: role, action: action))
    }
}
