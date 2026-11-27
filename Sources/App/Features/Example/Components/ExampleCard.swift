import Elementary
import ElementaryUI

@View
struct ExampleCard {
    @State private var service = ExampleService()
    @State private var titleInput: String = ""
    @State private var categoryInput: String = "Feature"
    @State private var validationError: String?

    var body: some View {
        AppCard(
            title: "Task Workspace",
            subtitle: "Declarative ElementaryUI + @State + Typed Validation"
        ) {
            div(.class("flex flex-col gap-6")) {
                div(.class("grid gap-4 sm:grid-cols-3")) {
                    div(.class("sm:col-span-2")) {
                        AppInput(
                            label: "Task Title",
                            placeholder: "e.g. Implement auth module",
                            value: $titleInput,
                            errorMessage: validationError
                        )
                    }
                    AppInput(
                        label: "Category",
                        placeholder: "Feature",
                        value: $categoryInput
                    )
                }

                div(.class("flex flex-wrap items-center gap-3")) {
                    AppButton(label: "Add Task", variant: .primary) {
                        handleAdd()
                    }
                    AppButton(
                        label: service.isSyncing ? "Syncing..." : "Sync API",
                        variant: .secondary,
                        disabled: service.isSyncing
                    ) {
                        Task {
                            await service.syncFromApi()
                        }
                    }
                }

                if let apiError = service.apiErrorMessage {
                    p(
                        .class(
                            "rounded-lg border border-amber-500/30 bg-amber-500/10 px-3 py-2 text-xs text-amber-300"
                        )
                    ) {
                        apiError
                    }
                }

                ul(
                    .class(
                        "flex flex-col divide-y divide-slate-800 rounded-xl border border-slate-800 bg-slate-950/60"
                    )
                ) {
                    for item in service.items {
                        li(.class("flex items-center justify-between gap-4 px-4 py-3")) {
                            div(.class("flex items-center gap-3")) {
                                checkIcon(completed: item.completed)
                                div(.class("flex flex-col")) {
                                    span(
                                        .class(
                                            cn(
                                                "text-sm font-medium",
                                                item.completed
                                                    ? "text-slate-500 line-through"
                                                    : "text-slate-100"
                                            )
                                        )
                                    ) {
                                        item.title
                                    }
                                    span(.class("text-xs text-slate-500")) {
                                        item.category
                                    }
                                }
                            }
                            AppButton(
                                label: item.completed ? "Undo" : "Done",
                                variant: .ghost
                            ) {
                                service.toggleCompleted(id: item.id)
                            }
                        }
                    }
                }
            }
        }
    }

    private func handleAdd() {
        switch ExampleSchema.validateCreateInput(title: titleInput, category: categoryInput) {
        case .success(let request):
            validationError = nil
            service.addItem(from: request)
            titleInput = ""
        case .failure(let error):
            validationError = error.message
        }
    }

    @HTMLBuilder
    private func checkIcon(completed: Bool) -> some HTML {
        svg(
            .custom(name: "viewBox", value: "0 0 24 24"),
            .custom(name: "fill", value: "none"),
            .custom(name: "stroke", value: "currentColor"),
            .custom(name: "stroke-width", value: "2"),
            .custom(name: "stroke-linecap", value: "round"),
            .custom(name: "stroke-linejoin", value: "round"),
            .class(cn("h-4 w-4 shrink-0", completed ? "text-emerald-400" : "text-slate-600"))
        ) {
            Elementary.path(.custom(name: "d", value: "M20 6 9 17l-5-5"))
        }
    }
}
