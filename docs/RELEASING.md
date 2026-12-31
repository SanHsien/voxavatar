# 發行 VoxAvatar

VoxAvatar 只從可信 `main` 的 `v{package.version}` tag 建立 Windows GitHub Release；workflow 位於 `.github/workflows/release.yml`。

## 批次政策

`main` 可累積多次 SemVer bump 與 CHANGELOG 條目，不必每次都建立 tag。只有準備提供可下載版本時才 batch cut；禁止空轉 Release。Windows GUI／簽署缺口不阻塞其餘開發，但未驗項目不得宣稱完成。

## 發行前

- 工作樹乾淨，`HEAD` 與 `origin/main` 同步。
- `package.json`、lockfile 與 CHANGELOG 版號一致。
- 打包媒體通過 [`ASSET_LICENSES.md`](../ASSET_LICENSES.md) 與 manifest gate。
- 簽署 Release 時，GitHub `release` environment 已提供 `WIN_CSC_LINK` 與 `WIN_CSC_KEY_PASSWORD`。

```powershell
npm ci
npm run check
npm run assets:release
```

一般環境不必安裝 Visual Studio Build Tools；GitHub Windows runner 是正式 native build、self-test 與 NSIS gate。本機已有 C++ toolchain 時可額外跑 `npm run native:build`、`npm run native:test`、`npm run dist:windows`。

## 建立版本與 tag

```powershell
npm version 0.13.0 --no-git-tag-version
# 更新 CHANGELOG 後：
git add package.json package-lock.json CHANGELOG.md
git commit -m "chore: release v0.13.0"
git tag v0.13.0
git push origin v0.13.0
git push origin main
```

必須先推 tag、再推 `main`：當 `main` tip 已有相符的 `v{version}` tag 時，main push 才觸發打包。也可在 main 上手動 dispatch：

```powershell
gh workflow run release.yml --repo SanHsien/voxavatar --ref main -f tag=v0.13.0
```

Workflow 會確認 workflow、遠端 main、tag 與 package version 指向同一 SHA，再固定 checkout 該 commit；publish 前再次確認 tag 未移動。已發布 tag 不得 force-update，目前不要求 tag protection ruleset。

## Workflow 與產物

1. 驗證 tag、package version 與資產授權。
2. 在 Windows 執行 `npm run check`、native build／self-test 與 NSIS 打包。
3. 上傳 installer 與 `SHA256SUMS.txt`。
4. 建立 published、non-draft、non-prerelease、Latest Release。

## 發布後驗證

```powershell
gh release view v0.13.0 --repo SanHsien/voxavatar --json url,isDraft,isPrerelease,targetCommitish,assets
gh api repos/SanHsien/voxavatar/releases/latest
```

完成條件：Latest 指向相同 tag；tag 與 Release target 可追到預期 main commit；installer 與 checksum 非空；下載後 SHA-256 相符；依下方「Windows 發行驗收」完成可執行的安裝與 GUI smoke。只有 tag 或 workflow 綠燈不算完成。

新版 Release 成功且成為 Latest 後，才刪除其餘舊 Release／tag；失敗則全部保留。刪除舊 tag 是版本清理，不得把既有 tag 移到另一個 commit。

發布工作尚未完成，直到以下收尾全部處理：

- 下載正式 installer 與 `SHA256SUMS.txt`，核對 GitHub digest、本機 SHA-256、檔案大小與 Authenticode／PE Certificate Table。
- 新增或更新 `docs/release-evidence/v{version}/`，同步 README 與 CHANGELOG 的 Latest／已驗／未驗狀態，並更新 [`ROADMAP.md`](../ROADMAP.md)（及其英文版）「現況」的快照（版號、日期、查證的 commit）、刪掉已完成的近期項目。
- 本輪若使用本機 VRM／VRMA 來源，依實際策展結果整理來源目錄，並重新核對數量、SHA-256 與品質報告；不把私人絕對路徑或未授權媒體提交到 repo。
- 完成上述項目後再宣告 Release 收尾；**發布後補證據與整理本機來源仍屬剛發布版本，不得只為這些動作另建下一個 patch 版號**。若 tag 已建立，必要的證據／文件修正可另 commit 到 `main`，但 `package.json` 維持該發布版號。

