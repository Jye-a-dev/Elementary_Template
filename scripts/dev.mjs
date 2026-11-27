import { spawn, spawnSync } from "node:child_process";
import fs from "node:fs";
import http from "node:http";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { syncGeneratedEnv } from "./sync-env.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, "..");
const publicDir = path.join(rootDir, "public");
const styleInput = path.join(rootDir, "Styles", "global.css");
const styleOutput = path.join(publicDir, "assets", "tailwind.css");

const MIME_TYPES = {
  ".html": "text/html; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".js": "application/javascript; charset=utf-8",
  ".mjs": "application/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".svg": "image/svg+xml",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".webp": "image/webp",
  ".ico": "image/x-icon",
  ".wasm": "application/wasm",
  ".txt": "text/plain; charset=utf-8",
};

function commandExists(cmd) {
  const checker = process.platform === "win32" ? "where" : "which";
  const result = spawnSync(checker, [cmd], { stdio: "ignore" });
  return result.status === 0;
}

function getTailwindCliBin() {
  const binName = process.platform === "win32" ? "tailwindcss.cmd" : "tailwindcss";
  const localBin = path.join(rootDir, "node_modules", ".bin", binName);
  if (fs.existsSync(localBin)) {
    return localBin;
  }
  return "npx";
}

function runTailwindOnce(minify = false) {
  const bin = getTailwindCliBin();
  const baseArgs = ["-i", styleInput, "-o", styleOutput];
  if (minify) {
    baseArgs.push("--minify");
  }
  const args = bin === "npx" ? ["@tailwindcss/cli", ...baseArgs] : baseArgs;
  const result = spawnSync(bin, args, {
    cwd: rootDir,
    stdio: "inherit",
    shell: process.platform === "win32",
  });
  if (result.status !== 0) {
    throw new Error(`Tailwind CSS build failed with exit code ${result.status ?? 1}`);
  }
}

function startTailwindWatch() {
  const bin = getTailwindCliBin();
  const baseArgs = ["-i", styleInput, "-o", styleOutput, "--watch"];
  const args = bin === "npx" ? ["@tailwindcss/cli", ...baseArgs] : baseArgs;
  return spawn(bin, args, {
    cwd: rootDir,
    stdio: "inherit",
    shell: process.platform === "win32",
  });
}

function startStaticServer(port) {
  const server = http.createServer((req, res) => {
    const requestUrl = new URL(req.url ?? "/", `http://127.0.0.1:${port}`);
    let pathname = decodeURIComponent(requestUrl.pathname);
    if (pathname === "/") {
      pathname = "/index.html";
    }

    const candidatePath = path.normalize(path.join(publicDir, pathname));
    if (!candidatePath.startsWith(publicDir)) {
      res.writeHead(403, { "Content-Type": "text/plain; charset=utf-8" });
      res.end("Forbidden");
      return;
    }

    let filePath = candidatePath;
    if (!fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
      filePath = path.join(publicDir, "index.html");
    }

    const ext = path.extname(filePath).toLowerCase();
    const contentType = MIME_TYPES[ext] ?? "application/octet-stream";

    fs.readFile(filePath, (err, data) => {
      if (err) {
        res.writeHead(500, { "Content-Type": "text/plain; charset=utf-8" });
        res.end("Internal Server Error");
        return;
      }
      res.writeHead(200, { "Content-Type": contentType });
      res.end(data);
    });
  });

  server.listen(port, "0.0.0.0", () => {
    console.log(
      `[dev] Server listening on http://0.0.0.0:${port} (local: http://localhost:${port})`
    );
  });

  return server;
}

const args = new Set(process.argv.slice(2));
const config = syncGeneratedEnv();

if (args.has("--preview")) {
  const server = startStaticServer(config.port);
  process.on("SIGINT", () => server.close(() => process.exit(0)));
  process.on("SIGTERM", () => server.close(() => process.exit(0)));
} else if (args.has("--build")) {
  runTailwindOnce(true);
  console.log("[build] Tailwind CSS minified to public/assets/tailwind.css");
} else {
  runTailwindOnce(false);
  const tailwindWatcher = startTailwindWatch();

  if (commandExists("carton")) {
    console.log(`[dev] Starting carton dev on 0.0.0.0:${config.port}`);
    const cartonProc = spawn(
      "carton",
      ["dev", "--host", "0.0.0.0", "--port", String(config.port)],
      {
        cwd: rootDir,
        stdio: "inherit",
        shell: process.platform === "win32",
      }
    );

    const cleanup = () => {
      tailwindWatcher.kill();
      cartonProc.kill();
      process.exit(0);
    };
    process.on("SIGINT", cleanup);
    process.on("SIGTERM", cleanup);
  } else {
    const server = startStaticServer(config.port);
    const cleanup = () => {
      tailwindWatcher.kill();
      server.close(() => process.exit(0));
    };
    process.on("SIGINT", cleanup);
    process.on("SIGTERM", cleanup);
  }
}
