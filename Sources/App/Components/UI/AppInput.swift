import Elementary
import ElementaryUI

@View
struct AppInput {
    let label: String
    let placeholder: String
    @Binding var value: String
    var errorMessage: String?
    var extraClass: String?

    var body: some View {
        div(.class("flex flex-col gap-1.5")) {
            labelTag
            input(
                .type(.text),
                .placeholder(placeholder),
                .value(value),
                .class(
                    cn(
                        "w-full rounded-lg border bg-slate-900/90 px-3.5 py-2 text-sm text-slate-100 placeholder-slate-500 transition-colors focus:outline-none focus:ring-2",
                        errorMessage == nil
                            ? "border-slate-700 focus:border-sky-400 focus:ring-sky-400/30"
                            : "border-rose-500 focus:border-rose-400 focus:ring-rose-400/30",
                        extraClass
                    )
                )
            )
            .onInput { event in
                if let newValue = event.targetValue {
                    value = newValue
                }
            }

            if let errorMessage {
                p(.class("text-xs text-rose-400")) {
                    errorMessage
                }
            }
        }
    }

    @HTMLBuilder
    private var labelTag: some HTML {
        Elementary.label(.class("text-xs font-medium uppercase tracking-wider text-slate-400")) {
            label
        }
    }
}