## 輔助證據

- `npm run baseline:bundle`：renderer bundle 對照。
- `npm run evidence:manifest`：建立 release-evidence 的機讀 `manifest.json` metadata 模板；人工 smoke 另依本檔「Windows 發行驗收」填寫。
- `npm run sbom`：從 lockfile 產生 production dependency SBOM，預設寫入 `release/sbom.json`。

這些腳本只用 Node 內建模組；模板或 runner 結果不能取代真實桌面證據。

## Windows 發行驗收

GitHub Actions 能證明程式可在乾淨 Windows runner 編譯、測試與打包，但不能證明真實桌面的音效裝置、透明視窗、系統匣、SmartScreen 或安裝／移除體驗。每個準備宣稱「已完成實機驗收」的版本都依本節執行。

### 證據檔案與範圍

記錄放在 `docs/release-evidence/v{version}/windows-smoke.md`。不得提交使用者名稱、絕對路徑、VRM／VRMA 原檔、憑證、音訊、對話或其他私人內容；截圖先裁切或遮蔽。

用 `npm run evidence:manifest -- --version <version> [--installer-name …] [--installer-sha256 …] [--installer-size …] [--smoke-md] [--no-installer] [--ci-pass] [--sha …]` 建立機讀的 `manifest.json`，可選 `windows-smoke.md` 骨架。`--no-installer`（tip）時 `tag` 預設為 `null`，除非顯式傳 `--tag`。可用 `npm run evidence:verify` 對照 GitHub digest／SHA256SUMS／NotSigned 標示；`evidence:pe` 讀 PE Certificate Table（空＝NotSigned 機器證據，≠ SmartScreen）。每個版本只保留實際執行結果；無法執行的項目寫「未驗」與原因，不可預先勾選通過。證據目錄不是 installer、log dump 或私人媒體的保存位置。

至少記錄：

- VoxAvatar tag、commit SHA、installer 檔名、大小與 SHA-256。
- Windows edition／version／build、x64、顯示縮放與 GPU。
- installer Authenticode 狀態；未簽署即明記 `NotSigned`。
- 使用的測試素材只記可公開的來源、授權與格式，不提交原檔。
- 每項測試的通過／失敗、觀察結果與 issue 連結。
- 執行者、日期，以及是否為實體機、VM 或遠端桌面。

### 自動化前置 gate

```powershell
npm ci
npm run check
npm run assets:release
```

確認 GitHub 的 CI、CodeQL 與 Release workflow 全綠，Release 為 published、non-draft、non-prerelease、Latest，tag 指向預期 `main` commit。

下載正式資產後驗證：

```powershell
Get-FileHash .\VoxAvatar-*-windows-x64-setup.exe -Algorithm SHA256
Get-AuthenticodeSignature .\VoxAvatar-*-windows-x64-setup.exe
```

計算結果必須等於 Release 的 `SHA256SUMS.txt`。

### 安裝與生命週期

- [ ] 一般使用者權限可啟動 installer，不要求管理員權限。
- [ ] 自訂安裝位置、桌面捷徑與開始功能表捷徑符合選項。
- [ ] 全新 userData 首次啟動會顯示內建 `AvatarSample_A`；另 3 個內建模型可切換，設定頁仍可匯入並替換預設模型。
- [ ] 同版本重裝與上一個受支援版本升級不會遺失使用者 library／設定。
- [ ] 移除程式成功；是否保留每使用者資料有清楚行為。
- [ ] `voxavatar://show`、`hide`、`toggle` 的 protocol 註冊與移除符合預期。
- [ ] 已簽署版本顯示正確 publisher，並記錄 SmartScreen 結果。

