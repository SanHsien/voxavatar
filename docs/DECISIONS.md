# VoxAvatar 現行決策

最後修訂：2026-12-31

本檔只保留仍影響實作的取捨，不重述版本歷史、操作步驟或路線圖。歷史見 [`CHANGELOG.md`](../CHANGELOG.md)，未來工作與現況見 [`ROADMAP.md`](../ROADMAP.md)，具體發行流程見 [`RELEASING.md`](RELEASING.md)。

## 2026-12-30 Windows 打包依賴與實機驗收範圍

**安裝版自動驗收。** 2026-12-30 在 `5c068f1ecf` 新增限手動觸發的 Windows 驗收。[GitHub 託管的 Windows 主機](https://github.com/SanHsien/voxavatar/actions/runs/52676123931/job/163018737372) 從該提交另行建置未簽署的 x64 安裝檔，SHA-256 為 `78c2b9d889237609cb2150f6b900f0c9380d1a61219380b34cbe80eb94ccefe5`。下列項目通過。

- 靜默安裝後比對程式檔、登錄與 loopback 行程歸屬，檢查健康狀態、6 個 MCP 工具、模型和 12 個動作。實際呼叫 `show`、`hide`、`toggle`，逐次讀回視窗狀態。
- 同版本在程式關閉與執行時均可覆裝，執行中可移除。另驗含空格的安裝路徑。移除後確認目錄、捷徑與移除登錄已清除，測試用資料保留，其他程式接手的協定登錄也保留。

**正式 v1.0.7 升級。** 2026-12-30 的 `2971092f16` 新增選用的[實際覆裝驗收](https://github.com/SanHsien/voxavatar/actions/runs/52763664939/job/163310517953)。正式版和候選檔的產品版本都是 1.0.7，鎖檔中的 Electron 版本分別為 44.5.1 與 45.8.2。驗收必須同時證明程式已替換、資料可持續使用。

- 安裝前核對[舊版發行紀錄](release-evidence/v1.0.7/windows-smoke.md)的大小與 SHA-256。候選安裝檔由同一台拋棄式 Windows 主機另行建置，SHA-256 為 `de05922345e4ef5d542abd68c436c28c1caf955ac33bd4f7212da2b3240605b8`。
- 以內建樣本建立一份合成設定。正式版執行中靜默覆裝後，`VoxAvatar.exe` 和 `resources/app.asar` 的雜湊都已改變，兩者與原生 helper 逐檔符合候選建置。通訊協定和本機服務檢查通過。
- 升級前後各有 6 個 MCP 工具和 13 個可用動作，`upgrade-check` 各出現一次。實際啟動新版及一般移除後，預設角色仍指向匯入模型，大小保留 1.25，兩份匯入檔均與樣本逐位元相符。

這次驗收涵蓋從正式版升級至同產品版本號的候選檔。互動安裝、實體滑鼠、音訊、DPI 與 SmartScreen 仍由[發行驗收](RELEASING.md)處理。這次未上傳安裝檔，未動用維護者電腦的安裝或個人設定。

**本機候選檔來自 `cb546b2281`。** GitHub 的 [tar 公告](https://github.com/advisories/GHSA-q375-c72j-q2hj) 與 [minimatch 公告](https://github.com/advisories/GHSA-p9q2-3w37-w9wr) 涵蓋上一份鎖檔的四筆版本，當時 `npm audit` 沒有列出這兩項。覆核時需同時比對 Dependabot。保留現有版本範圍，只更新 `tar` 8.1.12 至 8.2.3，並將 ESLint 與 TypeScript 工具使用的三個 `minimatch` 11.0.10 或 11.0.13 對齊已有的 11.0.27。沒有改動 Electron、應用程式版本或安裝設定。

乾淨安裝後，14 項安裝與發行相關測試通過。完整檢查另跑 412 項 Node、161 項 renderer 測試，全部通過。發行資產、原生 helper 自測及 Windows x64 NSIS 建置均成功。未簽署候選檔共 191,439,192 bytes，SHA-256 為 `b8fcd46c12f7467c0d44bcb31d99a73b648724f2e6edee031e8b3a469ef35d0e`。75 個檔案與建置輸出逐檔相符，更新清單的 SHA-512 和 9,163 個分塊摘要也均相符。未執行安裝、更新或對外發行。

### 同日第一份候選檔的比對基準

`23605b998a` 延續既有 `tar: ^8.0.2` 覆寫。用鎖檔原本的 8.1.5 跑 `npm audit` 時，7 筆結果都在打包工具的同一條依賴鏈。只更新 `node_modules/tar` 的版本、下載位置與完整性值到 8.1.12，保留 Electron 45.8.2 和 electron-builder 26.18.1。新鎖檔乾淨安裝後，`npm audit` 回報 0 筆。

`npm run check` 通過 412 項 Node 與 161 項 renderer 測試，另通過 `npm run assets:release`、原生 helper 自測與 `npm run dist:windows`。本機 x64 NSIS 候選檔 `VoxAvatar-1.0.7-windows-x64-setup.exe` 共 191,439,192 bytes，SHA-256 為 `44cdbd36373703fda98b91994a8f089b51637a36e8a0f035ab8639655bfb2951`。PE 檢查工具和 PowerShell 都回報 `NotSigned`。

同日補驗 `23605b998a` 的本機候選檔。使用 7-Zip 唯讀取出安裝檔中的 `app-64.7z`，逐檔核對 `release/win-unpacked` 的相對路徑、大小及 SHA-256。共 75 個檔案、486,186,681 bytes，無差異、遺漏或額外檔案，涵蓋主程式、`app.asar` 及音訊 helper。另核對 `latest.yml` 的兩處 SHA-512 與檔案大小，逐段比對 `.blockmap` 的 9,163 個 BLAKE2b 摘要，剛好涵蓋完整安裝檔。全程未執行安裝程式，這項驗證不涵蓋程式簽章或安裝後的桌面操作。

這是本機驗收用的未簽署建置，與已發行的 v1.0.7 是不同檔案。未安裝、未上傳。正式發版時仍要對當次產物依 [Windows 實機驗收](RELEASING.md) 確認安裝與升級、系統匣、桌面互動、音效和移除流程。

## 2026-12-31 Windows CI 依賴稽核

[Windows 工作紀錄](https://github.com/SanHsien/voxavatar/actions/runs/52941585347)在 `487d8eadea` 回報 [GHSA-2xrw-5p2q-h55j](https://github.com/advisories/GHSA-2xrw-5p2q-h55j)。只更新鎖檔中 `js-yaml` 的版本、來源和完整性雜湊，從 4.3.2 升至 4.3.3。清空本次工作目錄的套件後依鎖檔安裝，確認實際安裝版本，再執行 `npm run check`。Node 測試 418 項、介面測試 161 項及建置均通過，依賴稽核為 0 項。

## 2026-12-31 Windows 相依套件更新（#11）

這次在既有版本範圍內更新 `@pixiv/three-vrm` 與 `@pixiv/three-vrm-animation` 至 3.7.0、Electron 至 45.8.3、globals 至 17.15.1、typescript-eslint 至 8.79.0、Vite 至 8.4.6。Electron 安裝腳本與 45.8.2 相同，`allowScripts` 只允許目前鎖定的版本。全新安裝後檢查相依版本，保留已有審查理由的延後項目。`electron-builder` 已比 `latest` 標籤新，維持 26.18.1。

本機已建置未簽署的 x64 候選檔，未安裝、未發行。下方驗收記錄只涵蓋當次建置。

## 2026-12-31 Windows 安裝精靈測試

2026-12-31，`3a0dd2aeed` 的[安裝精靈驗收](https://github.com/SanHsien/voxavatar/actions/runs/52947792239/job/163929618676)在 GitHub 隔離的 Windows 主機通過。Electron 45.8.2 的候選檔透過原生按鈕依序完成 `Next`、`Install`、`Finish`。安裝檔案、通訊協定和移除登錄均相符，啟動後通過本機健康檢查。移除後仍保有測試資料，測試用通訊協定已還原。

[首次隔離驗收](https://github.com/SanHsien/voxavatar/actions/runs/52943138043)在 `dcde360813` 通過安裝包與靜默安裝檢查，讀取精靈按鈕前因 `AutomationElement.TrueCondition` 不存在而停止。Windows 回歸測試重現同一錯誤，改用 `Condition.TrueCondition` 後通過。測試以反射核對腳本使用的 UI Automation 成員，不啟動安裝程式。

[第二次驗收](https://github.com/SanHsien/voxavatar/actions/runs/52944510850)在 `7f1901d593` 完成靜默測試，120 秒內沒有辨認到可點擊的按鈕。改依 [electron-builder 的 NSIS 範本](https://github.com/electron-userland/electron-builder/blob/master/packages/app-builder-lib/templates/nsis/multiUserUi.nsh)（MIT，感謝原作者）的控制項編號 1 定位按鈕。自行以 [GetDlgItem](https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-getdlgitem) 查詢控制項，逐次核對視窗類別、程序、可見與啟用狀態、文字和授權頁，再透過 UI Automation 操作。

[第三次驗收](https://github.com/SanHsien/voxavatar/actions/runs/52946302201)在 `6c6e711753` 辨認到原生對話框，跨介面核對按鈕時停止，未點擊。改由同一 Win32 控制代碼完成定位與 [BM_CLICK](https://learn.microsoft.com/en-us/windows/win32/controls/bm-click) 操作。執行前再次確認對話框與按鈕屬於安裝程序、文字相符、控制項可見且啟用。UI Automation 仍負責檢查授權頁。

- 在 GitHub 提供的全新 Windows 主機上，手動選擇 `interactive_installer=true` 才會執行。它與從 v1.0.7 升級的測試互斥。
- 沿用靜默安裝測試，核對其保留的另一個通訊協定命令。再用同一份候選檔啟動安裝精靈，限定本次程序，拒絕代為接受授權條款。移除後還原測試命令。
- 離線檢查涵蓋啟動參數、工作流程和程序清單為空的情況。Windows 主機實跑結果另記，實體滑鼠、DPI、音訊和 SmartScreen 仍按發行清單驗收。

## 2026-12-28：three r187 未經桌面實測就進了 main，補上攔截

`three` 0.187.0 因為沒有在 Windows 桌面實跑過而記為延後，但延後清單只影響新鮮度報告，擋不住 Dependabot。2026-11-16 的 #66 整組升級檢查全綠，就把它帶進 main。

**決定**：保留 0.187.0，不直接退版：CI 與單元測試到現在都通過，已發布的 v1.0.7 也不含它。下一次發版前必須做桌面實測，不過就退回 0.186.1（見 `ROADMAP.md`）。`dependabot.yml` 加上 `three`、`@types/three` 0.188 以上不提升級。

**沒有驗證**：r187 在實機上的 VRM 載入、動作播放、口型與顏色。

**同時整理**：移除已完成的 `electron`、`jsdom` 延後紀錄，其餘對到目前版本。

## 2026-11-15：Electron 升到 45.2.3，冷卻期滿的四個開發依賴一併升級（Dependabot #63）

**決定**：`electron` 45.2.1→45.2.3、`concurrently` 10.0.6→10.0.7、`globals` 17.13.0→17.14.0、`vite` 8.3.5→8.3.6、`vitest` 5.0.5→5.1.0，`allowScripts` 的 `electron@` 鍵同步改為 `45.2.3`。五者的發布時間都已滿 7 天。#63 同一組裡的 `three`／`@types/three` 0.187.0 不升：延後理由不是冷卻，而是 r187 尚未在 Windows 桌面實跑（見 `.github/dependency-deferrals.json` 與 `ROADMAP.md`）。

**Electron 安裝腳本的查核**（`allowScripts` 的鍵只釘版本，不釘內容，所以每次改鍵前人工比對）：以 `npm pack` 取得 45.2.1 與 45.2.3 的 tarball，只讀不執行。

- tarball 的 sha512 與 registry 的 `dist.integrity`、lockfile 的 `integrity` 一致（`sha512-Vurzu5UO…nGDhyw==`）。
- `install.js` 兩版逐位元相同（SHA-256 `3b9e0c3c9070edbdb732dc05ed23c6f1c6b7a404bd623033a2f0b71052534e93`）：經 `@electron/get` 下載、以套件內 `checksums.json` 驗證，再用 `@electron-internal/extract-zip` 解壓；沒有 `extract-zip`。
- `dependencies` 兩版相同（`@electron-internal/extract-zip ^1.0.1`、`@electron/get ^5.0.0`、`@types/node ^24.9.0`），套件本身沒有 `scripts`。lockfile 的解壓套件仍是 `@electron-internal/extract-zip` 1.0.5，沒有 `node_modules/extract-zip`。
- 兩版 tarball 的差異只有 `package.json` 的版本號、`checksums.json` 的各平台雜湊，以及 `electron.d.ts`（標頭版本與 11 處 `@experimental` 註記移除）。

**傳遞依賴**：以 `npm install --before=2026-11-07T21:00:00Z` 解析，連帶變動的 `rolldown` 1.2.16、`@oxc-project/types` 0.156.0、`postcss` 8.5.32、`magic-string` 1.4.5、`@vitest/mocker`／`@vitest/spy` 5.1.0 也都滿 7 天。

**仍在冷卻**：`electron` 45.3.2（到 2026-11-20T13:26:20Z）與 `vite` 8.3.8（到 2026-11-18T02:49:46Z）記在 deferrals；`concurrently`、`globals`、`vitest` 三筆已安裝，自 deferrals 移除。

**未驗**：本輪只跑自動化閘門（Node 24 的 `npm ci`、`npm run check`、`native:build`、`native:test`）。Electron 45.2.3 的打包安裝版桌面驗收仍依發行流程在下次 Release 前另做。

## 2026-11-14：NSIS 只移除本次安裝持有的 URL Protocol

**決定**：由 `package.json` 的 `build.nsis.include` 載入 `build/installer.nsh`。
`customUnInstall` 只讀取 HKCU 的 `Software\Classes\voxavatar\shell\open\command`；
完整 command 等於帶引號的 `$INSTDIR\${APP_EXECUTABLE_FILENAME}` 與 `"%1"` 時，
才刪除該使用者的 `voxavatar` 鍵。其他位置、程式或參數格式的註冊一律保留。
不操作 HKLM／HKCR，也不刪除 userData。

升級時以 electron-builder 的 `${isUpdated}` 略過移除，保留原註冊，避免升級中或回復舊檔時失去關聯；
`customInstall` 在檔案安裝完成後寫入新位置的 URL Protocol 與 command，
因此靜默升級或未勾選安裝完成後啟動 app，仍有註冊。打包版 app 每次啟動也會呼叫
`app.setAsDefaultProtocolClient`。若日後改動 protocol 名稱、啟動參數或安裝範圍，須一併調整這兩個 macro。

## 2026-11-14：Hono 安全修補與 minimatch 延後條件

**決定**：只將 lockfile 的傳遞依賴 `hono` 從 4.13.13 升到最早修補版 4.13.16。
`@modelcontextprotocol/sdk` 的 `^4.11.4` 與 `@hono/node-server` 的 peer 範圍均允許此版本，
不新增直接依賴或 override，也不升級無關套件。安全修補不受七天發布冷卻限制。

此版本處理以下五筆公告：

- [GHSA-4m76-xfj5-7975](https://github.com/advisories/GHSA-4m76-xfj5-7975)：掛載路徑可能繞過子路徑的中介處理。
- [GHSA-h7mg-cq63-vhpq](https://github.com/advisories/GHSA-h7mg-cq63-vhpq)：RegExpRouter 在特定路由或編碼換行路徑下漏套萬用路徑的中介處理。
- [GHSA-3gg2-335m-rxc6](https://github.com/advisories/GHSA-3gg2-335m-rxc6)：CSS helper 未完整跳脫跨插值的結束標籤，可造成 HTML 注入。
- [GHSA-46wx-v44x-9hh2](https://github.com/advisories/GHSA-46wx-v44x-9hh2)：CSRF 防護未檢查 `text/ping` 請求。
- [GHSA-4h7h-rv7c-7m2v](https://github.com/advisories/GHSA-4h7h-rv7c-7m2v)：帶額外參數的 multipart 表單可能略過驗證。

**保留**：[GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249)
目前影響 `minimatch >=7.0.0 <11.0.1`，本 repo 的 9.0.9 與 10.2.6 屬此範圍；
3.1.5 與 5.1.9 不在目前公告範圍內。11.0.1 是修補版，但 ESLint、typescript-eslint、
electron-builder 及其傳遞依賴的宣告只允許 9.x 或 10.x，沒有相容範圍內的修補版。
這些用途限於 lint、型別分析與打包工具，不隨 production 依賴載入，也不接收 MCP／HTTP 請求中的 glob。
保留原版本及告警，不強制跨主版覆寫；父套件支援 11.0.1 以上，或 9.x／10.x 有回補時重審。
先前全域 override 的相容性問題見下方 2026-11-04 決策。

## 2026-11-08：新版發布未滿 7 天不升級，Dependabot 同步設冷卻

**決定**：依賴只升到「發布滿 7 天」的最新版；沒有這種版本就留原版，並在 `.github/dependency-deferrals.json` 記 `cooldownUntil`（該版滿 7 天的時間，UTC）。`scripts/check-dependency-freshness.cjs` 只在 `cooldownUntil` 之前隱藏該列，範圍內更新與大版本列都一樣；到期、或時間字串讀不出來，該列就回到報告。`.github/dependabot.yml` 兩個 `updates` 項目都加 `cooldown: default-days: 7`，讓 Dependabot 與這條規則一致；Dependabot 的安全性更新本來就不受冷卻影響。

**依據**：本輪 electron 升到 45.2.1（45.2.2、45.2.3 未滿 7 天），concurrently、globals、vite、vitest、jsdom 的新版也都在冷卻內，維持原版。

## 2026-11-04：Dependabot #29（minimatch，GHSA-g3hv-75wg-m249）延後

**現況**：公告 `vulnerable_version_range` 為 `< 11.0.1`，唯一修補線是 11.0.1；lockfile 裡 3.1.5、5.1.9、9.0.9、10.2.6 全被算進去，必須每個消費者都跑在 11.0.1 才會關閉告警。

**嘗試與結果**：`package.json` 加 `overrides: { "minimatch": "11.0.1" }` 並 `npm install --package-lock-only`，lockfile 收斂成單一 11.0.1、`npm audit` 為 0；但 `npm ci` 後實測：
- `dir-compare@4.2.0`：`compareSync(dir, dir, { excludeFilter: "*.x" })` 丟 `(0 , minimatch_1.default) is not a function`。
- `glob@7.2.3`：`glob.sync("*.json")` 丟 `Cannot read properties of undefined (reading 'charAt')`。

原因：minimatch 11 的 CommonJS 匯出沒有 `default`，也不再是函式本身，舊消費者的 `require("minimatch")` 用法全壞。綁住舊版的消費者（皆經 `electron-builder` → `app-builder-lib`）：`@electron/asar@3.4.1` → `glob@7.2.3`／`minimatch@3.1.5`；`@electron/universal` → `dir-compare@4.2.0`（`minimatch@3.1.5`）與 `minimatch@9.0.9`；`ejs` → `jake` → `filelist` → `minimatch@5.1.9`。這些只在打包安裝檔時執行，不進 renderer／runtime。

**決定**：已還原 override，不改 manifest／lock、不 dismiss，告警保持開啟（修了會讓 `npm run dist:windows` 的打包工具壞掉）。
**重審條件**（任一成立）：`electron-builder`／`app-builder-lib` 升級後 `npm ls minimatch` 不再出現 < 11 的版本；`@electron/asar`、`dir-compare`、`glob`（7.x）的後繼版放寬到 minimatch ≥ 11；公告新增 3.x、5.x、9.x、10.x 的修補版。

## 2026-10-25：Electron 升到 45.0.0，`@types/node` 暫緩對到 26.6.5

**決定**：`electron` 由 `^44.9.3` 升到 `^45.0.0`（lockfile 解析為 45.0.0），`allowScripts` 的 `electron@` 鍵同步改為 `45.0.0`。`@types/node` 的 deferral 由 26.6.4 重新對到 26.6.5，理由不變（CI 以 Node 24 建置）。這兩項是 issue #11 當時列出的待評估項目；`typescript` 7 的暫緩不變。

**依據**：逐條對過 Electron 45.0 的 breaking changes——本 fork 的視窗皆為 `sandbox: true`、`nodeIntegration: false`，preload 與渲染端不用 Node shim／`Buffer`／`setImmediate`，也不用 `safeStorage`、`getUserMedia` desktop 來源、`contentTracing`，所以沒有需要改的程式。本機以 Electron 45.0.0 跑過 `npm run check`（lint、docs、Node 與 renderer 測試、assets、audit、build）全綠；`electron .` 在 Windows 上啟動並存活超過 10 秒、無錯誤輸出。

**未驗**：打包安裝版的桌面驗收（VRM 外觀、VRMA 播放、嘴形、系統匣、DPI）仍依發行流程在下次 Release 前另做；本輪只證明啟動與自動化測試。

## 2026-10-24：一次清掉 Dependabot 安全警示與積壓的依賴 PR

**決定**：用 `npm audit fix --ignore-scripts` 重生 lockfile，涵蓋 9 筆 open 警示（critical 2、high 4、medium 3：`shell-quote`、`proxy-addr`、`follow-redirects`×2、`source-map-js`、`vite`×3、`hono`），以及 `npm audit` 另外報出、CI 的 `audit:dependencies`（`--audit-level=high`）一樣會擋的 `electron`、`zod`、`concurrently`、`undici`、`body-parser`。`package.json` 同步把 `concurrently`、`electron`、`vite`、`zod` 的下限抬到已修補版本，避免日後 lockfile 重生時退回有漏洞的範圍。

同一輪併入 Dependabot #43–#54 的 minor／patch 更新（GitHub Actions 釘選 SHA、MCP SDK、fiber、react、jsdom、vitest、typescript-eslint 等）。Actions 的新 SHA 逐一對回上游 tag（`setup-node` v7.1.0、`upload-artifact` v7.0.2、`download-artifact` v8.0.2、`codeql-action` v4.38.3）。

**理由**：這些 PR 的 CI 全部紅在 `npm run audit:dependencies`——每個 PR 只修一筆警示，其餘 critical／high 仍在，所以單獨看哪一個都過不了。合成一個變更才會讓閘門轉綠。

**連帶必須一起改的**：`allowScripts` 的 `electron@` 鍵跟著 electron 升到 `44.9.3`（見 2026-09-15 條目對鍵沒跟上的記錄）。

**注意**：jsdom 30.1.3 與 vitest 5.0.5 帶入 `@asamuzakjp/dom-selector` 10、`data-urls` 8、`obug` 3、`tr46` 7 四個傳遞依賴的大版本更新，只影響測試環境；它們的 `engines` 都涵蓋 Node 24，需由 Windows CI 驗證。

## 2026-09-28：處理依賴新鮮度 issue #11

**決定**：`@react-three/fiber` 9.8.1 已接受 React 19.3，解除 React、React DOM 及兩份型別的暫緩，四者升至 19.3.0；同時更新 drei、electron-builder、jsdom、Vitest。CI 使用 Node 24，因此將 `@types/node` 對齊 24.x，繼續暫緩 26.x。

`jsdom` 30.0.1 原本就只支援 Node `^22.22.2 || ^24.15.0 || >=26.0.0`，而 Vitest 也排除 Node 25；原來的 `node >=24` 宣告過寬。將開發環境宣告收斂為 `^24.15.0 || >=26.0.0`，再升 jsdom 30.1.1。這版帶入 CSS 解析等傳遞依賴的大版本更新，需由 Windows CI 驗證。

這輪依賴檢查不能代替 Windows 桌面實機驗收；Electron、VRM 與安裝版仍依發行流程另行驗證。

## 2026-09-15：清掉新鮮度追蹤 issue 上剩下的 in-range 更新

**決定**：套用 `@testing-library/dom` 10.4.2、`@types/node` 24.13.4、`electron` 43.7.0、
`eslint-plugin-react-refresh` 0.5.7、`zod` 4.6.5 五筆範圍內更新；`@types/three` 宣告由
`^0.185.4` 提到 `^0.186.0`。

**理由**：追蹤 issue [#11](https://github.com/SanHsien/voxavatar/issues/11) 的關閉條件是新鮮度報告
每一列都落在 OK／Ahead／Deferred。react 那四列在前一輪已轉 Deferred，剩下的就是這幾筆。
`@types/three` 不是範圍內更新，但 `three` 已在 #31 升到 0.186.0——型別跟著它走，不跟著發佈日走。

**連帶必須一起改的**：`package.json` 的 `allowScripts` 鍵由 `electron@43.6.0` 改成 `43.7.0`。
鍵沒跟上時 `npm ci` 不會執行 electron 的 postinstall，結果是「裝好了但沒有執行檔」——這一點
D-18 已經記過，這次實際又碰到一次：本機 `npm ci` 之後 `path.txt` 仍不存在，手動跑
`node node_modules/electron/install.js` 才補上。

**驗證**：`npm run check` 全綠（lint、docs、測試、assets、audit、build）；新鮮度報告已無待維護的列。

## 2026-09-14：react 停在 19.2，讓其餘 in-range 更新能繼續前進

**決定**：

- `react`／`react-dom` 的宣告由 `^19.2.0` 收斂為 `>=19.2.0 <19.3.0`，`@types/react`／
  `@types/react-dom` 同步收到 `<19.3.0`。
- 四者都寫進 `.github/dependency-deferrals.json`，解除條件是 `@react-three/fiber` 放寬 peer 範圍。
- `.github/dependabot.yml` 對這四個套件加 `ignore: versions [">=19.3"]`。
- `@types/node` 的 deferral 重新對到 26.5.1、`electron` 的重新對到 44.3.0、`typescript` 重新確認，
  三者理由不變。

**理由**：`@react-three/fiber` 宣告 peer `react/react-dom >=19 <19.3`，而 9.7.0（目前最新）沒有放寬。
Dependabot 的 development-minor-and-patch 群組（PR #28）把 react 升到 19.3.0，`npm ci` 直接 ERESOLVE
失敗——群組是全有全無，所以同組的另外六筆（`three`、`vite`、`typescript-eslint`、`electron-builder`、
`@testing-library/*`）也跟著卡住。avatar 渲染是這個 app 的核心，不是可選套件，所以退的是 react 不是 fiber。

**為什麼要動宣告範圍，而不是只寫 deferral**：`scripts/check-dependency-freshness.cjs` 只在
`current === wanted` 時才套用 deferral。宣告維持 `^19.2.0` 時 19.3.0 仍落在範圍內，那四列會一直顯示
「In-range update available」，deferral 的理由根本印不出來，等於沒有記錄。把上限寫進 `package.json` 之後，
四列轉為 `Deferred by review` 並印出理由與解除條件；`react` 一旦發佈 19.3.0 以外的新版，deferral 因為
版本對不上而自動失效，這一列就會重新回到待處理。

**三道防線各管一件事**（缺一就會靜默）：

| 位置 | 管什麼 |
| --- | --- |
| `package.json` 的 `<19.3.0` | npm 實際裝得起來 |
| `dependabot.yml` 的 `ignore` | Dependabot 不再提議把範圍放寬到 19.3 |
| `dependency-deferrals.json` | 為什麼退、什麼時候解除，並在上游發新版時自動恢復提醒 |

**限制**：這是延後不是修好。react 19.3 的修補要等 `@react-three/fiber` 放寬 peer；在那之前本專案跑的是
19.2.x。`npm run check` 全綠（lint、docs、測試、assets、audit、build）。

## 2026-09-04：清掉依賴新鮮度追蹤 issue，vitest 升 5，兩筆 deferral 重新對版

**決定**：

- `vitest` `^4.0.14` → `^5.0.0`。純測試執行器，不進打包產物。
- 套用所有 in-range 更新（`@testing-library/user-event`、`@types/react-dom`、`eslint`、
  `eslint-plugin-react-refresh`、`zod`、`electron` 43.4.1→43.6.0、`electron-builder` →26.16.0）。
- `@types/node` 的 deferral 重新對到 26.4.1、`electron` 的重新對到 44.2.0，理由不變。
- `package.json` 的 `allowScripts` 由 `electron@43.4.1`／`@swc/core@1.16.1` 改為
  `electron@43.6.0`／`@swc/core@1.16.2`。

**理由**：追蹤 issue [#11](https://github.com/SanHsien/voxavatar/issues/11) 的關閉條件是
`scripts/check-dependency-freshness.cjs` 的每一列都落在 `OK`／`Ahead of dist-tag latest`／
`Deferred by review`。in-range 更新雖然「是 Dependabot 的工作」，在這支檢查裡一樣算需要維護，
所以只補 major 的判斷不會讓 issue 關掉。

- vitest 5：先用 `--no-save` 裝 5.0.0 實跑 `npm run test:renderer`，43 個測試檔、155 項全過，
  才寫進 `package.json`。
- `@types/node` 26.4.0→26.4.1 是定義檔的 patch，不改變本專案建置的 runtime（CI 跑 Node 24、
  `package.json` 要求 >=24），所以只推進 deferral 釘住的版本，理由原封不動。解除條件是本專案
  改用 Node 26，不是 `@types/node` 出新版。
- `electron` 44.0.0→44.2.0 同理：要驗的東西沒變，只是要驗的版本變了。它等的就是 three.js 那一輪
  實機驗收，兩件一起做。
- `electron-builder`：npm 的 `latest` dist-tag 停在 `26.15.3`，而 `26.16.0` 掛在 `v26` tag 上
  （`npm view electron-builder dist-tags` 可查）。所以升到 26.16.0 之後檢查會顯示
  `Ahead of dist-tag latest`——那是 npm 的標籤狀態，不是本專案落後。

**限制／踩到的坑**：

- `allowScripts` 沒跟著 electron 版本一起改，`npm ci` 就不會執行 electron 的 postinstall，
  `node_modules/electron/path.txt` 不會產生。npm 這時仍回報成功——正是
  `scripts/check-electron-install.cjs` 這道守衛存在的理由（上游 `xikhar/persona#36`）。
  **升 electron 版本時務必同步改 `allowScripts` 的鍵**，否則本機會處在「裝好了但沒有執行檔」的狀態。
- `.github/dependency-deferrals.json` 只能放 deferral 物件。曾在其中放一行說明用的字串鍵
  `_note_three`，被契約測試「the committed deferrals name a version and a reason」擋下——
  該測試要求每個鍵都是帶 `deferredLatest` 與 `reason` 的物件。說明文字要寫在本檔，不要塞進那個 JSON。

**驗證（本機 Windows）**：`npm run build` exit 0；`npm run lint` 0 error；`npm test`
（node ＋ renderer）全過 exit 0；`npm run docs:check` 通過；`npm run audit:dependencies`
0 vulnerabilities；`node scripts/check-dependency-freshness.cjs` 只剩 3 筆 Deferred 與 1 筆
Ahead of dist-tag latest，沒有任何一列需要維護。

## 2026-09-04：three.js 先升版，實機驗收改為後補的待辦

**決定**：`three` `^0.182.0` → `^0.185.1`、`@types/three` `^0.182.0` → `^0.185.4` 直接合併進 `main`，
**不等**兩者 deferral 原本要求的實機目視驗收。驗收改列為明確的待辦（見下方「待驗收」），
若驗收不通過就 revert 這兩個版本，不是就地補丁。

**理由**：這兩筆 deferral 的理由寫的是「verification debt, not a compatibility block」——
紙面上沒有任何相容性阻擋（`@pixiv/three-vrm` peer `three >=0.137`、`@react-three/fiber >=0.156`、
`drei >=0.159`），擋著的只是「還沒有人在真機上看過畫面」。維護者判斷：與其讓版本無限期停在
0.182 累積落差，不如先落地、把驗收變成一筆有主的待辦。同一批一起合併的 `globals`
`^17.8.0`→`^17.12.0` 與 `typescript-eslint` `^8.46.4`→`^8.69.0` 都只作用於 lint 期，不進打包產物。

**證據（2026-09-04 本機 Windows，合併後）**：`npm run build`（`tsc -b` + vite）exit 0；
`npm run lint` 0 error（1 個既有的 react-refresh warning，與本次無關）；
`npm test` 43 個測試檔、155 項全數通過；`npm run deps:freshness` npm audit 0 項。
**這些都是 CI 看得到的那一半**；看不到的那一半就是下面這筆待辦。

**待驗收（未完成，不是已完成）**：在真機打包後的 app 上目視確認三件事——
VRM 模型載入與外觀無退化、VRMA 動作播放正常、嘴形同步（lip-sync）對得上。
`electron` 44 的 major 升級原本就在等同一輪實機驗收，**兩者併在同一次做**。
細節與勾選欄位見 [`VRM_VRMA_COMPATIBILITY.md`](VRM_VRMA_COMPATIBILITY.md) 的「待實機驗收」一節。

**限制**：`.github/dependency-deferrals.json` 已移除 `three` 與 `@types/three` 兩筆——deferral 的語意是
「審過但尚未安裝」，這兩個已經安裝了，留在那裡會讓新鮮度報告說謊。待辦記在文件不記在 deferral 檔。

## 2026-08-28：水位 `5f0ab50` 已涵蓋；`da2545b` 範圍外

**決定**：`reviewedThrough` 推進到 `da2545b`（完整 SHA）。沒有產品程式可取。

Issue [`SanHsien/voxavatar#10`](https://github.com/SanHsien/voxavatar/issues/10) 內文仍停在 `7ca65a3`、未審 `5f0ab50`，但 `scripts/upstream-baseline.json` 已於同日寫入 `5f0ab50`。該 commit 即上游合併 [PR #62](https://github.com/xikhar/persona/pull/62)，本 fork 已於 2026-08-23 記為**已涵蓋**（移植做法而非 `.cts` diff）。無需再合程式。

核對時發現水位之後還有 `da2545b`（[PR #65](https://github.com/xikhar/persona/pull/65)）：Settings 裡 VRoid Hub 角色卡 hover 放大頭像。本 fork 不做 VRoid Hub 帳號連線與應用程式內瀏覽（見本節先前 #24／#28／#31／#34／#47／#53），無此元件路徑，判定**範圍外**。

2026-08-28 那次只把 `reviewedThrough` 寫成 7 字縮寫，會讓 `scripts/check-upstream-updates.cjs` 拒絕讀取（必須 40 字元 SHA）。本次一併改存完整 SHA。

Open 項目未在本輪讀 diff：上游 PR #64、issue #63／#66／#67；#18 維持範圍外。下次接續這些與 `da2545b` 之後的新 commit。

## 2026-08-23：`--state all` 補查，引用上游 PR #62，並補一道 Electron 安裝守衛

**決定**：`reviewedPrThrough` 45 → 62、`reviewedIssueThrough` 18 → 57。引用上游
[PR #62](https://github.com/xikhar/persona/pull/62)；另依上游 [issue #36](https://github.com/xikhar/persona/issues/36)
的建議補一道本地守衛。

**查法先修**：上一輪查 PR／issue 用 `--state open`，看不到已關閉的項目——而未合併就關閉的 PR
永遠不會經由 commit 路徑抵達。改用 `--state all` 後，水位之上多出 PR #46–#62 與 issue #19–#57。
其中 #46–#61 全部已合併，正是上一輪逐條判過的那 13 個 commit；issue #19–#57 也都是那些 PR 關掉
的。真正新的只有 **PR #62（open）**。

**引用 PR #62——本 fork 實查中招**：`electron/mcp-server.cjs` 的第 49 行與第 61 行各呼叫一次
`describeAnimations(animations)`，於是動作目錄在每一次 `tools/list` 都被送出**兩份**：一份在工具
描述、一份在 `animation` 參數描述。工具定義會在每次 API 呼叫時進入 prompt，所以那份複本是**每次
呼叫都被計費、每次都佔 context**。上游量到 `play_animation` 定義 2,150 → 1,412 bytes。

移植的是**做法不是 diff**：上游已遷移到 TypeScript（`.cts`），而本 fork 在上一輪明確不採用該遷移。
本 fork 改成模組層級的 `ANIMATION_INPUT_SCHEMA` 常數。參數名稱刻意維持不加 enum——真正的把關是
呼叫當下的存在檢查（回 `animation_not_playable`），enum 只會在 catalog 變動時給出過期的封閉清單。
三條既有測試同步改成「目錄只在工具描述出現」，含 session 中途 catalog 更新那條。

**issue #36（npm ci 靜默裝出壞掉的 Electron）**：症狀本身是 macOS 專屬（缺 `Electron.app`、
用 `ditto` 解壓），本機實查 `node_modules/electron/dist/` 與 `path.txt` 都完整，本 fork 未中。
但該 issue 另外提的一點與平台無關且成立：**npm 會以 exit 0 結束並留下一棵不能跑的樹**，第一個
症狀出現在 `npm run dev` 失敗時，訊息還指向別的地方。因此補 `scripts/check-electron-install.cjs`
並接上 `predev`／`prestart`：只驗不變式（`path.txt` 存在、非空、指到的檔案真的在），只回報不修復
——對一棵已經壞掉的樹亂修只會讓它更難懂。6 條測試涵蓋「只剩授權檔的 dist」等實際形狀。

**其中一條測試只在開發機跑**：`check-electron-install.test.cjs` 有五條自己造樹的測試，那五條到哪
都成立；第六條「已簽入的樹通過自己的守衛」讀的是真的 `node_modules`，只有在 Electron 二進位真的
被下載過的地方才有意義。CI 的 `npm ci` 二十秒就結束、從不抓那顆二進位——node 與 renderer 兩組測試
都不啟動 Electron，沒有人需要它。在 CI 對真實的樹下斷言，等於把這個**刻意的缺席**報成壞掉的安裝，
正好和守衛的用途相反。因此該條在 `process.env.CI` 有值時 skip，開發機照跑——那裡 `npm run dev`
確實需要二進位，誤報才是真新聞。

**驗證**：`npm run test:node` 341 pass、`npm test` 155 renderer tests pass、`npm run lint` 0 errors、
`npm run docs:check` 通過；`CI=true node --test scripts/check-electron-install.test.cjs` 5 pass /
1 skipped，未設 `CI` 時 6 pass。

## 2026-08-22：上游 PR／issue 盤點——本 fork 已涵蓋，不引用

**決定**：盤點上游 `xikhar/persona` 當時的 **1 個 open PR、1 個 open issue、15 個分支**，沒有引用。
水位記進 `scripts/upstream-baseline.json`（PR #45、issue #18）。

**理由**：

- PR [#45](https://github.com/xikhar/persona/pull/45)（desktop-pet 點擊穿透 + renderer 內唇形同步）：
  兩項本 fork 都已有，而且做得更完整。點擊穿透在 `electron/main.cjs:172` 與
  `electron/renderer-windows.cjs:117` 已用 `setIgnoreMouseEvents(…, { forward: true })`；唇形同步是
  `src/hooks/useAmplitudeLipSync.ts` 搭配可測試的 `computeLipSyncOpen`（`src/lip-sync-gain.test.ts`），
  系統音來源走原生 helper `voxavatar-audio-listener.exe` 的 loopback，而不是在 renderer 裡抓。
  引用只會把兩套實作疊在一起。
- issue [#18](https://github.com/xikhar/persona/issues/18)（提案改用 PocketJS-native VRM renderer）：
  上游的架構提案，與本 fork 目前的 three-vrm + Electron 路線衝突，不追。

## 1. 產品與上游

- 顯示名為 **VoxAvatar**，識別字串為 `voxavatar`；產品只維護 Windows Electron、WASAPI 與 NSIS。
- 上游為 `xikhar/persona`，保留 MIT 與 attribution。已 squash 的 `docs/contribution`、`feat/settings`、`feat/ui-theme`、`fix/mcp-update` 不再合併，只挑選符合本 fork 邊界的變更。
- 硬性不收：PipeWire／Hyprland／macOS native、`PERSONA_*` 識別、未確認再散布權的上游 `demo.jpg`、把授權政策搬離根目錄 `ASSET_LICENSES.md`。
- VoxAvatar 是桌面角色呈現層，不在應用程式內執行 LLM、保存聊天紀錄或取代聊天客戶端。
- 2026-08-02 已執行 GitHub **Leave fork network**：VoxAvatar 現為 standalone repo（API：`fork=false`、`parent=null`）。解除前相對共同基線有 50 個獨有 commit，上游有 4 個獨有 commit；解除後已驗證 `main`、`v0.16.0`、Latest Release、1 個 issue、2 個 PR、Actions、About 與 topics 均保留。操作不可逆，但不改變來源：README、LICENSE 與本節持續保留上游 credit，本機 `upstream` remote 也保留作比較與挑選變更。

### 來源、授權與 remotes

- 上游程式碼的著作權與署名屬 `xikhar` 及其貢獻者；應用程式原始碼沿用 [MIT License](../LICENSE)。
- VoxAvatar 的 Windows-only 改作、文件與新增程式由各自貢獻者保有著作權，並依同一 MIT License 提供。
- 第三方模型、動作、圖片或其他媒體不因出現在本機工作區而自動採 MIT；發行條件見 [`ASSET_LICENSES.md`](../ASSET_LICENSES.md)。
- Git remotes：`origin` → `https://github.com/SanHsien/voxavatar.git`；`upstream` → `https://github.com/xikhar/persona.git`（只作比較與挑選變更，不直接重併已 squash 分支）。

### 上游評估紀錄（xikhar/persona）

最後評估：2026-09-10（水位 `507ad14`→`ffd5cb0`：`ffd5cb0`（#70 Kimodo）不合併；PR #71／#72 不合併）

遠端：`https://github.com/xikhar/persona.git`（`upstream`）

評估規則：只挑選符合 VoxAvatar Windows-only／隱私／媒體授權／識別邊界的變更；不整包 merge 已 squash 殘留分支。

#### 水位

| 項目 | 值 |
| --- | --- |
| `upstream/main` tip（commit 水位，已評估） | `ffd5cb0`（#70，2026-09-10） |
| 前次水位 | `507ad14`（2026-08-30，見本檔〈2026-08-30：上游三個 commit／兩個 PR／三個 issue 的逐筆判定〉） |
| 下次接續 | `ffd5cb0` 之後的新 commit；PR #72 之後、issue #67 之後的新項 |
| Open PR／issue 本輪掃描 | 2026-09-10：以 `--state all` 查過。merged #70＝`ffd5cb0` 不合併；#71（closed）與 #72（open）同一外部帳號送的個人工具設定，不合併；issue 無 #67 之後的新項。 |

（本表 2026-08-28 到 2026-08-30 之間沒有同步更新，一度仍停在 `da2545b`；2026-08-30 那輪的判定寫在上面引用的獨立條目，本次一併校正。）

#### `507ad14..ffd5cb0` 新 commit（2026-09-10 評估完成）

一個 commit 與兩個 PR，沒有產品程式可取。

| 項目 | 上游 PR | 判定 | 理由 |
| --- | --- | --- | --- |
| `ffd5cb0` | #70 add robust Kimodo clip generation | **不合併** | 讀 PR 說明、`package.json` diff 與檔案清單：+7061/−240、49 檔，內容是動作片段庫 UI、Kimodo 設定頁（只連 loopback 的本機生成服務）、SOMA30 GLB→`VRMC_vrm_animation` 轉換、以及會生成片段的新 MCP 工具。擋下的是四件可查證的事：①新增 runtime 依賴 `gltf-validator@2.0.0-dev.3.10`，是 prerelease；②主行程改動全在 `electron/*.cts`（`settings-store.cts`、`preload.cts`、`mcp-settings-status.cts`、`animation-clip-export.cts`），本 fork 刻意維持 `.cjs`（同本檔 `e60081b` 判定），等於重寫不是合併；③新增 MCP 工具會改動 `docs/INTEGRATIONS.md` 記載的工具契約；④要本機跑 Kimodo 服務才驗得到，CI 驗不了。與本 fork 邊界不衝突（loopback-only、無帳號），屬 fork 端候選功能。**回頭再看的觸發點**：維護者決定要本機 AI 動作生成，且 `gltf-validator` 出正式版。 |
| — | #71 init（closed）、#72 init（open） | **不合併** | 同一外部帳號 `ShjnAki` 從自己 fork 送出、body 空白，只動 `.codex/config.toml`、`.codex/run-playwright-mcp.sh`、`.gitignore`、`.nvmrc`、`AGENTS.md`、`package-lock.json`——是個人 Codex 工具設定誤送上游，不是產品變更。 |

#### `7ca65a3..da2545b` 新 commit（2026-08-28 評估完成）

兩個 commit，沒有產品程式可取。`5f0ab50` 的做法已於 2026-08-23 移植。

| Commit | 上游 PR | 判定 | 理由 |
| --- | --- | --- | --- |
| `5f0ab50` | #62 list the action catalog once in the play_animation contract | **已涵蓋** | 上游自己合併 PR #62 的那一筆。本 fork 已於 2026-08-23 移植做法而非 diff（上游已轉 `.cts`，本 fork 不採用該遷移），見本檔 2026-08-23 節。 |
| `da2545b` | #65 enlarge a VRoid Hub portrait on hover | **範圍外** | 變更全在 `VroidCharacters`／portrait zoom，依附本 fork 已否決的 VRoid Hub 帳號整合與應用程式內瀏覽。無此元件路徑。 |

#### `152b1b4..7ca65a3` 新 commit（2026-08-22 評估完成）

排程檢查首跑列出的 13 個 commit，逐項判定如下。本輪只有文件決策，沒有程式變更。

| Commit | 上游 PR | 判定 | 理由 |
| --- | --- | --- | --- |
| `6c309bc` | #48 gate privileged IPC to the Settings window | **已涵蓋** | 上游的根因是「~20 個 settings channel 各自檢查 sender、漏了一批」，改法是在註冊點包一層。本 fork 的 `handleTrustedSettingsIpc` 早就這麼做，而且同時驗 renderer URL（`rendererUrl("settings")`）與 webContents 身分，比上游只驗 webContents 嚴；全 repo 只有 3 個 `ipcMain.handle` 呼叫點（trusted／settings／avatar 三個包裝器），結構上不存在「忘記加 guard」的漏洞。 |
| `ce4feff` | #47 VRoid Hub session refresh | **範圍外** | VRoid Hub 帳號整合，本 fork 已決定不採（見本節先前的四個 VRoid Hub account commits 判定）。 |
| `0bdbc58` `30bb8e7` `f7605ca` `7592e77` | #46／#49／#50／#54 動作綁定 VRM 表情 | **候選（未實作）** | 真實的功能缺口：本 fork 目前只把 VRM expression 用在 lip-sync（`useAmplitudeLipSync`）與眨眼（`useBlink`），沒有使用者可設定的「動作↔表情」綁定，也沒有 hold／release 整合事件。與本 fork 邊界不衝突，值得做；但 renderer 已是各自演進的 TypeScript 實作與不同的 settings schema，這是一次 fork 端的功能實作而非 cherry-pick。列入 ROADMAP 候選，不在本輪動手。 |
| `e60081b` | #51 migrate Persona codebase to TypeScript | **不合併** | 上游在追上本 fork 早就在的位置：renderer 本來就是 TypeScript，Electron 主行程刻意維持 `.cjs`（與 `node --test` 的 `electron/*.test.cjs` 契約一致）。合併 90+ 檔的遷移只會製造大量衝突而無所得。 |
| `19abd0b` | #53 VRoid Hub picker 分組 | **範圍外** | 同 #47，VRoid Hub。 |
| `3673a9c` | #56 以 `@stylistic/eol-last` 強制檔尾換行 | **不採** | 本 fork 的 eslint 設定未引入 `@stylistic`；為單一格式規則新增一個 plugin 依賴不划算，且 `npm run check` 已有 lint 與 docs 檢查。 |
| `937034e` | #58 允許未簽署的 macOS release build | **範圍外** | 本 fork 是 Windows-only 產品，發行流程只走 NSIS／Authenticode。 |
| `59dbf92` `aec8a3d` | #59／#60 Settings 頁面拆分與介面美化 | **不合併** | Settings 已由本 fork 自行重構，含中英雙語字串、動作／待機池、MCP 與素材授權等上游沒有的區塊；上游的拆分方式與樣式無法直接套用。 |
| `7ca65a3` | #61 desktop-pet click-through | **已涵蓋** | 本 fork 早有 click-through：tray 開關、`setIgnoreMouseEvents(next, { forward: true })` 與 alpha hit-test（`Scene.tsx`／`main.cjs`）。上游 PR #45 當初就是因為「含麥克風擷取」被拒、並註明 click-through 本 fork 已有。 |

#### 評估流程

0. 不必自己記得開始：`.github/workflows/upstream-check.yml` 每週一 11:07（Asia/Taipei）跑 `scripts/check-upstream-updates.cjs`，比對上游 `main` 與`scripts/upstream-baseline.json` 的 `reviewedThrough`（＝本節水位的完整 SHA），把水位之後的 commit 與其變動檔案寫進一張長期存在的 issue；水位追上就自動關閉。本機執行 `npm run upstream:check`。
1. `git fetch upstream main`，列出水位之後的 commit。
2. `gh pr list`／`gh issue list` 掃 open（必要時對照近期 merged／closed）。
3. 對每一項標 **採用／部分採用／不合併／已涵蓋／範圍外**，並寫理由。只重掃清單而未讀 diff 時標 **待評估**，不得先寫結論。
4. 需要程式變更才動手；僅文件決策也要更新本節水位。
5. 不把上游 `PERSONA_*`、PipeWire、Hyprland、macOS native、`demo.jpg`（無再散布確認）或授權檔路徑大搬遷直接合入。

#### `bb7ef24..152b1b4` 新 commit（2026-08-10 評估完成）

12 個 commit，逐項判定如下。判準為產品邊界、與本 fork 現況的重疊，以及變更規模對既有驗證的衝擊；未逐行讀 diff 者於理由中註明依據。

| Commit | 標題 | 結論 | 理由 |
| --- | --- | --- | --- |
| `22557aa` | #23 stateful animation scheduler | **不合併** | 3967＋／954－，含 `speech-signal`／`speaking-chunks` 等依附上游語音管線的子系統。本 fork 已於 0.16.21–0.16.23 以 `isSystemSlotFallbackMotion`＋`shouldCycleRandomMotions`＋洗牌袋解決實際缺陷，規模小且各有契約測。以外來大型子系統取代可用且已驗證的實作，代價高於效益。日後若要做「依語音分段排程」再回頭參考 |
| `612fd7e` | #25 window size setting and Alt+drag | **部分採用（候選）** | 視窗尺寸設定與本 fork 角色縮放（下限 30%）重疊，不取；Alt+drag 提供「不必點中角色也能移動視窗」的路徑，對透明點穿視窗有實用價值，列候選 |
| `cd09d68` `d95e006` `81b3a4c` `1e798fc` | #24／#28／#31／#34 VRoid Hub 帳號連線與瀏覽 | **不合併** | 引入外部服務 OAuth 帳號連線、token 保存與應用程式內線上瀏覽，牴觸 local-first 定位並新增憑證保存面（上游 plaintext storage 開關與 issue #44 皆由此線長出）。使用者仍可自 VRoid Hub 網站下載 VRM 再匯入，功能不缺 |
| `0f0e1a4` | #29 extract VRM 1.0 conditions of use from vrm_meta | **部分採用（候選）** | 去除 VRoid Hub 相依後，「從 VRM meta 讀出授權條款並在 Settings 顯示」有助使用者遵循 [`ASSET_LICENSES.md`](../ASSET_LICENSES.md)，方向正確。屬新功能，依 ROADMAP「中期」的觸發條件先列候選 |
| `49b185f` | #32 bump fast-uri and hono | **已涵蓋** | 本 fork 已由 Dependabot 於 0.16.20（fast-uri 3.1.5、GHSA-7p8r-x3mc-p8w7）與 0.16.22（hono 4.13.1）處理，lockfile 可核對 |
| `582be3b` | #37 unbreak Electron install on Node.js 24.16.0+ | **不採用（不適用）** | 實測：本 fork 於 CI Node 24 與本機 Node 25.6.0 皆 `npm ci` 成功，`node_modules/electron/dist/electron.exe` 存在；雖仍解析到 `yauzl@2.10.0` 也未觸發。加 root `overrides` 會蓋住整棵相依樹的 yauzl，風險大於效益。日後真的安裝失敗再套 |
| `6406641` `152b1b4` | #39／#42 drag／orbit secondary motion 與 lean 累加修正 | **部分採用（候選）** | 與本 fork Speaking 第二層是不同路徑（拖曳／環繞慣性與 spring bone），不衝突且觀感加分。屬新功能，列候選 |
| `f24e8fe` | #40 change avatar logo | **不合併** | 產品識別由本 fork 自行維護（見本節「識別字串」與 `AGENTS.md`） |

#### Open PR（2026-08-10 評估完成）

| PR | 標題 | 結論 | 理由 |
| --- | --- | --- | --- |
| [#48](https://github.com/xikhar/persona/pull/48) | Fix/gate settings ipc sender | **部分採用（已實作）** | 漏洞本身**本 fork 已涵蓋**：實查 44 個設定變更通道全走 `handleTrustedSettingsIpc`（驗 renderer URL＋settings 視窗 `webContents`），未包裝的 5 個 `ipcMain.on` 各自比對 `event.sender`，`voxavatar:settings-get` 是唯一放行的讀取通道（avatar renderer 需要）。**採用其結構性 pin 的構想**：新增 `electron/ipc-registration.test.cjs`，直接讀 `main.cjs` 釘住未包裝通道的精確集合並要求各自驗 sender，日後繞過包裝新增通道會讓 CI 紅 |
| [#47](https://github.com/xikhar/persona/pull/47) | Keep the VRoid Hub session through a transient refresh failure | **範圍外** | 依附上方否決的 VRoid Hub 整合，本 fork 無此程式路徑 |
| [#46](https://github.com/xikhar/persona/pull/46) | feat: add VRM expressions to animation actions | **部分採用（候選）** | 動作可帶 VRM expression 與本 fork「口型由音量驅動 expression」可能競用同組 blendshape，須先定義優先序（口型優先或動作優先）再談實作。列候選 |
| [#45](https://github.com/xikhar/persona/pull/45) | feat: desktop-pet click-through and in-renderer lip-sync (mic + system audio) | **不合併** | 含**麥克風**擷取，直接牴觸硬性邊界；click-through 本 fork 已有 |

#### Open issues（2026-08-10 評估完成）

| Issue | 標題 | 結論 | 理由 |
| --- | --- | --- | --- |
| [#44](https://github.com/xikhar/persona/issues/44) | VRoid Hub token refresh destroys a valid session | **範圍外** | 本 fork 不做 VRoid Hub 帳號連線，無此程式路徑 |
| [#43](https://github.com/xikhar/persona/issues/43) | Settings-mutation and VRoid plaintext-storage IPC handlers bypass sender restriction | **已涵蓋＋已加固** | 設定變更部分已涵蓋（見 PR #48 列）；VRoid plaintext 儲存部分範圍外。已補結構性 pin 測試防止日後繞過 |
| [#35](https://github.com/xikhar/persona/issues/35) | Support VRM expressions in custom animation actions | **部分採用（候選）** | 同 PR #46，須先定 expression 優先序 |
| [#18](https://github.com/xikhar/persona/issues/18) | Proposal: PocketJS-native VRM renderer and an Electron-free path | **範圍外** | 本 fork 明確維護 Windows Electron／WASAPI／NSIS 路線（§1） |

#### 候選清單（已判定值得做，但依 ROADMAP「中期」的觸發條件排在既有實機驗證項之後）

Alt+drag 移動視窗（#25 部分）、VRM meta 授權條款顯示（#29 去 VRoid 相依）、drag／orbit secondary motion（#39／#42）、動作 VRM expression 並定義與口型的優先序（#46／#35）。
| [#11](https://github.com/xikhar/persona/issues/11) | Docs: first-run guide for getting a VRM avatar and VRMA animations | **已涵蓋** | 需求為「首次如何取得／匯入 VRM／VRMA」。本 fork README「快速開始」＋ VRoid Hub／BOOTH／Studio 連結、[`ASSET_LICENSES.md`](../ASSET_LICENSES.md)、[`CHARACTER_BEHAVIOR.md`](CHARACTER_BEHAVIOR.md) 已覆蓋；追蹤 issue [`SanHsien/voxavatar#1`](https://github.com/SanHsien/voxavatar/issues/1) 已關閉。無需再合上游文件。 |

#### 已評估的 merged commit／PR（摘要）

| 對象 | 結論 | 備註 |
| --- | --- | --- |
| #12 → `327c8ca` | **部分採用** | 手動移植 Windows 語音來源；不收 PipeWire／macOS／跨平台包裝／`PERSONA_*` |
| #14 → `a72292f` | **不合併** | 維持根目錄 `ASSET_LICENSES.md`；不引入 `demo.jpg`；不搬到 `public/assets/LICENSES.md` |
| #15 → `cf27d12` | **不合併** | 僅調整上游 `demo.jpg` 顯示 |
| #16 → `9287ea3` | **不合併**（範圍外） | macOS Core Audio worker churn 修正；共用 JS 也只服務 darwin capture key，Windows sticky-root listener 不適用 |
| #17 → `bb7ef24` | **部分採用（僅模型）** | 2026-08-14 重新逐項查核：官方 VRoid Hub 與 sample-model 條款明列 `AvatarSample_A` 可免費再配布、改作與商用，因此只複製 hash 固定的官方 sample VRM，授權仍集中於根目錄 [`ASSET_LICENSES.md`](../ASSET_LICENSES.md)。上游 idle＋17 個 speaking VRMA 的 metadata 無作者／授權／原始公開來源，上游自身也明載未另授予 reuse license，故全部不收；模組化 speaking 程式與 Developer gated 設定亦不整包合入。 |
| #10、`5bd380e` 等語音／lighting 基線 | **已在 fork** | 語音來源、per-model lighting 等已落地為 VoxAvatar 行為 |
| #1–#7、#9 等早期 PR | **不重併** | 對應殘留分支政策：已 squash 進上游 `main` 者不再整包合併 |

殘留分支 `docs/contribution`、`feat/settings`、`feat/ui-theme`、`fix/mcp-update`：**不再合併**。

#### Closed issues（對照）

| Issue | 狀態 | 對本 fork |
| --- | --- | --- |
| [#8](https://github.com/xikhar/persona/issues/8) lighting | completed（#9） | 已有 per-model lighting |
| [#3](https://github.com/xikhar/persona/issues/3) Local AI usage | completed | 本機 MCP／整合文件已覆蓋；不執行內建 LLM |
| [#13](https://github.com/xikhar/persona/issues/13) macOS matcher | closed（#16） | 本 fork 不發行 macOS；不合併 Core Audio 修正 |

#### 本輪結論

- **不從上游 PR／issue 整包合併程式。** #17 僅依原始官方條款採用 `AvatarSample_A`；VRMA 與附帶程式仍不合併。
- Commit 水位推進至 `bb7ef24`；目前無 open PR，#11 文件需求已由 VoxAvatar 涵蓋。下次從此水位後的新 commit 接續評估。

## 2. 音訊與本機整合

- 預設只分析指定應用程式的 WASAPI playback loopback 音量；`output` 模式須由使用者明確啟用，並警告它會涵蓋目前輸出裝置的所有聲音。
- 不擷取麥克風、不保存／傳送音訊、不轉錄。任何擴張都視為新的安全設計。
- MCP／HTTP bridge 僅綁定 loopback，限制 Host、origin、body、session 與 schema；不提供任意命令或任意檔案存取。
- MCP CLI、protocol 與環境變數分別使用 `voxavatar`、`voxavatar://`、`VOXAVATAR_*`。

## 3. 媒體與角色表現

- 安裝包只內建同時通過原始來源、再配布條款、VoxAvatar 品質 `keep` 與 SHA-256 查核的媒體；預設 `keep` 是分數 **> 75** 且沒有高嚴重度問題，75 分仍屬 `review`。目前為 4 個 VRM 與 13 個 CC0 VRMA。使用者本機匯入或品質 `review` 不代表可進 repo；逐檔結論見 [`ASSET_LICENSES.md`](../ASSET_LICENSES.md)。
- 匯入先在 app-controlled 暫存檔完成有界 GLB／VRM／VRMA 驗證，再 atomic rename；失敗不得污染既有 catalog。
- 目錄品質報告是啟發式輔助，不能取代人工預覽或授權審查。VRM 與 VRMA 共用既有 quality-gate 設定鍵與分數門檻（淘汰／保留），避免平行設定漂移。
- Idle、Speaking、自訂動作與後續狀態／氣泡契約集中在 [`CHARACTER_BEHAVIOR.md`](CHARACTER_BEHAVIOR.md)。
- VRMA clip 可標註用途 `loop`／`one-shot`／`pose`（settings schema ≥7）；品質分析依用途套規則。
- **動作↔VRMA 自動對應**：正式來源是 action-pack 明示 `files`／`state_slot`／`purpose`（匯入時寫入 clip purpose）與狀態槽同名預選。可選「依檔名白名單建議分槽」須使用者確認；**禁止**以品質分數、動作特徵、聊天／情緒／音訊內容語意猜分槽。
- **選片採洗牌袋，不用純隨機**：整池洗成一輪依序播完再重洗，一輪內每支各播一次。純隨機（每次重抽、只排除上一支）覆蓋率太差——45 支的池平均要約 300 次才會全部看過，且會近距重複。重洗檢查跨輪接縫、池變動即重建輪次；輪次永不結束。實作見 `src/motion-shuffle-bag.ts`。
- **輪播是 Idle 與 Speaking 的預設，不是 Idle 專屬**：兩者都以 `once` 播完後取下一支；Speaking 的片段間停頓固定為 0，只有 Idle 套用 `idle_rest_ms`。狀態 override 會停用輪播並改用 `loop`，因此**指回該狀態系統槽的預設綁定不得建立 override**（`isSystemSlotFallbackMotion`）——否則人人都有的預設綁定會把 Idle 鎖在單一片段無限循環（0.16.21／0.16.22 實錯）。契約細節見 [`CHARACTER_BEHAVIOR.md`](CHARACTER_BEHAVIOR.md)。
- **待機池採明確排除，不做語意猜測**：所有可播放的非說話動作預設加入，使用者可按動作種類取消；`TALK`、Speaking 槽與其綁定動作強制不可勾。這能讓新動作自動有作用，同時以可測分類邊界避免待機誤播說話手勢；若要改用途，先解除 Speaking 綁定或重新分類，不允許同一動作同時宣告為 Speaking 又進待機池。產品仍不分析 VRMA 骨架或內容猜用途。

## 4. Electron 與狀態邊界

- Renderer 維持 sandbox、context isolation、無 Node integration；avatar 與 settings 使用不同 preload allowlist。
- Privileged IPC 驗證 sender URL；設定寫入另要求 settings 視窗的 `webContents`。
- MCP／protocol／HTTP 動作進入有界佇列，包含同名合併、容量上限與最小間隔。
- Settings 與 MCP `get_status` 共用 readiness、listener 狀態與診斷語彙；診斷必須移除使用者名、絕對路徑與媒體檔名，不包含音訊或模型內容。

## 5. 文件與開發環境

- `AGENTS.md` 是**所有** AI agent 的單一真相源（含工作流程與硬性邊界）。`CLAUDE.md` 與 `SKILL.md` 只作薄入口並指向 `AGENTS.md`，不複製完整規則；Cursor 技能載入器讀 `SKILL.md`，Claude 讀 `CLAUDE.md`，其餘 agent 直接讀 `AGENTS.md`。
- `README`、`ROADMAP`、`CONTRIBUTING`、`CODE_OF_CONDUCT`、`SECURITY` 以繁中為預設並提供英文版；內部維護文件只保留繁中（不另建英文平行檔，例如已刪除 `VRM_VRMA_COMPATIBILITY.en.md`）。
- `ROADMAP` 管未來與「現況」、`CHANGELOG` 管已完成；不另建平行計畫檔或獨立 `REVIEW.md`。
- 來源／授權摘要與上游評估水位寫在本檔 §1；不另建 `NOTICE.md`／`UPSTREAM_EVAL.md`。
- action-pack 契約寫在 [`CHARACTER_BEHAVIOR.md`](CHARACTER_BEHAVIOR.md)；Windows 實機驗收寫在 [`RELEASING.md`](RELEASING.md)。
- Settings「系統狀態動作槽」：有可播放 Idle／Speaking（或同名）時對尚未設定的鍵自動預選——**listening 槽預選綁到 idle**（無獨立 listening 系統動作）；使用者明確選「未綁定」（存成 `null`）不覆寫。使用者面向的 action-pack 說明與範例在 Settings 面板與 [`docs/examples/action-pack.example.json`](examples/action-pack.example.json)。
- 一般 Node／Electron／文件開發不要求 Visual Studio Build Tools。C++ helper 或本機 installer 才需 C++ toolchain；GitHub Windows runner 是正式 native 與 package gate。
- **支援的 Node 版本以 CI 為準（Node 24）**。Node 25 起內建 Web Storage 全域會覆蓋 jsdom 的 `window.localStorage`，`src/theme.test.ts` 在 Node 25 下會失敗；這是本機工具鏈限制，不是產品缺陷，本機請用 Node 24 跑 `npm run check`。

## 6. 依賴與合併自動化

- Dependabot 高權限 workflow 必須 fail closed：只信任 `dependabot[bot]`、`main` base 與 base commit 上的 policy，並綁定 head SHA。
- 只有 CI 直接覆蓋的開發工具與 GitHub Actions minor／patch 可 guarded auto-merge；runtime、打包、渲染、major 與未知更新保留人工審查。

## 7. 版本與 Release

- 完成可交付工作後直接 commit／push `main`，並以 SemVer 更新 package、lockfile 與 CHANGELOG。
- `1.0.0` 將已穩定的 Windows-only、local-first、loopback-only MCP、音量驅動口型與媒體授權邊界定為正式契約。進入 1.0 不等於虛構所有環境皆驗收完成：225% DPI、GUI／WASAPI／MCP 候選 smoke 有實機證據；100%／150% DPI、30% 角色、簽署／SmartScreen、完整 installer 生命週期與真實 exporter 樣本仍在 ROADMAP／release evidence 逐項標示部分驗證或未驗。
- `main` 可累積多個版號再批次 Release；不為空轉或無實質變更建立 tag。
- Release tag 必須精確指向可信 `main` tip。已發布 tag 不 force-update；目前不要求以 repository ruleset 保護 tag。
- 新 Release 成功且成為 Latest 後才清理舊 Release／tag；失敗時保留舊版。
- Windows GUI、簽署與真機 capture 在缺少桌面或密鑰時不阻塞可自動驗證的開發，但未驗項目不得宣稱完成。

## 8. 相容與品質證據

- 合成 fixture 用於穩定重現 parser、品質 gate 與 rollback；真實 exporter 結論必須有版本與合法樣本證據。
- 自動 workflow 綠燈不能取代透明視窗、DPI、系統匣、音效裝置、SmartScreen 與安裝生命週期的 Windows 實機驗收。
- 只有具體測試、build、GitHub 狀態或人工紀錄才能標記完成；相關模板與判定見 [`RELEASING.md`](RELEASING.md)「Windows 發行驗收」。

## 9. Schema 版本政策

- **Settings**（`settings-migration.cjs`）：目前 `schema_version`＝12。允許清單內舊版（1–11）讀取時遷移並寫回；不在清單者備份為 `settings.json.unmigratable-backup` 並回報 `unsupported_schema`。升版須加 migration 路徑與 fixture 測試。**備份失敗不得覆寫原檔**（2026-11-07）：不可遷移或讀不懂（損毀、被鎖定）的 `settings.json` 若連 `.unmigratable-backup`／`.unreadable-backup` 都寫不出來，`safeReadState` 回報 `persist_blocked`，settings-store 本次執行僅在記憶體運作、`writeState()` 不寫檔（連 `.tmp` 也不建），`getSnapshot()` 帶 `persist_blocked`／`persist_blocked_reason`、並在 log 留警告；下次啟動重新嘗試。取捨：變更在該次執行結束後會遺失，但使用者唯一一份資料不會被預設值取代。schema 10 起使用者 clip 可選存 `source_basename`，並支援更新顯示名稱／用途與跨動作搬移；schema 11 起新增 `unassigned_clips` 未分類片段池，磁碟檔名可為可讀 `{clip_name}--{id8}.vrma` 並與顯示名同步；schema 12 起保存待機池明確排除的動作 ID。
- **MCP tools／status**（`mcp-schemas.cjs`）：`tools_schema_version`／`status_schema_version` 隨工具契約變更遞增；成功與失敗皆回結構化 JSON。政策與相容說明見 [`INTEGRATIONS.md`](INTEGRATIONS.md)。
- **Packaged library／catalog**（`library-catalog.cjs`）：`schema_version` 必須精確等於 `PACKAGED_LIBRARY_SCHEMA_VERSION`（目前為 1）。不支援就地 migration；不匹配直接拒絕載入，避免半套 catalog 污染執行期。升版時改常數並同步 `library.json`／example／測試。
- **action-pack.json**：獨立 `schema_version`（見 `action-pack.cjs`）；匯入仍走 GLB／路徑／catalog gate，失敗項不覆寫既有動作；`purpose` 寫入對應 clip。

## 10. 動作↔VRMA 自動對應

- **A（已落地）**：action-pack 明示分槽＋`purpose`；狀態槽同名／類型預選（listening→idle）。這是產品正式「自動」路徑。
- **B（已落地、opt-in）**：檔名白名單／動作名前綴建議（`suggestVrmaAssignment`）；Settings「依檔名建議分槽」選檔後列出對應並確認才寫入；無匹配則略過，不新建動作。
- **C（明確不做）**：不以 VRMA 品質分數、骨架特徵、聊天畫面、情緒或音訊內容推斷應屬哪個動作。
- **關於「分析 VRMA 內容來判斷動作」**：現有 `vrma-quality` 只做**技術適配**（時長、接縫、死動作等）供匯入把關，**不能**可靠分辨 idle／speaking／招手等語意。要從骨架軌跡猜用途，不是再多幾個啟發式就能穩定跨 exporter；若硬做語意分類，本質上接近訓練／呼叫模型，等同在 app 內或外掛生成式 AI。產品邊界是**不在 VoxAvatar 內執行 LLM**；語意標註交給使用者、action-pack 或外部 agent（經 MCP 明示），不內建動作分類 AI。
- **離線整理允許，但不是產品分類器**：`scripts/vrma-curation.cjs` 只輸出 GLB／Humanoid 骨骼、運動量與品質等可驗證事實，並安全套用人工／外部 agent 審核過的改名 plan；它不產生語意標籤。正式對應仍須 action-pack 或 Settings 確認，流程見 [`CHARACTER_BEHAVIOR.md`](CHARACTER_BEHAVIOR.md)「離線 VRMA 整理流程」。
- 播放層維持同動作多 clip 隨機（避重複）；自動對應只解決「檔案進哪個動作」，不改播放挑選語意。

## 11. Settings 設定進度面板

- 必要項目未完成時，於各設定分頁上方顯示「設定進度」清單（含捷徑與複製診斷）。
- **必要項目完成後隱藏整塊面板**，避免「首次」常駐造成已就緒卻仍像未設定的誤解；診斷摘要改由 MCP 分頁提供複製入口。

## 12. 動作片段（VRMA）人工管理

- 使用者可在動作卡片上：加入／目錄匯入、預覽播放、重新命名顯示名稱、設定 `purpose`、排序、刪除、移至其他動作或未分類片段池。
- **未分類片段池**（schema 11 `unassigned_clips`）：可先匯入 VRMA 到池中，再拖曳或指定到動作；池內與已指定片段皆可批次設定 `purpose`。
- 磁碟檔名為 app-controlled 可讀 `{clip_name}--{id8}.vrma`（舊版 `{uuid}.vrma` 仍合法）；catalog／URL 資產 ID 永遠是 UUID。「改名」同步磁碟檔名與 `source_basename`（`{clip_name}.vrma`），不覆寫使用者原始匯入路徑。
- 不提供任意路徑寫回或覆寫使用者原始檔；語意分槽仍以 action-pack／手動指定／檔名白名單確認為準。

## 13. Native helper Event（exit 13）語意

- C++ `HelperExit::Event = 13`（音訊 event callback 建立失敗）與 WASAPI／Device／COM 分開。
- JS／Settings／MCP 使用獨立碼 `native_helper_event_error`；**不再**把 exit 13 摺進 `native_helper_wasapi_error`。
- `--emit-error 10|11|12|13` 僅供契約／self-test，**不**等同真實 HRESULT 或裝置失敗已驗。
- 真實 COM／WASAPI／Device／Event 失敗仍須有環境證據；見 ROADMAP「中期：等條件成立再做」。

### 附：上游分支（2026-08-22 一併比對）

上游 15 個分支、14 個不是 PR head。有實質內容的兩個都已在本 fork：

- `fix/mcp-update`（ahead 2）：動畫優先序與名稱更新（新增 `animation-action.ts`、
  `animation-priority.ts`，`CELEBRATE` 換成 `HAPPY`／`FINGER_GUN`）。本 fork 已有同名模組，
  `src/animation-catalog.ts` 也已是新的名稱集合，另外還多一層 `animation-playback-guard.ts`。
- `feat/modular-speaking`（ahead 7）：`electron/audio-activity-gate.cjs`、`library-catalog.test.cjs`
  等檔案本 fork 皆已存在。

其餘分支（`chore/*`、`docs/*`、`feat/settings`、`feat/ui-theme`、`codex/*`）落後 2–36 個 commit，
內容不是已進上游 `main`、就是 macOS 打包／文件，本 fork 不適用。


## 2026-08-29：上游檢查真的看 PR 與 issue 兩個面向

**決定**：`scripts/check-upstream-updates.cjs` 補上以 `gh <pr|issue> list --state all` 收集上游
PR 與 issue，結果併進報告、`needs_attention` 與 exit code；新增
`scripts/check-upstream-tickets.test.cjs`；workflow 的檢查步驟補 `GH_TOKEN`。baseline 既有的
`reviewedPrThrough` / `reviewedIssueThrough` 不動。

**理由**：那兩個欄位早就寫在 `scripts/upstream-baseline.json` 裡，但**沒有任何程式讀它們**——
檢查器只比對 `reviewedThrough`。PR 與 issue 不是「查過沒發現」，是根本沒查，而每週的排程報告
長得跟查過一樣綠。艦隊層級問題，見 `SanHsien/repo-fleet-ops` 的 `docs/INCIDENTS.md` 第十條
（24 個 fork 裡 21 個都這樣）。

三個性質，缺一不可：

- **`--state all`**：只查 open 看不到「開了又關、沒有合併」的項目。已合併的遲早會經由 commit
  抵達，被關掉的永遠不會——而那正是「上游拒收、但可能對本 fork 有價值」的一類。
- **`gh` 失敗時回 `null` 不回 `[]`**，報告寫 Not checked，並讓 `needs_attention` / exit 2
  **fail closed**。「沒查到」和「沒有」在綠色報告裡長得一樣，只有一個是真的。
- **`GH_TOKEN`**：`gh` 在 Actions 裡沒有憑證就列舉不到，配上 fail closed 會讓紅燈的意思變成
  「檢查器壞了」而不是「上游有東西」。

**證據**：`npm run test:node` → 350 passed（新增 10 條契約測試）；`npm run lint` 0 errors；
實跑檢查器 exit 0，報告多出兩節——PR 停在 `#65` 之後有 **2 筆**、issue 停在 `#57` 之後有 **3 筆**
待 triage。移植前那 5 筆一律不會出現在報告裡。

**觸發條件**：逐筆讀完那 5 筆並把理由寫進本檔之後，才推進 baseline 的兩個數字。


## 2026-08-30：上游三個 commit／兩個 PR／三個 issue 的逐筆判定

commit 水位 `da2545b` → `507ad14`；PR 水位 65 → 69；issue 水位 57 → 67。

### 採用（移植做法）：視窗被拖出畫面就回不來（上游 `1dcb08e` / PR #64 / issue #63）

**本 fork 的實際缺陷**：`electron/main.cjs` 的 `voxavatar:move-window` handler 直接把 renderer
傳來的座標交給 `setPosition`，**沒有任何夾限**；而 `positionWindow()` 只在 `ready-to-show`
時呼叫一次，本 fork 也**不持久化視窗位置**。所以把角色拖到所有螢幕之外，畫面上就沒有東西
可以再瞄準，唯一的救回方式是重開程式。

**移植的是演算法不是 diff**：上游新增 `electron/window-bounds.cts`，而本 fork 明確不採用上游的
TypeScript／`.cts` 遷移（見本檔 2026-08-23 節）。改寫成 `electron/window-bounds.cjs`，
`clampWindowPosition()` 的邏輯照採：每個工作區都納入判斷（住在第二台螢幕的視窗用它所在那台
衡量，不會被夾回主螢幕）、比邊界還小的視窗不要求整條邊重疊、拿不到任何工作區時照原樣移動
（寧可移到要求的位置，也不要在無法推理的螢幕拓撲上把拖曳吞掉）。

**測試**：`electron/window-bounds.test.cjs` 八條，每一條釘一種「拖不出去」的情況，含雙螢幕與
小於邊界的視窗。`npm run test:node` 全過。

**已知限制（照抄上游的註解）**：留下的那條邊不保證拖得回來——剪影穿透模式下它可能是透明像素、
按下去會穿透過去，那種情況要靠系統匣。

### 已涵蓋：角色大小下限（上游 `6204ec6` / PR #68 / issue #66）

上游把 `MIN_CHARACTER_SIZE` 從 `0.7` 降到 `0.4`。**本 fork 的
`electron/settings-store.cjs:53` 已經是 `0.3`**，比上游的新下限更寬。沒有可引用的內容。

**觸發條件**：上游若之後把下限降到 0.3 以下，再回來比對。

### 候選（未實作）：游標互動（上游 `507ad14` / PR #69 / issue #67）

上游加了兩件事：**抓取游標**（滑到視窗上變成張開的手、手勢中變成握拳；用 `grab` 而不是
`pointer`，因為拖曳是轉鏡頭、Alt+拖曳才是移動視窗，兩者都不是點擊）與**視線跟隨**
（眼睛追游標，頭部部分跟隨，游標移動快的時候轉幅更大）。

**本 fork 確實缺這兩項**（實查）：`grep -rn "cursor" src/components/Scene.tsx src/App.tsx` 0 命中；
`lookAt` 只出現在 `Scene.tsx:136` 的 `camera.lookAt(framing.target)`，是鏡頭構圖不是角色視線。
本 fork 的 VRM 表情目前只用在 lip-sync 與眨眼。

**為什麼這輪不做**：這是一次 fork 端的功能實作，不是 cherry-pick——上游動的是
`electron/*.cts`（本 fork 不採用該遷移）加上它自己的 renderer 結構，而本 fork 的
`Scene.tsx` 已經有自己的 raycaster／drag／passthrough 實作，兩邊的 pointer 事件流程不同。
與本 fork 邊界（Windows-only／本機優先／不外傳）不衝突，值得做。列入候選，與先前
`#46／#49／#50／#54` 的「動作↔表情綁定」同一類。

**觸發條件**：安排 fork 端 UX 工作時一併實作；上游若之後把這段抽成與 renderer 無關的模組，
再評估直接移植。

### issue 面向

`#63` 與 `#66` 已由上述兩筆處置（前者採用、後者已涵蓋），兩個 issue 上游都已關閉。
`#67` 仍 OPEN，對應上面的候選項。issue 水位推進到 67。

## 2026-11-14：原生 helper 改用 `/utf-8` 編譯；Electron 45 打包版部分實機驗收

- **本機打包失敗的根因**：`native/windows/VoxAvatarAudioListener.cpp` 有中文註解（第 60、149 行），`cl.exe` 沒有 `/utf-8` 時用系統 ANSI 碼頁讀原始碼；繁中 Windows（CP950）上註解吃掉換行，從第 159 行起一連串 C2059／C2143，`npm run dist:windows` 失敗。CI 的英文 runner 不會遇到。`scripts/build-native.cjs` 加 `/utf-8`，`scripts/build-native.test.cjs` 新增一條測試釘住這個旗標（拿掉旗標時兩條測試都紅）。
- **打包**：修正後 `npm run check`（44 個檔、159 項測試）、`npm run assets:release`、`npm run dist:windows` 全過；產出未簽署的候選安裝檔（`package.json` 仍是 1.0.7，所以檔名是 1.0.7）。
- **實機（維護者主機，225% 縮放）**：以下是本機打包、未簽署候選檔的結果，不能取代正式資產的 `docs/release-evidence/v<版本>/windows-smoke.md`；發版時要對 Release 產物重驗。
  - 一般使用者權限靜默安裝，覆蓋既有 1.0.6，exit 0；升級前後使用者資料夾的設定、模型與動作檔案逐檔比對相同。
  - 啟動後顯示設定的預設模型 `avatar-sample-b`，Idle 動作播放中；MCP `/health` 回 `ok: true`；`tools/list` 列出六個工具；`list_animations` 回 12 個可播動作；`play_animation`（`happy`）畫面確實換成對應姿勢；`control_window` 隱藏後視窗清單沒有它，再顯示後回來；`get_status` 回模型已設定、視窗可見。
  - 原生 listener 單獨以 `--pid` 擷取一個循環播放音效的行程，回報 0.7～0.8 的音量，代表用 `/utf-8` 編出來的 helper 能正常擷取。
  - **未通過／未驗**：app 內口型一直是 `no_output`（歷史觀察；行程選擇規則見下節）；系統匣、100%／150% DPI、移除、SmartScreen 本輪沒做。

## 2026-11-14：播放行程比對與環境覆寫的優先序

**決定**：process pattern 只比對行程名稱與執行檔路徑，不比對命令列參數。
`VOXAVATAR_TARGET_PROCESS_PATTERN` 在選擇 listener 前生效，優先於所有儲存的來源模式，
包含 `output` 與 `external`；環境覆寫存在時改走指定行程擷取，不啟動 `--output`。
相同的環境與 pattern 用於後續 discovery。helper 接收選定的 `--pid`，不負責解析 pattern。

**理由**：啟動腳本、終端機或其他應用程式的命令列可能提到 Codex／ChatGPT 或自訂播放程式，
但本身沒有播放音訊。把它們當成目標後，最小 root PID 與 sticky 選擇會持續監聽錯誤的行程。
另外，只在 pattern 解析時處理覆寫，會被更早的 `output`／`external` 分流跳過。

**限制**：多個真正符合的 root 仍先取最小 PID，之後保持原 PID，直到它離開候選集合；
這不是依音量挑選來源。需鎖定特定播放程式時，使用設定頁的指定應用程式或唯一的執行檔 pattern。
只出現在命令列參數的名稱不再作為來源識別，因此靠參數辨識的來源會失去自動偵測：
例如瀏覽器 PWA 的 `msedge_proxy.exe --app=https://chatgpt.com`，以及共用 `node.exe` 的 CLI。
瀏覽器／PWA 應在設定頁指定實際播放音訊的應用程式，或使用唯一的執行檔 pattern；
共用 `node.exe` 的 CLI 也需指定播放應用程式，或改用可唯一辨識的執行檔路徑。
相同執行檔承載多個網站、PWA 或 CLI 時，pattern 無法再用網址或命令列參數區分它們。
`ready` 只表示擷取初始化，靜音時的 `no_output` 不代表覆寫失效；應核對除錯訊息中的選定 PID。
已運行的 app 不會取得其他終端機後來設定的環境變數，測試前必須完整結束 app，再從設定變數的終端機啟動。

helper 的打包位置維持 `resources/native/win32/voxavatar-audio-listener.exe`；
音量維持逐行 JSON 的數字 `level`，由 main 解析後驅動角色狀態。
`VOXAVATAR_DEBUG=1` 可在本機查看候選 root、選定 PID、pattern、helper 路徑與參數；
這些詳細資料不加入 MCP 回傳。實機操作步驟見 [`RELEASING.md`](RELEASING.md)「播放來源與口型追查」。

## 2026-11-14：DPI 實機驗收（100%／150% 以 Chromium 縮放旗標，225% 為系統實際縮放）

- **環境**：維護者主機 3840×2160，系統縮放 225%（`GetDpiForSystem` 回 216）。候選檔是本日第二個本機打包、未簽署的 1.0.7（含口型與 protocol 修正的那個）。
- **做法**：225% 直接以系統縮放啟動。100%、150% 沒有改 Windows 顯示設定，改用 Electron／Chromium 的 `--force-device-scale-factor=1` 與 `=1.5` 啟動，再以第二實例 `--settings` 開設定頁，用 agent-desktop 截取設定視窗與角色視窗。
- **結果**：三種倍率下設定頁的側欄、模型卡片、按鈕、下拉選單、輸入框與右側即時預覽都完整可見，內容區超出高度時出現捲軸，沒有阻擋操作的裁切；角色視窗的模型完整顯示在視窗內、沒有被切掉。設定視窗的實體尺寸依倍率縮放（100% 為 1180×780、150% 為 1770×1170）。
- **限制**：旗標只改 Chromium 的裝置縮放比，不會觸發 Windows 的 DPI 變更事件，也不涵蓋執行中切換縮放、多螢幕不同縮放或視窗跨螢幕移動。這些情境歸 ROADMAP「補完實機矩陣」那列，不屬於發版檢查；發版時對正式資產重跑的只有 225% 實機與 100%／150% 旗標模擬。`RELEASING.md`「100%、150%、225% DPI 的設定頁與預覽沒有阻擋操作的裁切」是單一勾選項，本次不勾；發版時在 `windows-smoke.md` 把 DPI 記為「部分」（225% 實機、100%／150% 以旗標模擬，實際系統縮放 100%／150%、執行中切換與多螢幕未驗）。

## 2026-11-14：暫不申請 SignPath Foundation 免費簽章

**背景**：SmartScreen／publisher 驗收需要 code signing 憑證，維護者不打算付費購買。開源專案可申請 [SignPath Foundation](https://signpath.org/) 的免費簽章（憑證發給 SignPath Foundation，publisher 顯示為該基金會）。

**盤點（對照 [signpath.org/terms](https://signpath.org/terms)，2026-11-14 讀取）**：

- **元件授權**：條款要求「所有元件」採 OSI 認可授權、不得含專有元件。程式碼是 MIT；但安裝檔附帶的 4 個 VRM（VRoid AvatarSample A／B／C、つくよみちゃん公式3Dモデル タイプA）各依自己的使用條款，允許再散布但不是 OSI 授權（見 [`ASSET_LICENSES.md`](../ASSET_LICENSES.md)）。13 個 VRMA 是 CC0，風險較低但也不是 OSI 授權。
- **聲望**：條款寫明可直接下載執行的程式需要「可查證的聲望」。`gh repo view` 當日為 2 star、0 fork。
- **來源**：程式碼衍生自 `xikhar/persona`（MIT），repo 不是 GitHub fork；條款要求簽章團隊維護所有原始碼，審核方怎麼認定不確定。
- 其他條件（公開 repo、OSI 授權的程式碼、Release workflow 由 CI 建置、有移除流程、本機優先不外傳資料）大致符合。

**決定**：照現狀送件很可能被拒，而條款明說不接受爭論，所以暫不申請，也不為了符合條件而把 4 個 VRM 移出安裝檔（新使用者會沒有預設角色）。安裝檔維持未簽署，`docs/release-evidence/` 的 `NotSigned` 標示不變。

**重新評估的條件**：專案聲望明顯提高（star、下載量或外部引用），或安裝檔改為不附非 OSI 授權的模型時。申請表在 [signpath.org/apply](https://signpath.org/apply)，送件與帳號（含 MFA）由維護者本人處理。

## 2026-11-21：Electron 45 打包候選檔實機驗收（續）

- **候選檔**：`main` `7b0bdce`（Electron 45.2.3）本機 `npm ci`、`npm run check`（Node 393、renderer 159 項全過）、`assets:release`、`dist:windows` 產出的 `VoxAvatar-1.0.7-windows-x64-setup.exe`，191,183,349 bytes，SHA-256 `22092c80dd654dc4a52614963956cdddac39a492c7182950a0e7478ce1d2427a`，`Get-AuthenticodeSignature` 為 `NotSigned`。仍是本機候選檔，不能取代發版時對 Release 產物做的 `windows-smoke.md`。
- **環境**：維護者主機（實體機），Windows 11 Pro build 26300.10075，x64，單螢幕 3840×2160、系統縮放 225%，RTX 3060。由 Claude 代為操作：視窗以 agent-desktop 的 UI Automation 語意操作，狀態以 MCP、HTTP、登錄與檔案雜湊讀取，沒有實體滑鼠輸入。
- **安裝與生命週期（通過）**：互動精靈不要求管理員權限，安裝模式預設「僅為我安裝」，安裝目錄可改；以同版本覆蓋 11-14 候選檔，完成頁取消「執行 VoxAvatar」後 app 沒有啟動，Uninstall 登錄為 1.0.7，開始功能表與桌面捷徑建立；userData 的 `settings.json`、`Preferences`、`Local State` 雜湊不變。
- **Protocol 重驗（通過）**：`RELEASING.md` 第 1–4 步都做了。首次啟動前 command 已指向安裝目錄、`URL Protocol` 存在，啟動後不變；`voxavatar://hide`／`show`／`toggle` 依序讓 `get_status` 回報 hidden／visible／hidden／visible。含空白的自訂目錄與預設目錄各安裝、啟動、結束後 `/S` 移除：`voxavatar` 鍵、安裝目錄、Uninstall 登錄、開始功能表與桌面捷徑都消失，userData 保留。command 改成同目錄其他執行檔、相同前綴的另一目錄（`VoxAvatar2`）、多一個參數時，`/S` 移除後鍵與值原樣保留；鍵不存在時移除照常成功。第 4 步在維護者帳戶做（沒有建立專用測試帳戶），每個變體結束後刪除測試寫入的鍵，最後重新安裝寫回正確 command。
- **核心桌面流程**：
  - 通過：以 `--user-data-dir` 指向空目錄模擬全新 userData，首次啟動顯示 AvatarSample_A；B、C、つくよみちゃん逐一「設為預設」後，角色視窗換成對應模型。匯入合法 VRM（內建 AvatarSample_A 的副本）並設為預設，重啟後仍載入。
  - 通過：MCP `play_animation` 逐一播放 12 個可播動作，皆回 `played: true`，`airplane` 截圖姿勢正確；以範本建立 `wave-hello`，加入合法 VRMA（內建 CC0 `success-cheer.vrma` 的副本）後可播放，畫面出現對應姿勢。
  - 通過：待機池預設勾選所有非說話動作，「說話」列停用；取消 `walk` 後 `idle_pool_excluded_animation_ids` 為 `["walk"]`，重啟後保留。
  - **失敗（低風險）**：損壞檔、沒有 VRM extension 的 GLB、VRMA 改名為 `.vrm`、210 MB 檔都被拒絕，library 不變；但內容合法的 VRM 改名為 `.glb` 後，在檔案對話框輸入完整路徑即被匯入。根因：`copyValidatedGlbFile`（`electron/settings-asset-validation.cjs`）把來源先複製成以預期副檔名結尾的暫存檔，再對暫存檔呼叫 `validateGlbFile`，所以第 13 行的副檔名檢查看不到來源副檔名。VRMA 匯入走同一個函式，推定相同，未實測。
  - 未驗：透明區點穿、左鍵拖曳、滾輪縮放、中鍵旋轉、角色右鍵選單都需要實體滑鼠。本輪 12:59 前後偵測到不是本次操作的輸入，依操作規則停止實體輸入；agent-desktop 的拖曳也不支援中鍵。系統匣與 DPI 沿用 2026-11-14 結果，本輪未重跑。
- **語音與 MCP**：
  - 通過：`/health` 回 `ok: true`；`tools/list` 列出六個工具；`list_animations`、`play_animation`、`control_window`（hide／toggle）、`get_status` 成功；不存在的動作回 `animation_not_playable`。
  - 通過：預設來源啟動後 `listener` 為 `capturing: true`、`no_output`。以 `VOXAVATAR_TARGET_PROCESS_PATTERN=unique-player` 啟動時為 `target_missing`；播放程式（改名的系統 PowerShell，播放約 −28 dBFS、5 秒的 440 Hz 測試音）啟動後，除錯輸出的 `selectedPid` 等於播放程式 PID，helper 位於安裝目錄 `resources/native/win32/`、參數只有同一個 `--pid`；播放中 `voiceState` 為 `speaking`，停止約 8 秒後回到 `idle`。
  - 通過：helper 暫時改名後啟動，`get_status` 為 `missing`、`Native listener helper is missing.`（設定頁的提示未看）；檢查完已改回，雜湊與建置產物一致。
  - 通過：同一個 MCP session 在新增動作、加入片段與刪除動作時各收到一次 `tools/list_changed`，`play_animation` 的描述隨之加入、移除 `wave-hello`。
  - 通過：非 loopback Host 回 403；未允許的 Origin 在 `/mcp` 回 403、在 `/events` 回 404；70 KB body 回 413；未知 `type`、不合法動作名、缺欄位的 state 回 422；壞 JSON 回 400；`text/plain` 回 415。合法事件與允許的 localhost Origin 回 202。
  - **發現**：機器忙碌時（CPU 約 96%、約 690 個行程），`listPlatformProcesses` 的 PowerShell 查詢實測 2.8～11.9 秒，超過 `electron/process-discovery.cjs` 的 5 秒 timeout，listener 連續回報 `launch_failed`，錯誤文字是整段 PowerShell 命令列；同一實例觀察約 20 秒沒有恢復，重新啟動後回到 `no_output`。
  - 未驗：在設定頁選定實際播放語音的 ChatGPT／Codex（`RELEASING.md`「播放來源與口型追查」第 5 步）。
- **其他發現**：
  - app 在系統匣執行時執行 `Uninstall VoxAvatar.exe /S`：app 被關閉，但安裝目錄、Uninstall 登錄、protocol 鍵與捷徑全部留著，啟動的程序回傳 0。完整結束 app 後再執行即正常移除。可重現兩次（一次是強制結束後仍有殘留行程時）。
  - 匯入錯誤訊息顯示為「Asset does not declare the required `<asset>` extension.」：`src/listener-status-copy.ts` 的遮罩規則把 `.vrm` 本身當成檔名換掉，使用者看不到是哪種副檔名。**已修**：`redactDisplayText` 的檔名規則改為前綴至少一個字元，單獨的副檔名 token 不再被遮；`validateGlbFile` 的訊息改為 `Expected a .vrm file, got .glb.`（收到的副檔名只回顯 `.[a-z0-9_-]{1,12}`，其餘寫 `an unrecognized extension`、沒有副檔名寫 `no extension`）。完整路徑與使用者名稱的遮罩不變。
  - 測試前安裝目錄的檔案是 11-14 候選檔，但 Uninstall 登錄寫「VoxAvatar 1.0.6」，成因不明，無法重現；本輪安裝後為 1.0.7。
- **未驗（需維護者）**：SmartScreen 與 publisher（需簽章，見 ROADMAP 簽署列）；從上一個受支援版本（正式 v1.0.7）升級（本機沒有正式安裝檔；2026-11-14 已驗 1.0.6 升級）。
- **安裝狀態**：測試結束時安裝的是本次候選檔（同為 1.0.7，Electron 45.2.3）。理由：與之前安裝的 11-14 候選檔同版號、由較新的 `main` 建置，且上面的檢查就是對它做的；userData 未變動，安裝前備份保留在本機。

## 2026-11-21：實機驗收三項缺陷的修正

上一節找到的三項問題，維護者決定在下一版之前全部修掉。

### 匯入只認來源檔名的副檔名

- **根因**：`copyValidatedGlbFile`（`electron/settings-asset-validation.cjs`）先把來源複製成以預期副檔名結尾的暫存檔，再驗暫存檔，`validateGlbFile` 的副檔名檢查因此永遠通過。
- **決定**：複製前先對**來源**呼叫 `validateGlbFile`，複製後對暫存檔再驗一次（防止驗證與複製之間檔案被換掉）。副作用是超過 200 MB 或內容不合格的檔案不再先寫進素材目錄。VRMA 走同一個函式，一併修正。
- **驗證**：`electron/settings-asset-validation.test.cjs` 新增 5 條，修正前 3 條失敗（VRM／VRMA 改名被接受、210 MB 檔先被複製）。沒有在打包版的檔案對話框重做。

### 行程查詢變慢時 listener 不再卡住

- **根因有兩個**。(1) `listPlatformProcesses` 的時限是 5 秒，低於忙碌時的實測值。(2) `NativeProcessAudioListener.poll` 在查詢失敗時一律回報 `launch_failed`；若當時已有擷取中的 helper，下一次查詢成功會走「目標沒變」的分支，那個分支不回報狀態，`launch_failed` 就一直留到有聲音為止。上一節看到的「約 20 秒沒有恢復」是哪一個造成的，當時沒有記錄可以分辨；兩個都修了。
- **決定**：時限改為 20 秒。查詢失敗時不拆任何東西：有擷取就維持原狀態、不回報錯誤；沒有擷取才回報 `launch_failed`。之後每次輪詢都重試，間隔 ×1.5 拉長到上限 10 秒（原本是縮回最短 1.5 秒，會對已經過載的機器加壓）。錯誤文字只剩三種固定短句，原始錯誤留在 `cause`，不進狀態。
- **不新增 listener 狀態**：查詢失敗仍用 `launch_failed`。新增狀態要動 MCP schema 與設定頁文案，這次不值得。
- **驗證**：`process-discovery.test.cjs` 與 `native-process-audio-listener.test.cjs` 各新增 3 條，修正前 6 條全失敗。慢查詢用「時限短於所需時間就丟出 `execFile` 逾時錯誤」的假 PowerShell 模擬，沒有在真正忙碌的機器上重跑打包版。

### app 執行中的 `/S` 移除

- **結束碼為什麼是 0**：NSIS 的移除程式把自己複製到 `%TEMP%~nsu.tmpUn_A.exe`、啟動複本後立刻結束，結束碼固定是 0。真正的移除在複本裡；實測複本的結束碼是 2（腳本中止）。這是 NSIS 的設計，改不了，所以 `RELEASING.md` 改為只看登錄與目錄判定。
- **根因**：electron-builder 內建的檢查（`allowOnlyOneInstallerInstance.nsh` 的 `_CHECK_APP_RUNNING`）強制關閉 app 後只再查兩輪，還查得到就 `Quit`。被強制關閉的 Electron 行程不會立刻從行程清單消失：本機實測 `taskkill /F` 3 秒內回報成功，四個行程卻各剩一條執行緒，分別在 21、58、69、104.5 秒後才消失，這段期間執行檔仍被鎖住。內建檢查的行程查詢走 WMI（PowerShell CIM 或 `tasklist`），同一時間每次要 16～30 秒。另外，從 PowerShell 7 啟動移除程式時，內建的 PowerShell 可用性探測（`Get-ExecutionPolicy -Scope Process`）實測回傳 1（推定是繼承的 `PSModulePath` 讓 5.1 載不到該指令，未進一步查證），改走 `tasklist`／`taskkill` 那條路；兩條路的等待次數相同。
- **決定**：在 `build/installer.nsh` 定義 `customCheckAppRunning` 取代內建檢查，安裝與移除共用。順序是：以 `VoxAvatar.exe --quit` 要求 app 自行結束 → 每 500 毫秒用 nsProcess（直接讀行程清單，不經 WMI）查 `VoxAvatar.exe` 與 `voxavatar-audio-listener.exe` → 每 10 秒對還在的行程強制關閉一次 → 最多等 180 秒；逾時在靜默模式以結束碼 2 中止，互動模式詢問重試。
- **`--quit`**：新增 `electron/quit-request.cjs`。第二個實例帶 `--quit` 時，執行中的實例結束；沒有執行中的實例時，該程序不建立視窗直接結束。argv 內有 `voxavatar:` 開頭的參數時一律不當成結束要求，連結不能關掉 app。這是安裝程式用的參數，不列入 `INTEGRATIONS.md` 的對外介面。
- **取捨**：nsProcess 只比對執行檔名稱，不看路徑與使用者，所以另一個目錄的 `VoxAvatar.exe`（例如 `release/win-unpacked`）也會被關閉。內建檢查在 `tasklist` 那條路同樣只比名稱。為了比對路徑而回頭用 WMI，就會把這次的問題帶回來。
- **實機驗證**（同一台機器，候選檔 191,182,194 bytes，SHA-256 `82bcf2d841d19dd3aa3f51d401da809307c30925fb04e9f4061ab0dcfbf9f4de`，由本次修正的工作目錄建置，未簽署；app 由檔案總管啟動，測試腳本只持有 `Un_A` 的 handle）：
  - 修正前：stub 0、複本 2，安裝目錄、Uninstall 登錄、protocol 鍵、開始功能表捷徑全部留著。
  - 修正後：stub 0、複本 0，上述四項全部消失，`settings.json` 保留。從啟動移除到行程全部消失約 79 秒。
  - app 執行中 `/S` 覆蓋安裝：結束碼 0，97 秒，完成後 app 已結束、protocol command 指向安裝目錄。
  - 沒有實例時執行 `VoxAvatar.exe --quit`：沒有留下行程。
  - userData：`settings.json`、`Preferences`、`Local State` 雜湊與測試前相同；只有 Chromium 自己的 `DIPS` 資料庫因為 app 啟動過而改變。
- **未驗**：要求結束之後，app 是自己結束的還是在第 10 秒被強制關閉的，這次的紀錄分不出來（兩種情況最後都會完成移除）。互動模式的對話框、「所有使用者」安裝、180 秒逾時那條路都沒有實跑。
- **安裝狀態**：測試結束時安裝的是上述候選檔（1.0.7），app 未執行。

## 2026-12-09 Dependabot 告警：tar 以 overrides 升到 8.x

- **告警**：tar（#36–#45，8 高 1 中）全來自開發期依賴鏈 `electron-builder → app-builder-lib → @electron/rebuild → node-gyp 12.4.0 → tar 7.5.22`，修補版本是 7.5.24／8.0.0，而 7.x 線上沒有涵蓋全部告警的版本。
- **決定**：`package.json` 的 `overrides` 加 `"tar": "^8.0.2"`，鎖檔重新產生後解析為 tar 8.1.5（需要 Node >=22，本專案 engines 已是 `^24.15.0 || >=26`）。node-gyp 13.x 本身就依賴 `tar ^8.0.2`，所以這是上游自己的方向。
- **驗證**：`npm run lint`、`docs:check`、`npm test`（161 項 renderer 與全部 node 測試）通過。tar 只在打包時 node-gyp 重建原生模組用，測試不經過它；打包本身這次沒有重跑。
- **未處理**：minimatch #30（中、dev 期 DoS，要求 >=11.0.1）。eslint 10 與 typescript-eslint 綁 minimatch 10.x，強制升 11 會跨主版本，風險大於收益；它只吃我們自己寫的 glob，保留開啟。

## 2026-12-26 上游 PR #74、#75 與 issue #73

- **#73／#74（行程清單在 Big5 等代碼頁讀不出來）**：本 fork 已有同樣的修正，不需移植。`electron/process-discovery.cjs` 在查詢前設定不帶 BOM 的 UTF-8 輸出；上游用的 `[System.Text.Encoding]::UTF8` 會帶 BOM，所以保留本 fork 的寫法。
- **#75（更新有警示的正式依賴）**：只改上游的 `package-lock.json`。本 fork 的鎖檔由自己的 Dependabot 與 `deps:freshness` 處理，不採用。
- 水位：commit `ffd5cb0` 不變（上游 `main` 沒有新提交）；PR 72 → 75；issue 67 → 73。

## 2026-12-26：`minimatch` 警示修正（取代先前的延後）

`overrides` 只把 `minimatch` 9.x（`@electron/universal`）與 10.x（`app-builder-lib`）換成 11.0.27。3.x、5.x 不在公告範圍（GHSA-g3hv-75wg-m249 是 7.0.0 以上），也不相容，所以不動；2026-11-04 失敗是因為連 3.x 一起換。

- 這兩個使用者只用 `minimatch`、`Minimatch` 兩個具名匯出，11 版都還有。
- `npm run check` 通過（412＋161 項）；`electron-builder --win --dir` 實際打包成功。
- 什麼時候移除：`electron-builder` 自己改用 `minimatch` 11。

## 2026-12-30：減少不必要的 Actions 執行

維護者有其他 repo 因為推送時執行太多流程而被 GitHub 停用 Actions。本 repo 改為：只改維護紀錄的推送不跑 CI，只改文件的推送不跑 CodeQL。PR、排程與手動執行不變，所以必過檢查不受影響。維護紀錄的連結由推送前的本機檢查把關。

**重審條件**：文件類修改弄壞檢查卻沒被發現時。
