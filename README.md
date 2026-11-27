# Elementary + SwiftWasm Frontend Template

Template khởi tạo dự án frontend sử dụng **Swift 6**, **Elementary / ElementaryUI**, **SwiftWasm** và **Tailwind CSS v4**, tối ưu cho cả làm việc **Solo** lẫn **Team** (clone về, chỉnh `.env`, `npm install` và code ngay).

## 1. Tech Stack

| Thành phần           | Công nghệ                                | Phiên bản                        |
| -------------------- | ---------------------------------------- | -------------------------------- |
| Ngôn ngữ             | Swift (Swift 6.4+)                       | `6.4` (`.swift-version`)         |
| UI & Reactivity      | Elementary + ElementaryUI                | `^0.9.0` / `^0.9.2`              |
| JS Interop           | JavaScriptKit                            | `^0.64.0`                        |
| Styling              | Tailwind CSS + `@tailwindcss/cli`        | `^4.3.5`                         |
| Formatter            | Prettier + `prettier-plugin-tailwindcss` | `^3.10.1` / `^0.8.1`             |
| Git Hooks            | Husky + lint-staged + Commitlint         | `^9.1.7` / `^17.6.2` / `^21.2.4` |
| Runtime / Build Tool | Node.js                                  | `26` (`.nvmrc`)                  |

## 2. Yêu cầu hệ thống

- **Swift / SwiftWasm Toolchain:** Khớp với `.swift-version` (`6.4`). Trên Windows cần cài đặt thêm Visual Studio C++ Build Tools (`link.exe`) hoặc sử dụng WSL/macOS/Linux để chạy `swift build` và biên dịch `wasm32-unknown-wasi` (khuyến nghị cài thêm `carton` nếu muốn hot-reload Wasm).
- **Node.js & npm:** Khớp với `.nvmrc` (`26`).
- **VS Code Extensions khuyến nghị** (đã khai báo trong `.vscode/extensions.json`):
  - _Swift_ (`swiftlang.swift-vscode`)
  - _Prettier - Code formatter_ (`esbenp.prettier-vscode`)
  - _Tailwind CSS IntelliSense_ (`bradlc.vscode-tailwindcss`)

## 3. Hướng dẫn Quick Start

```bash
git clone <repo-url>
cd elementary_template
cp .env.example .env
npm install
npm run dev
```

Mở trình duyệt tại `http://localhost:5000` (hoặc cổng `PORT` bạn cấu hình trong `.env`).

## 4. Biến môi trường (`.env`)

Mọi cấu hình cổng và URL đều điều khiển tập trung qua `.env`. Khi chạy `npm run dev`, `npm run build` hoặc `npm run type-check`, script `scripts/sync-env.mjs` sẽ tự động kiểm tra (fail-fast nếu thiếu/sai định dạng) và sinh file `Sources/App/Config/GeneratedEnv.swift`.

| Biến           | Mặc định                    | Mô tả                                                             |
| -------------- | --------------------------- | ----------------------------------------------------------------- |
| `PORT`         | `5000`                      | Cổng lắng nghe của dev server và preview server (`0.0.0.0:PORT`). |
| `APP_ENV`      | `development`               | Môi trường chạy (`development`, `staging`, `production`).         |
| `APP_URL`      | `http://localhost:5000`     | URL gốc của ứng dụng frontend.                                    |
| `API_BASE_URL` | `http://localhost:8000/api` | Base URL mặc định cho `HttpClient` khi gọi REST API.              |

## 5. Cấu trúc thư mục

```text
public/
├── assets/
│   └── .gitkeep                    # Chứa tailwind.css được biên dịch & tài nguyên tĩnh
├── favicon.svg
└── index.html                      # HTML shell nạp /assets/tailwind.css & Wasm entrypoint
scripts/
├── sync-env.mjs                    # Đọc .env & sinh Sources/App/Config/GeneratedEnv.swift
├── dev.mjs                         # Đọc PORT từ .env, build Tailwind & chạy dev/preview server
├── swift-build.mjs                 # Chạy swift build kiểm tra type Swift
└── lint.mjs                        # Chạy Prettier check & SwiftLint (nếu có)
Sources/
└── App/
    ├── Components/UI/              # UI primitives tái sử dụng toàn app (AppButton, AppInput, AppCard)
    ├── Config/                     # Typed AppEnv & GeneratedEnv.swift (gitignored)
    ├── Features/                   # Chia theo nghiệp vụ (mỗi thành viên phụ trách 1 folder)
    │   └── Example/
    │       ├── Api/                # Gọi API async qua HttpClient
    │       ├── Components/         # View nội bộ của feature
    │       ├── Schemas/            # Typed validation (ValidationError / Result)
    │       ├── Services/           # @Reactive state & business logic riêng
    │       └── Types/              # Structs Codable & Sendable DTOs
    ├── Layouts/                    # Khung layout chung (MainLayout.swift)
    ├── Lib/                        # HttpClient wrapper async/await qua JavaScriptKit
    ├── Pages/                      # Trang định tuyến mỏng (HomePage, NotFoundPage)
    ├── Router/                     # Định tuyến client-side typed (AppRoute)
    ├── Stores/                     # Global reactive store (AppStore)
    ├── Types/                      # Generic ApiResponse<T> & ApiError
    ├── Utils/                      # Helper cn(...) gộp class Tailwind
    ├── RootView.swift              # Root @View gắn MainLayout & AppRoute
    └── main.swift                  # Entry point mount Application lên #app
Styles/
└── global.css                      # @import "tailwindcss";
```

### Nguyên tắc phân chia code

- `Sources/App/Pages/`: Chỉ giữ thật mỏng để nối route với feature view. Không đặt logic nghiệp vụ hoặc gọi API trực tiếp ở đây.
- `Sources/App/Features/<Feature>/`: Toàn bộ API, schema validation, state (`@Reactive` / `@State`), và component đặc thù của từng nghiệp vụ.
- `Sources/App/Components/UI/`: Các component UI thuần, dùng lại ở nhiều feature (`AppButton`, `AppInput`, `AppCard`).
- `Sources/App/Stores/`: Trạng thái dùng chung xuyên suốt toàn ứng dụng (`AppStore`).

## 6. NPM Scripts & Quy ước Git Commit

### NPM Scripts

- `npm run dev`: Đồng bộ `.env`, chạy Tailwind CSS v4 `--watch` và khởi chạy dev server tại `PORT` trong `.env`.
- `npm run build`: Đồng bộ `.env`, biên dịch Tailwind CSS `--minify` và chạy `swift build`.
- `npm run preview`: Phục vụ thư mục `public/` ở chế độ preview trên `PORT` từ `.env`.
- `npm run type-check`: Đồng bộ `.env` và chạy `swift build` để kiểm tra type toàn bộ mã nguồn Swift.
- `npm run lint`: Kiểm tra format Prettier và chạy `swiftlint lint --strict` (nếu đã cài `swiftlint`).
- `npm run format`: Tự động format HTML, CSS, JSON, Markdown và `.mjs` bằng Prettier + `prettier-plugin-tailwindcss`.

### Quy ước Git Commit (Conventional Commits)

Commit message được kiểm tra tự động qua Husky + Commitlint (`commitlint.config.js`). Định dạng:

`<type>: <mô tả ngắn gọn>`

Các `type` hợp lệ: `feat`, `fix`, `chore`, `docs`, `refactor`, `style`, `test`, `build`, `ci`, `perf`, `revert`.