### 在拋棄式 Windows runner 驗收安裝程式

從可信的 `main` 手動執行既有的 CI，或由可使用 GitHub Actions 的維護者執行下列指令。

```powershell
gh workflow run ci.yml --repo SanHsien/voxavatar --ref main
```

開啟該次執行，核對提交並展開 `Package and exercise the installed Windows application` 步驟。一般 push 和 PR 會略過這一步。手動執行才會在 GitHub 託管的 Windows runner 就地建置、安裝並移除未簽署的測試版。它不發佈檔案或建立 tag。不要在個人電腦上執行測試腳本。

- 先確認無既有安裝、設定、通訊協定和執行中的程式，再檢查安裝的三個檔案雜湊、卸載資訊、啟動前後的 URI 註冊，以及 `/health` 的 loopback 位址和程序。
- 透過 MCP 核對六個工具、模型設定和動作目錄。依序送出 `show`、`hide`、`toggle`，讀回每次的視窗狀態。測試不傳訊息、不擷取音訊或畫面。
- 核對程式關閉及執行中的同版本靜默覆蓋安裝、預設與含空白路徑的移除、測試資料保留，以及第三方加參數的 protocol 註冊不會被誤刪。移除結果依檔案、登錄和程序的最終狀態判斷。
- 若失敗，從最後通過的 `PASS` 訊息定位步驟。保留該次提交、run 網址與安裝檔 SHA-256，修復後在全新的 runner 驗證。非靜默 NSIS wizard 的 opt-in runner 驗收見下節；實體滑鼠、跨版本升級、實體音效、DPI、SmartScreen、系統匣與實際畫面仍按下方清單驗收。

#### 手動驗證安裝精靈

在 GitHub 提供的全新 Windows 主機執行，限 `SanHsien/voxavatar` 的 `main`。預設僅跑靜默安裝測試。要加測 NSIS 安裝精靈，執行下列指令。

```powershell
gh workflow run ci.yml --repo SanHsien/voxavatar --ref main -f upgrade_v107=false -f interactive_installer=true
```

兩個選項同時啟用會在打包前失敗。靜默測試通過後，腳本用同一份候選檔啟動精靈，不帶 `/S`。它只在該程序的視窗按 `Next`、`Install` 和 `Finish`。遇到授權條款、UAC、SmartScreen、無法辨識的操作或逾時就停止，請檢查失敗步驟。

請在工作紀錄中確認以下結果。

- `PASS interactive NSIS wizard buttons` 包含 `Install` 與 `Finish`。
- `PASS interactive installation artifacts` 確認三個檔案的雜湊、通訊協定與使用者層級的移除登錄值。
- `PASS product launched` 確認已安裝的程式擁有本機連接埠且健康檢查通過。
- `PASS interactive installation removed cleanly` 與 `PASS restored` 確認移除後保留測試資料並還原測試命令。

實體滑鼠、SmartScreen、DPI、音訊和系統匣另按實機清單驗收。

### 從正式 v1.0.7 升級

若要測試舊版資料能否帶到目前 `main`，執行下列獨立案例。等同一分支的 CI 跑完再啟動，避免取消執行中的檢查。

```powershell
gh workflow run ci.yml --repo SanHsien/voxavatar --ref main -f upgrade_v107=true
```

1. 在全新 Windows runner 下載本庫的 v1.0.7 安裝檔。安裝前須符合[發行紀錄](release-evidence/v1.0.7/windows-smoke.md)的位元組數及 SHA-256。若檔案遭撤回或不符，停止並查核來源。
2. 只在空白設定目錄使用內建的 VRM、VRMA 建立合成匯入資料、選定角色並改變大小。啟動正式版，以 MCP 確認動作目錄有且只有一個 `upgrade-check`。
3. 在正式版執行中靜默覆裝。產品版本號可能相同，必須確認 `VoxAvatar.exe` 與 `app.asar` 都已換新，安裝後的程式、封裝及原生 helper 也須符合這次的建置輸出。重新啟動後核對 MCP 動作、預設角色、大小和兩份匯入檔的雜湊。
4. 一般移除後再次核對保留的模型、動作和設定。這個案例只測靜默覆裝與資料保留，互動安裝及實際桌面行為依下列清單另驗。

