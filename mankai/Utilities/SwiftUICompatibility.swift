import SwiftUI

extension View {
    @ViewBuilder
    func onValueChange<Value: Equatable>(
        of value: Value, initial: Bool = false, perform action: @escaping (Value, Value) -> Void
    ) -> some View {
        if #available(iOS 17, *) {
            onChange(of: value, initial: initial, action)
        } else {
            onChange(of: value) { [value] newValue in action(value, newValue) }
                .onAppear { if initial { action(value, value) } }
        }
    }

    func onValueChange<Value: Equatable>(
        of value: Value, initial: Bool = false, perform action: @escaping () -> Void
    ) -> some View {
        onValueChange(of: value, initial: initial) { _, _ in action() }
    }

    @ViewBuilder
    func itemDestination<Item: Hashable, Destination: View>(
        item: Binding<Item?>, @ViewBuilder destination: @escaping (Item) -> Destination
    ) -> some View {
        if #available(iOS 17, *) {
            navigationDestination(item: item, destination: destination)
        } else {
            navigationDestination(isPresented: Binding(
                get: { item.wrappedValue != nil },
                set: { if !$0 { item.wrappedValue = nil } }
            )) {
                if let value = item.wrappedValue { destination(value) }
            }
        }
    }

    @ViewBuilder func zeroListSectionSpacing() -> some View {
        if #available(iOS 17, *) { listSectionSpacing(0) } else { self }
    }

    @ViewBuilder func alwaysBounceVertically() -> some View {
        if #available(iOS 16.4, *) { scrollBounceBehavior(.always, axes: .vertical) } else { self }
    }

    @ViewBuilder func keepMenuOpen() -> some View {
        if #available(iOS 16.4, *) { menuActionDismissBehavior(.disabled) } else { self }
    }

    @ViewBuilder func excludeFromSelection() -> some View {
        if #available(iOS 17, *) { selectionDisabled() } else { self }
    }

    @ViewBuilder func adaptiveScrollClipDisabled() -> some View {
        if #available(iOS 17, *) { scrollClipDisabled() } else { self }
    }

    @ViewBuilder func fillEmptyViewport() -> some View {
        if #available(iOS 17, *) { containerRelativeFrame(.vertical) } else { padding(.vertical, 48) }
    }
}

struct IconButton: View {
    let title: LocalizedStringKey
    let image: String
    let role: ButtonRole?
    let action: () -> Void

    init(_ title: LocalizedStringKey, systemImage: String, role: ButtonRole? = nil,
         action: @escaping () -> Void) {
        self.title = title
        self.image = systemImage
        self.role = role
        self.action = action
    }

    var body: some View {
        Button(role: role, action: action) { Label(title, systemImage: image) }
    }
}

struct EmptyStateView<Title: View, Description: View, Actions: View>: View {
    @ViewBuilder var label: () -> Title
    @ViewBuilder var description: () -> Description
    @ViewBuilder var actions: () -> Actions

    var body: some View {
        if #available(iOS 17, *) {
            ContentUnavailableView(label: label, description: description, actions: actions)
        } else {
            VStack(spacing: 10) {
                label().font(.title3.bold())
                description().font(.subheadline).foregroundStyle(.secondary)
                actions()
            }
            .multilineTextAlignment(.center).padding().frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

extension EmptyStateView where Actions == EmptyView {
    init(@ViewBuilder label: @escaping () -> Title,
         @ViewBuilder description: @escaping () -> Description = { EmptyView() }) {
        self.init(label: label, description: description, actions: { EmptyView() })
    }
}

extension EmptyStateView where Title == Label<Text, Image>, Description == Text?, Actions == EmptyView {
    init(_ title: LocalizedStringKey, systemImage: String, description: Text? = nil) {
        self.init(label: { Label(title, systemImage: systemImage) }, description: { description })
    }
}
