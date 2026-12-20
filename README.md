# Majesty Gold HD — Traditional Chinese (Taiwan) Patch

A Traditional Chinese (Taiwan) localization patch for **Majesty Gold HD** on Steam, converted from HaoJun0823's Simplified Chinese patch.

**v1.1 (new core):** Rebuilt on the original author's newer core (2026-12-09 build). Chinese text now lives in the game data files and is drawn by the game itself, which fixes the moving-character text ghosting of v1.0. All text (9,080 binary strings, DLC unit names, resolution UI, 40 quest XML files) converted to Taiwan Traditional Chinese with OpenCC; font and program binaries unchanged. An automated installer `.bat` is included.

**Install:** Download the zip from [Releases](https://github.com/cofese32-png/Majesty-Gold-HD-TC/releases), put the installer bat next to the zip and run it (option 1), or manually extract `winmm.dll` and the `update` folder into your game folder next to `MajestyHD.exe` (the HD edition, AppID 73230 — not Gold Edition), removing any old `scripts` folder first. Then launch from Steam. Uninstall by deleting `winmm.dll` and `update`.

**Credits & license:** Original Simplified Chinese patch by [HaoJun0823](https://github.com/HaoJun0823/MajestyIExtend). Non-commercial use only (HJNCSA-1.0); redistribution must publish changes and keep attribution. Unofficial fan work, not affiliated with the game's rights holders. Back up your saves first.

---

# Majesty Gold HD 繁體中文補丁

《Majesty Gold HD》（王權：幻想王國模擬）繁體中文（台灣）補丁。
將 HaoJun0823 的簡體中文漢化轉換為台灣繁體用語。

**v1.1（新核心版）**：改用原作者後來的新核心（2026-12-09 版），中文文本直接寫在遊戲資料檔裡、由遊戲本身繪字，消除 v1.0 人物移動時頭上文字的殘影。全部文本（9,080 條二進位字串、DLC 單元名、解析度設定介面、40 個任務 XML）以 OpenCC 轉為台灣繁體用語，字型與程式未更動。附自動安裝 bat。經實機測試正常。

![版本](https://img.shields.io/badge/遊戲版本-1.5.2.24-blue) ![語言](https://img.shields.io/badge/語言-繁體中文（台灣）-green)

## 遊戲介紹

《Majesty: The Fantasy Kingdom Sim》是 Cyberlore Studios 開發、Paradox Interactive 發行的即時戰略遊戲，2000 年首發，黃金版含資料片《The Northern Expansion》。

與傳統 RTS 不同：玩家扮演國王，**不能直接操控英雄**。你只能建造建築、招募英雄、發布賞金任務（探索、攻擊、防禦），看著英雄們依自己的性格與貪婪程度決定要不要接任務——盜賊愛錢、聖騎士好戰、巫師怕死。間接控制（indirect control）是本作最獨特的設計。

- Steam 商店頁：https://store.steampowered.com/app/25990/Majesty_Gold_HD/
- 發行日期：2001 年 3 月 23 日（黃金版）
- 開發：Cyberlore Studios／發行：Paradox Interactive

### 版本說明（重要）

Steam 上購買 Majesty Gold HD，遊戲庫會同時出現兩個條目：

| 條目 | AppID | 執行檔 | 補丁支援 |
|---|---|---|---|
| Majesty: Gold Edition | 25990 | Majesty.exe | ❌ 不支援 |
| Majesty Gold HD | 73230 | MajestyHD.exe | ✅ 支援 |

請安裝並啟動 **Majesty Gold HD** 那個條目。HD 版支援寬螢幕與高解析度、含 2 個新任務與模組功能。

## 安裝

方法一（推薦）：下載 Release 的 zip，把「安裝Majesty繁體補丁.bat」放在 zip 旁邊雙擊執行選 1。它會自動找 Steam 遊戲目錄、備份舊補丁、安裝新版並檢查結果；選 2 可卸載、選 3 可檢查狀態。

方法二（手動）：

1. 在 Steam 遊戲庫搜尋「Majesty Gold HD」並安裝（不是 Gold Edition）。
2. 若裝過 v1.0，先刪除遊戲目錄下的 `winmm.dll` 與 `scripts` 資料夾。
3. 將本包的 `winmm.dll` 與 `update` 資料夾解壓到遊戲安裝目錄（`MajestyHD.exe` 旁邊），例如：
   `D:\SteamLibrary\steamapps\common\Majesty HD\`
4. 從 Steam 啟動遊戲，主選單顯示繁體中文即成功。
5. 安裝前建議備份存檔。

## 卸載

刪除遊戲目錄下的 `winmm.dll` 與 `update` 資料夾，即還原英文原版。bat 選 2 卸載會先備份再移除。

## 疑難排解

- **進遊戲仍是英文**：八成啟動了 Gold Edition（Majesty.exe）。請確認啟動的是 HD 版條目、補丁放在 MajestyHD.exe 旁邊、舊 `scripts` 資料夾已刪除。
- **中文顯示方塊或亂碼**：確認 `update` 資料夾完整解壓，不要只挑個別檔案複製。
- **DLC 建築從建造選單消失**：把 `update\MajestyI_TextFix.ini` 裡的 `MxNameDict` 改成 0，重啟遊戲驗證。
- **防毒警告 winmm.dll**：winmm.dll 是 Ultimate ASI Loader（注入式載入器），部分防毒會誤報，請自行判斷是否信任來源。

## 原理

- 新核心把中文文本寫進遊戲資料檔（CAM/DAT 內 UTF-16LE 字串、任務 XML），由遊戲本身以內建字庫（涵蓋 U+4E00–U+9FA5）繪字，不再是 v1.0 的注入即時繪字，故無殘影。
- `winmm.dll`：Ultimate ASI Loader，載入 `update\MajestyI_StrFix.asi`，處理字串賦值、DLC 單元顯示名與解析度介面硬編碼字串。
- 繁體轉換腳本：`tools/convert_v11.py`（OpenCC s2twp；二進位字串同長度替換，檔案大小與偏移不變；字型資源不更動）。
- v1.0 的字典檔保留在 `scripts/` 供歷史對照。

## 致謝與授權

- 簡體中文漢化原作者：**HaoJun0823（Randerion）**
  - GitHub：https://github.com/HaoJun0823/MajestyIExtend
  - Keylol 發布帖：https://keylol.com/t1049060-1-1
- 繁體轉換：Altair（OpenCC s2twp 轉台灣繁體用語；v1.0 字型更換為思源黑體 HW TC，v1.1 沿用新核心內建字庫）
- winmm.dll 為 ThirteenAG 的 Ultimate ASI Loader（MIT 授權，見 License.txt）
- 本補丁依原專案 HJNCSA-1.0 授權：**禁止商業使用**；二次修改分發須公開源碼與改動記錄並保留原作者署名。本倉庫即為改動記錄，詳見 CHANGELOG.md。
- 非官方作品，未獲遊戲官方授權；遊戲本體版權歸原權利人所有。安裝風險自擔，請先備份存檔。