### Protocol 移除與升級重驗

使用包含 `build/installer.nsh` 修正的新建安裝檔，記錄 SHA-256；不能沿用原候選檔。
在一般使用者帳戶測試 NSIS per-user，先完整結束 app（含系統匣）。

1. 安裝後先不啟動 app，讀取
   `HKCU\Software\Classes\voxavatar\shell\open\command` 的預設值，
   應為 `"<安裝目錄>\VoxAvatar.exe" "%1"`；`URL Protocol` 字串值必須存在。
   啟動一次後再次核對，並各執行一次 `voxavatar://show`、`voxavatar://hide`、`voxavatar://toggle`。
2. 完整結束 app，以相同目錄覆蓋安裝（同版本及上一受支援版本各一次），取消完成頁的啟動選項；
   另以 `/S` 測一次靜默覆蓋安裝。每次完成後、首次啟動前，確認上述 command 仍指向安裝目錄。
   升級移除階段由 `${isUpdated}` 保留關聯，`customInstall` 完成時寫入新 command；
   app 啟動另會重新註冊。userData 與設定應保留。
3. 在自訂目錄（含空白）安裝並啟動，結束後執行：

   ```powershell
   $installDir = "<本次安裝目錄>"
   Start-Process -FilePath (Join-Path $installDir "Uninstall VoxAvatar.exe") -ArgumentList "/S" -Wait
   Test-Path -LiteralPath "Registry::HKEY_CURRENT_USER\Software\Classes\voxavatar"
   ```

   預期為 `False`；安裝目錄、對應 Uninstall 登錄、開始功能表捷徑也應移除，userData 保留。
   以預設安裝目錄重複同一項，核對結果一致。

   **不要用這個指令的結束碼判定成敗。** `Uninstall VoxAvatar.exe` 會把自己複製到
   `%TEMP%\~nsu.tmp\Un_A.exe`、啟動那份複本後立刻以 0 結束；真正的移除在複本裡進行，
   它失敗時（結束碼 2）原本的程序仍回傳 0。成敗一律看上面的登錄與目錄。
   需要結束碼時，在啟動後取得 `Un_A` 行程並等它結束再讀 `ExitCode`。
4. 在專用測試帳戶重新安裝，先將該 protocol 鍵備份到測試帳戶的暫存目錄，
   再將 command 改為另一安裝目錄，
   執行本次安裝的 `/S` 移除，確認整個鍵與值原樣保留。以同目錄其他執行檔、
   相同路徑前綴的其他目錄、額外命令列參數各測一次；缺少鍵時移除也應成功。
   每次只建立本次測試所需的一筆註冊，完成後還原原值。
5. app 留在系統匣執行，再做一次第 3 步的 `/S` 移除，結果應與第 3 步相同。
   安裝程式會先以 `VoxAvatar.exe --quit` 要求 app 結束，等 `VoxAvatar.exe` 與
   `voxavatar-audio-listener.exe` 都從行程清單消失才動檔案；10 秒內沒結束改為強制關閉，
   最多等 180 秒，仍關不掉時複本以結束碼 2 中止、不移除任何東西
   （`build/installer.nsh` 的 `customCheckAppRunning`）。同樣在 app 執行中做一次 `/S` 覆蓋安裝，
   完成後 app 應已結束、安裝目錄為新檔。

結果記入對應 `windows-smoke.md`，包含一般移除、其他註冊保留與不啟動 app 的升級結果；
達到上述條件即停止。

### 核心桌面流程

