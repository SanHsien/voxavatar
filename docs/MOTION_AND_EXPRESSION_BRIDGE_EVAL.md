# 外部動作解算與分層表情橋接評估（`mov2rig` 純 MIT 核心邊界 × Live2D 拆層參考）

- **評估日期**：`2026-12-27`
- **目標專案**：`SanHsien/voxavatar`（Windows 本機 VRM 桌面角色，支援音量口型／動作與 MCP 控制）
- **結論**：**可在嚴格授權隔離下借鏡 `dextune/mov2rig` 的純 `MIT` 核心輸出（`.bvh` 與骨架對應規格）作為未來 VRM Animation（`.vrma`）動作管線候選；嚴禁引用或複製其 `GPL-3.0-or-later` Blender adapter（`scripts/retarget.py`）或 `CC BY-SA` 示範影片素材。** 本文件僅為設計與授權邊界評估，不引入任何 GPL 程式碼，待實機 Electron 45 驗收完成後再決定是否立項實作。

---

## 1. `dextune/mov2rig`（HEAD `281a6af`）授權邊界一手查證

透過 GitHub API 直接核對 `dextune/mov2rig@281a6af68d2d57ccc6634e59f1d495ce6e43113b` 的 `LICENSE`、`LICENSES/GPL-3.0-or-later.txt`、`THIRD_PARTY_NOTICES.md` 與 `tests/test_licensing.py`：

| 範圍 | 實際檔案 | 授權條款 | `voxavatar` 可否直接引用 |
| --- | --- | --- | :---: |
| **純核心解算與 BVH 輸出** | `scripts/detect.py`、`capture.py`、`solve.py`、`bvh.py`、`motion.py`、`rigmap.py`、`constraints.py`、`quality.py`、`performance.py`、`gestures.py`、`delivery.py` | **`MIT`**（上游 `tests/test_licensing.py` 以 AST 測試強制驗證上述檔案零 `bpy`／`bmesh`／`mathutils`／`bpy_extras` 匯入） | **可作為 MIT 參考／離線前處理候選**（須保留 MIT 版權聲明） |
| **Blender Retarget Adapter** | **`scripts/retarget.py`**（含 `SPDX-License-Identifier: GPL-3.0-or-later`） | **`GPL-3.0-or-later`** | **嚴禁引用、複製或匯入** |
| **MediaPipe 姿態模型權重** | `mediapipe==0.10.21` wheel 內 `pose_detection.tflite`、`pose_landmark_full.tflite` | Apache-2.0（上游註記發布前須獨立核對 model card 條款） | 僅作為使用者端選用離線前處理依賴，不打包進 `voxavatar` 安裝檔 |
| **示範舞蹈影片素材** | `examples/dance-clips/*`、`examples/hiphop-dance/*` | `CC BY 3.0`／`CC BY-SA 3.0`／`CC BY-SA 4.0` | **不複製、不納入** |

---

## 2. 純 MIT 動作格式 → VRM / VRMA 對應可行性

對照本專案 [`VRM_VRMA_COMPATIBILITY.md`](VRM_VRMA_COMPATIBILITY.md) 與 [`CHARACTER_BEHAVIOR.md`](CHARACTER_BEHAVIOR.md)：

```text
[參考動作影片（使用者本機）]
        │
        ▼ (獨立 MIT 前處理管線：detect -> capture -> solve -> bvh.py，完全不經 scripts/retarget.py)
   標準 .bvh 骨架動作檔（MIT 輸出）
        │
        ▼ (純 MIT/TypeScript 轉換器：BVH 關節名 -> VRM 1.0 Humanoid Bone Mapping)
   .vrma（VRM Animation） ──▶ voxavatar 既有的動作播放與 MCP 觸發介面
```

- **為什麼選 `.bvh → .vrma` 而非 Blender adapter**：
  1. **零 GPL 傳染風險**：完全避開 `scripts/retarget.py` 與 Blender runtime，維持 `voxavatar` 潔淨授權邊界。
  2. **零額外重型本機依賴**：使用者不需安裝 Blender，轉換後的 `.vrma` 可直接走 `voxavatar` 現有渲染與 MCP 動作切換接口。
- **需留意之工程限制**：MediaPipe 單目 2D/3D 姿態估計在手腕旋轉與遮擋處易抖動，若日後實作轉換器，需沿用 `constraints.py`／低通濾波思路做關節角度夾限與腳步防滑，再輸出 `.vrma`。

---

## 3. 分層表情與口型驅動借鏡（對照 Live2D 拆圖層案例）

參考 `ai-inbox` 評估之分層角色互動案例（`2026-12-18-cfw2214-muse-nano-banana-live2d-chatroom-eval`）：
- **可借鏡之處**：將「常駐呼吸／眨眼（idle layer）」「音訊音量／音素口型（lip-sync layer）」「事件觸發情緒表情（expression layer）」三層權重解耦，避免語音播報或 MCP 狀態切換時打斷待機呼吸與眨眼循環。
- **對 `voxavatar` 的意義**：目前 `voxavatar` 已具備應用程式音量同步口型與 MCP 控制；若未來新增自訂動作（`.vrma`）與表情預設，應維持「口型 blendshape 獨立於肢體動作軌」的層級分離，確保說話同時播放動作不會鎖死嘴型。

---

## 4. 下一步觸發條件

1. **現階段不立項寫碼**：先完成 `ROADMAP.md` 既有之 Electron 45 打包版 Windows 實機驗收。
2. **觸發條件**：當維護者實際需要把自訂參考影片轉成 `voxavatar` 的 `.vrma` 動作包時，再於獨立分支建立純 MIT 的 BVH → VRMA 轉換工具，並加入類似上游 `test_licensing.py` 的授權邊界自動化測試，確保零 GPL 依賴混入。

## 出處與致謝

- 動作解算與授權分離測試思路參考 [`dextune/mov2rig`](https://github.com/dextune/mov2rig)（MIT 核心／`scripts/retarget.py` GPL-3.0-or-later，本專案嚴格排除 GPL 檔案）。
- 分層表情與音訊口型解耦思路參考社群 Live2D 互動案例評估紀錄。
