"use strict";

const assert = require("node:assert/strict");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const test = require("node:test");
const { seedProfile, verifyProfile, verifyCatalog } = require("./windows-upgrade-profile.cjs");

function emptyProfile(t) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "vox-upgrade-"));
  t.after(() => fs.rmSync(dir, { recursive: true, force: true }));
  return dir;
}

test("upgrade fixture survives reopening and refuses to replace a profile", (t) => {
  const dir = emptyProfile(t);
  seedProfile(dir);
  verifyProfile(dir);
  assert.throws(() => seedProfile(dir), /empty/);
  verifyProfile(dir);
});

test("a settings reset or changed clip fails the installed upgrade check", (t) => {
  const dir = emptyProfile(t);
  seedProfile(dir);
  const settings = path.join(dir, "settings.json");
  const original = fs.readFileSync(settings);
  const data = JSON.parse(original);
  data.character_size = 1;
  fs.writeFileSync(settings, JSON.stringify(data));
  assert.throws(() => verifyProfile(dir), /character size/);
  fs.writeFileSync(settings, original);
  const animations = path.join(dir, "assets", "animations");
  const file = fs.readdirSync(animations).find((name) => name.endsWith(".vrma"));
  assert.ok(file);
  fs.writeFileSync(path.join(animations, file), "incomplete");
  assert.throws(() => verifyProfile(dir), /clip/);
});

test("a built-in catalog alone cannot pass the upgrade check", () => {
  const entry = { animation_name: "upgrade-check" };
  assert.throws(() => verifyCatalog([{ animation_name: "idle" }]), /upgrade-check/);
  assert.throws(() => verifyCatalog([entry, entry]), /upgrade-check/);
  verifyCatalog([entry]);
});