- [ ] 4 個內建 VRM 都可載入；另匯入合法 VRM、切換預設模型，關閉再開仍能載入。
- [ ] 內建 13 個 VRMA 的 Idle／Speaking／自訂動作可預覽與播放；另匯入合法 VRMA 仍正常。
- [ ] Settings「待機池」預設勾選所有非說話動作，取消後不再待機輪播且重開仍保留；`TALK`、Speaking 槽與其綁定動作固定不可勾。
- [ ] 損壞、錯誤副檔名、過大或不含 VRM／VRMA extension 的 GLB 被拒絕，既有 library 不受影響。
- [ ] 透明區點穿；角色本體拖曳、縮放、旋轉與右鍵選單正常。
- [ ] 系統匣左鍵顯示／隱藏，右鍵選單、設定與結束正常。
- [ ] 100%、150%、225% DPI 的設定頁與預覽沒有阻擋操作的裁切。

### 語音與 MCP

- [ ] 自動與指定應用程式來源能找到 Windows 行程。
- [ ] 播放助理語音時產生口型與 Speaking；停止後回到 Idle。
- [ ] helper 缺失、目標行程不存在或無播放輸出時有可理解狀態。
- [ ] `/health` 回傳 `ok: true`，但不誤宣稱模型／listener 已就緒。
- [ ] `list_animations`、`play_animation`、`control_window`、`get_status` 均成功。
- [ ] 新增／刪除動作後，既有 MCP session 的工具描述更新。
- [ ] 非 loopback Host、未允許 origin、過大 body 與錯誤 schema 被拒絕。

### 播放來源與口型追查

1. 使用包含本次程式修改的安裝包，完整結束 app（含系統匣）。在同一個 PowerShell 設定
   `$env:VOXAVATAR_DEBUG='1'` 與 `$env:VOXAVATAR_TARGET_PROCESS_PATTERN='unique-player'`，
   再從該終端機啟動安裝目錄的 VoxAvatar.exe。不要用已開啟的 app 或另一個終端機測覆寫。
2. 先不啟動唯一名稱的播放程式；即使儲存來源是系統輸出或外部整合，`get_status` 的
   `listener.state` 應為 `target_missing`，不應啟動 `--output`。
3. 啟動 `unique-player.exe`，讓啟動它的 PowerShell 命令列也含該名稱。從本機除錯輸出核對
   `native listener target` 的 `selectedPid` 是播放程式 PID，而非 PowerShell PID；
   `native listener launch` 使用安裝目錄下 `resources/native/win32/voxavatar-audio-listener.exe`
   與同一個 `--pid`。保留必要欄位即可，不公開完整路徑或命令列。
4. 尚未播放時允許 `no_output`。播放一次：`get_status` 的 `listener.state` 應變為
   `listening`、`voiceState` 為 `speaking`，畫面口型有反應；停止後等待約 8 秒，
   `voiceState` 回到 `idle`。若仍無反應，以同一個 helper 對同一 PID 單獨執行 `--pid N`，
   核對是否有非零數字 `level`，分開判斷行程選擇與 WASAPI 擷取。
5. 移除環境覆寫並完整重啟，以設定頁選定實際播放語音的 ChatGPT／Codex 應用程式，
   各播放與停止一次，確認同樣的 speaking／idle 與口型變化。多個 root 並存時，
   自動模式仍會保持原本選定的 root；不能用另一個 root 播放來判定該 root 的擷取失敗。

只記錄實際選定 PID、helper 位置是否正確與狀態變化；不錄音、不保存音訊。
完成上述對應項目後停止測試，結果依本檔的 release evidence 格式記錄。

### 完成判定

只有自動 gate、下載資產 SHA-256 與本節相關實機項目都有證據時，才可在 [`ROADMAP.md`](../ROADMAP.md)「現況」或 Release notes 宣稱該版本完成 Windows 實機驗收。單獨的 workflow success、installer 存在或本機開發版 smoke 都不夠。
