import Elementary
import ElementaryUI

enum AppButtonVariant: Sendable {
    case primary
    case secondary
    case ghost
}

@View
struct AppButton {
    let label: String
    var variant: AppButtonVariant = .primary
    var type: HTMLAttribute<HTMLTag.button>.ButtonType = .button
    var disabled: Bool = false
    var extraClass: String?
    var action: () -> Void

    var body: some View {
        button(
            .type(type),
            .disabled(disabled),
            .class(
                cn(
                    "inline-flex items-center justify-center gap-2 rounded-lg px-4 py-2 text-sm font-medium transition-colors focus:outline-none focus-visible:ring-2 focus-visible:ring-sky-400 disabled:cursor-not-allowed disabled:opacity-50",
                    variantClasses,
                    extraClass
                )
            )
        ) {
            label
        }
        .onClick {
            guard !disabled else { return }
            action()
        }
    }

    private var variantClasses: String {
        switch variant {
        case .primary:
            return "bg-sky-500 text-slate-950 hover:bg-sky-400"
        case .secondary:
            return "border border-slate-700 bg-slate-800 text-slate-100 hover:bg-slate-700"
        case .ghost:
            return "text-slate-300 hover:bg-slate-800/70 hover:text-white"
        }
    }
}
