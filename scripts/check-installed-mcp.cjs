"use strict";

// Only the disposable job may invoke a registered protocol or contact a desktop app.
const assert = require("node:assert/strict");
const { execFileSync } = require("node:child_process");
const { setTimeout: delay } = require("node:timers/promises");
const { Client } = require("@modelcontextprotocol/sdk/client/index.js");
const {
  StreamableHTTPClientTransport,
} = require("@modelcontextprotocol/sdk/client/streamableHttp.js");

async function checkInstalledApp() {
  const env = process.env;
  assert.equal(process.platform, "win32");
  assert.equal(env.GITHUB_ACTIONS, "true");
  assert.equal(env.GITHUB_REPOSITORY, "SanHsien/voxavatar");
  assert.equal(env.GITHUB_REF, "refs/heads/main");
  assert.equal(env.GITHUB_EVENT_NAME, "workflow_dispatch");
  assert.equal(env.VOX_SMOKE_RUNNER, "github-hosted");

  const mode = process.argv[2];
  const upgrading = mode === "--verify-upgrade";
  if (mode) {
    const { seedProfile, verifyProfile } = require("./windows-upgrade-profile.cjs");
    const profile = require("node:path").join(env.APPDATA, "VoxAvatar");
    if (mode === "--seed-upgrade") {
      seedProfile(profile);
      return;
    }
    assert.ok(upgrading || mode === "--verify-retained", "Unknown profile check");
    verifyProfile(profile);
    if (!upgrading) return;
  }

  const client = new Client({ name: "voxavatar-ci", version: "1.0.0" });
  const transport = new StreamableHTTPClientTransport(
    new URL("http://127.0.0.1:47831/mcp"),
  );
  async function call(name) {
    const result = await client.callTool({ name, arguments: {} });
    assert.ok(!result.isError, name);
    return JSON.parse(result.content[0].text);
  }
  try {
    await client.connect(transport);
    const { tools } = await client.listTools();
    assert.deepEqual(
      tools.map((tool) => tool.name).sort(),
      [
        "control_window",
        "get_status",
        "list_animations",
        "play_animation",
        "set_character_state",
        "show_message",
      ],
    );
    const catalog = await call("list_animations");
    assert.equal(catalog.count, catalog.animations.length);
    assert.ok(catalog.count > 0);
    const status = await call("get_status");
    assert.equal(status.modelConfigured, true);
    assert.equal(status.mcp_show_message_enabled, false);
    assert.equal(status.windowVisible, false);
    console.log("PASS installed MCP with six tools, configured model and", catalog.count, "actions");
    if (upgrading) {
      require("./windows-upgrade-profile.cjs").verifyCatalog(catalog.animations);
      console.log("PASS installed MCP exposes one playable upgrade-check action");
      return;
    }
    for (const [action, expected] of [["show", true], ["hide", false], ["toggle", true]]) {
      execFileSync("pwsh.exe", [
        "-NoProfile",
        "-NonInteractive",
        "-Command",
        "Start-Process -WindowStyle Hidden -FilePath 'voxavatar://" + action + "' -ErrorAction Stop",
      ], { windowsHide: true, timeout: 15000 });
      const deadline = Date.now() + 15000;
      while ((await call("get_status")).windowVisible !== expected) {
        assert.ok(Date.now() < deadline, "Timed out changing window visibility via " + action);
        await delay(250);
      }
      console.log("PASS protocol", action, "windowVisible", expected);
    }
  } finally {
    await client.close();
  }
}

checkInstalledApp().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
