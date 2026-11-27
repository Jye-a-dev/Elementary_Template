import { spawnSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, "..");

function commandExists(cmd) {
  const checker = process.platform === "win32" ? "where" : "which";
  const result = spawnSync(checker, [cmd], { stdio: "ignore" });
  return result.status === 0;
}

const prettierBin = path.join(
  rootDir,
  "node_modules",
  ".bin",
  process.platform === "win32" ? "prettier.cmd" : "prettier"
);

const prettierArgs = ["--check", "**/*.{html,css,json,md,mjs}"];
const prettierResult = spawnSync(
  fs.existsSync(prettierBin) ? prettierBin : "npx",
  fs.existsSync(prettierBin) ? prettierArgs : ["prettier", ...prettierArgs],
  {
    cwd: rootDir,
    stdio: "inherit",
    shell: process.platform === "win32",
  }
);

if (prettierResult.status !== 0) {
  process.exit(prettierResult.status ?? 1);
}

if (commandExists("swiftlint")) {
  const swiftlintResult = spawnSync("swiftlint", ["lint", "--strict"], {
    cwd: rootDir,
    stdio: "inherit",
    shell: process.platform === "win32",
  });
  if (swiftlintResult.status !== 0) {
    process.exit(swiftlintResult.status ?? 1);
  }
} else {
  console.log("[lint] swiftlint not found on PATH, skipping SwiftLint check.");
}
