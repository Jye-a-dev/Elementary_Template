import { spawnSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, "..");

function findSwiftExecutable() {
  const pathCheck = spawnSync(process.platform === "win32" ? "where" : "which", ["swift"], {
    encoding: "utf8",
  });
  if (pathCheck.status === 0 && pathCheck.stdout.trim()) {
    return pathCheck.stdout.trim().split(/\r?\n/)[0];
  }

  if (process.platform === "win32") {
    const localAppData = process.env.LOCALAPPDATA;
    if (localAppData) {
      const toolchainsDir = path.join(localAppData, "Programs", "Swift", "Toolchains");
      if (fs.existsSync(toolchainsDir)) {
        const entries = fs.readdirSync(toolchainsDir).sort().reverse();
        for (const entry of entries) {
          const candidate = path.join(toolchainsDir, entry, "usr", "bin", "swift.exe");
          if (fs.existsSync(candidate)) {
            return candidate;
          }
        }
      }
    }
  }

  return null;
}

const swiftBin = findSwiftExecutable();
if (!swiftBin) {
  console.error("[swift-build] Swift toolchain not found on PATH.");
  process.exit(1);
}

const result = spawnSync(swiftBin, ["build"], {
  cwd: rootDir,
  stdio: "inherit",
});

process.exit(result.status ?? 1);
