import Elementary
import ElementaryUI

@View
struct MainLayout<Content: View> {
    let title: String
    @ViewBuilder var content: () -> Content

    var body: some View {
        div(.class("flex min-h-screen flex-col bg-slate-950 text-slate-100")) {
            header(.class("border-b border-slate-800/80 bg-slate-950/80 backdrop-blur")) {
                div(.class("mx-auto flex max-w-5xl items-center justify-between px-6 py-4")) {
                    div(.class("flex items-center gap-3")) {
                        span(
                            .class(
                                "inline-flex h-8 w-8 items-center justify-center rounded-lg bg-sky-500/15 text-sky-400"
                            )
                        ) {
                            "E"
                        }
                        span(.class("text-base font-semibold tracking-tight text-slate-100")) {
                            title
                        }
                    }
                    span(
                        .class(
                            "rounded-full border border-slate-800 bg-slate-900 px-3 py-1 text-xs text-slate-400"
                        )
                    ) {
                        "Swift 6 + ElementaryUI"
                    }
                }
            }

            main(.class("mx-auto w-full max-w-5xl flex-1 px-6 py-10")) {
                content()
            }

            footer(.class("border-t border-slate-800/80 py-6 text-center text-xs text-slate-500")) {
                "Elementary + SwiftWasm Production Template"
            }
        }
    }
}
