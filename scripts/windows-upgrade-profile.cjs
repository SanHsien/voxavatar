"use strict";

// Synthetic user data in a disposable profile, using only bundled assets.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { createHash } = require("node:crypto");
const { createSettingsStore } = require("../electron/settings-store.cjs");

const assets = path.join(__dirname, "..", "public", "assets");
const modelPath = path.join(assets, "models", "AvatarSample_C.vrm");
const clipPath = path.join(assets, "animations", "drink-water.vrma");
const actionName = "upgrade-check";

function seedProfile(userDataPath) {
  assert.equal(fs.readdirSync(userDataPath).length, 0, "Expected an empty test profile");
  const store = createSettingsStore({ userDataPath });
  const imported = store.importModel({ filePath: modelPath, model_name: "Upgrade fixture" });
  const model = imported.models.find((item) => item.origin === "user");
  store.setDefaultModel(model.id);
  store.setCharacterSize(1.25);
  const snapshot = store.createAnimation({
    animation_name: actionName,
    animation_description: "Test an installed upgrade.",
    animation_trigger_scenario: "Only for the upgrade check.",
  });
  const action = snapshot.animations.find((item) => item.animation_name === actionName);
  store.addAnimationClips(action.id, [clipPath]);
}

function digest(file) {
  return createHash("sha256").update(fs.readFileSync(file)).digest("hex");
}

function verifyProfile(userDataPath) {
  const store = createSettingsStore({ userDataPath });
  const snapshot = store.getSnapshot();
  assert.equal(snapshot.character_size, 1.25, "Lost custom character size");
  const model = snapshot.models.find((item) => item.id === snapshot.default_model_id);
  assert.equal(model?.origin, "user", "Lost the imported default model");
  assert.equal(model.model_name, "Upgrade fixture");
  assert.equal(digest(store.resolveAssetRequest(model.asset_url)), digest(modelPath), "Changed model");
  const action = snapshot.animations.find((item) => item.animation_name === actionName);
  assert.equal(action?.asset_urls.length, 1, "Lost the imported clip");
  const file = store.resolveAssetRequest(action.asset_urls[0]);
  assert.equal(digest(file), digest(clipPath), "Changed clip");
}

function verifyCatalog(animations) {
  const matching = animations.filter((item) => item.animation_name === actionName);
  assert.equal(matching.length, 1, "Expected a single playable upgrade-check action");
}

module.exports = { seedProfile, verifyProfile, verifyCatalog };
