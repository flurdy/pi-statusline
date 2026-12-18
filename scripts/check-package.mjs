import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readdirSync, readFileSync } from "node:fs";
import { dirname, posix, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const repositoryRoot = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const packageJson = JSON.parse(readFileSync(resolve(repositoryRoot, "package.json"), "utf8"));
const runtimeSources = readdirSync(repositoryRoot).filter((name) => name.endsWith(".ts") && !name.endsWith(".test.ts"));
const runtimeFiles = ["README.md", ...runtimeSources].sort();
const hostPackages = ["@earendil-works/pi-ai", "@earendil-works/pi-coding-agent", "@earendil-works/pi-tui"];

assert.ok(packageJson.keywords?.includes("pi-package"), "package is missing the pi-package discovery keyword");
assert.deepEqual(packageJson.pi, { extensions: ["./index.ts"] });
assert.deepEqual([...packageJson.files].sort(), runtimeFiles, "package files must list exactly the runtime sources and README");
assert.equal(packageJson.repository?.url, "git+https://github.com/flurdy/pi-statusline.git");
assert.equal(packageJson.dependencies, undefined, "runtime dependencies would bypass the host-supplied Pi packages");
assert.deepEqual(packageJson.peerDependencies, Object.fromEntries(hostPackages.map((name) => [name, "*"])));
const piVersions = new Set(hostPackages.map((name) => packageJson.devDependencies[name]));
assert.equal(piVersions.size, 1, "Pi development packages must share one pinned version");
assert.match([...piVersions][0], /^\d+\.\d+\.\d+$/, "Pi development packages must be pinned exactly");

const report = JSON.parse(execFileSync("npm", ["pack", "--dry-run", "--json", "--ignore-scripts"], {
	cwd: repositoryRoot,
	encoding: "utf8",
}));
assert.equal(report.length, 1, "expected one npm pack report");
const files = report[0].files.map((entry) => entry.path).sort();
assert.deepEqual(files, ["LICENSE", "package.json", ...runtimeFiles].sort(), "npm package contents differ from the exact allowlist");

for (const file of files.filter((path) => path.endsWith(".md"))) {
	const markdown = readFileSync(resolve(repositoryRoot, file), "utf8");
	for (const [, link] of markdown.matchAll(/\]\(([^)]+)\)/g)) {
		if (/^[a-z][a-z0-9+.-]*:|^#/i.test(link)) continue;
		const target = posix.join(posix.dirname(file), link.split("#")[0]);
		assert.ok(files.includes(target), `${file} links to unpackaged file ${target}`);
	}
}

console.log(`Package allowlist and documentation links verified (${files.length} files).`);
