import Elementary
import ElementaryUI

@View
struct HomePage {
    var body: some View {
        div(.class("flex flex-col gap-8")) {
            section(.class("flex flex-col gap-2")) {
                h1(.class("text-3xl font-bold tracking-tight text-white")) {
                    "Elementary + SwiftWasm Starter"
                }
                p(.class("max-w-2xl text-sm text-slate-400")) {
                    "Feature-based Swift 6 frontend architecture with reactive @State, Codable validation, and Tailwind CSS v4."
                }
            }

            ExampleCard()
        }
    }
}
