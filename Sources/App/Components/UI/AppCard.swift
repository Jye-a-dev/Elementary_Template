import Elementary
import ElementaryUI

@View
struct AppCard<Content: View> {
    var title: String?
    var subtitle: String?
    var extraClass: String?
    @ViewBuilder var content: () -> Content

    var body: some View {
        section(
            .class(
                cn(
                    "rounded-2xl border border-slate-800 bg-slate-900/70 p-6 shadow-lg shadow-slate-950/40 backdrop-blur",
                    extraClass
                )
            )
        ) {
            if title != nil || subtitle != nil {
                header(.class("mb-4 flex flex-col gap-1")) {
                    if let title {
                        h2(.class("text-lg font-semibold text-slate-100")) { title }
                    }
                    if let subtitle {
                        p(.class("text-sm text-slate-400")) { subtitle }
                    }
                }
            }
            content()
        }
    }
}
