# AGENTS.md

Architectural and coding conventions for `elementary_template` (Swift 6 + ElementaryUI + SwiftWasm + Tailwind CSS v4).

## Architecture & Module Boundaries

- Keep `Sources/App/main.swift`, `Sources/App/RootView.swift`, and `Sources/App/Pages/` thin: only app mounting, route switching, and top-level feature composition.
- Place all domain logic inside `Sources/App/Features/<FeatureName>/` split into `Api/`, `Components/`, `Schemas/`, `Services/`, and `Types/`.
- Place shared UI primitives in `Sources/App/Components/UI/`, shared global reactive stores in `Sources/App/Stores/`, and typed HTTP helpers in `Sources/App/Lib/`.

## ElementaryUI & Swift 6 Rules

- Build all UI declaratively with `@View` structs (`ElementaryUI`), `@HTMLBuilder` (`Elementary`), and fine-grained `@State` / `@Reactive` state.
- **Strictly forbidden:** imperative DOM manipulation via `JSObject.global.document` inside components, or dumping UI trees into `main.swift`.
- **Strictly forbidden:** force unwraps (`!`) and force casts (`as!`). Handle optionals safely with `guard let` / `if let`.
- Use `Codable` (`Decodable` / `Encodable`) with `Sendable` DTOs and typed validation (`ValidationError` / `Result`) in `Schemas/` for all inputs and API responses.
- Perform async network calls via `HttpClient` (`async/await` + `JavaScriptKit` `JSPromise`).

## Styling, Env & Git Workflow

- Use Tailwind CSS v4 via `Styles/global.css` (`@import "tailwindcss";`) compiled to `public/assets/tailwind.css`. Never create `tailwind.config.js`. Use `cn(...)` in `Sources/App/Utils/Cn.swift` to merge classes.
- Never hardcode `PORT` or API URLs. Configure `.env` and regenerate `Sources/App/Config/GeneratedEnv.swift` via `node scripts/sync-env.mjs`.
- Follow Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`, `refactor:`, `style:`, `test:`).
