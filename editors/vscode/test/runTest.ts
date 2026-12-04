// Runs the integration tests in a downloaded copy of VS Code, against the
// icon95 of this checkout (its bin/icon95: run ../../build.sh first) and a
// temporary copy of the fixture project.
//
// VSCODE_TEST_VERSION picks the version of VS Code (default: the latest
// stable, which needs the network), and VSCODE_TEST_CACHE the directory
// it is downloaded to (default: .vscode-test), so that a copy already
// there is used without the network.
import * as fs from "fs";
import * as os from "os";
import * as path from "path";
import { runTests } from "@vscode/test-electron";

async function main(): Promise<void> {
  const ext = path.resolve(__dirname, "..", "..");
  const root = path.resolve(ext, "..", "..");
  const icon95 = path.join(root, "bin", "icon95");
  if (!fs.existsSync(icon95)) throw new Error(`no ${icon95}: run ${root}/build.sh first`);

  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "icon95-vscode-"));
  const workspace = path.join(tmp, "project");
  fs.cpSync(path.join(ext, "test", "fixtures", "project"), workspace, { recursive: true });
  fs.mkdirSync(path.join(workspace, ".vscode"));
  fs.writeFileSync(
    path.join(workspace, ".vscode", "settings.json"),
    JSON.stringify({ "icon95.path": icon95 }, null, 2),
  );
  await runTests({
    version: process.env.VSCODE_TEST_VERSION || undefined,
    cachePath: process.env.VSCODE_TEST_CACHE || undefined,
    extensionDevelopmentPath: ext,
    extensionTestsPath: path.join(__dirname, "suite", "index.js"),
    launchArgs: [workspace, "--disable-extensions", "--skip-welcome", "--skip-release-notes"],
  });
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
