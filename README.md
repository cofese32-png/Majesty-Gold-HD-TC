# Majesty Gold HD — Traditional Chinese (Taiwan) Patch

A Traditional Chinese (Taiwan) localization patch for **Majesty Gold HD** on Steam, converted from HaoJun0823's Simplified Chinese patch: dictionary converted to Taiwan Traditional Chinese wording, font replaced with Source Han Sans HW TC.

**Install:** Download the zip from [Releases](https://github.com/cofese32-png/Majesty-Gold-HD-TC/releases), extract `winmm.dll` and the `scripts` folder into your game folder next to `MajestyHD.exe` (the HD edition, AppID 73230 — not Gold Edition), then launch from Steam. Uninstall by deleting those two items.

**Credits & license:** Original Simplified Chinese patch by [HaoJun0823](https://github.com/HaoJun0823/MajestyIExtend). Non-commercial use only (HJNCSA-1.0); redistribution must publish changes and keep attribution. Unofficial fan work, not affiliated with the game's rights holders. Back up your saves first.

---

# Majesty Gold HD 繁體中文補丁

《Majesty Gold HD》（王權：幻想王國模擬）繁體中文（台灣）補丁。
將 HaoJun0823 的簡體中文漢化字典轉換為台灣繁體用語，並更換為思源黑體 HW TC 繁體字型。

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

1. 在 Steam 遊戲庫搜尋「Majesty Gold HD」並安裝（不是 Gold Edition）。
2. 將本包的 `winmm.dll` 與 `scripts` 資料夾複製到遊戲安裝目錄（`MajestyHD.exe` 旁邊），例如：
   `D:\SteamLibrary\steamapps\common\Majesty Gold HD\`
3. 從 Steam 啟動遊戲，主選單顯示繁體中文即成功（版本標示「1.5.2.24 繁體中文」）。
4. 安裝前建議備份存檔。

## 卸載

刪除遊戲目錄下的 `winmm.dll` 與 `scripts` 資料夾，即還原英文原版。

## 疑難排解

- **進遊戲仍是英文**：八成啟動了 Gold Edition（Majesty.exe）。補丁會檢查執行檔名稱，必須是 MajestyHD.exe 才啟用。請確認啟動的是 HD 版條目、補丁放在 MajestyHD.exe 旁邊。
- **Unable to init DirectDraw**：舊版 Gold Edition 在現代 Windows 的常見錯誤；HD 版較少發生。若 HD 版也遇到，試 MajestyHD.exe 右鍵→內容→相容性→Windows 7 相容模式＋停用全螢幕最佳化。
- **文字殘影／重影**：原作者說明為靜態幀快取所致，晃動畫面可緩解。
- **防毒警告 winmm.dll**：本補丁為注入式（DLL proxy + ASI），防毒可能誤報，請自行判斷是否信任來源。
- **未翻譯的英文**：`scripts\miss.log` 記錄未命中的文本，可回報協助補字典。

## 原理

- `winmm.dll`：ASI 載入器（proxy DLL），遊戲啟動時載入 `scripts\MajestyI_Text_Fix.asi`。
- `.asi` 攔截遊戲繪字，將英文文本即時查字典替換為中文，並以思源黑體渲染，繞過原引擎單字節字型的限制。
- `scripts\dict*.json`：英文→繁體中文字典（約 15,955 條）；`rollback.json` 為名詞回退替換表。
- `scripts\MajestyI_TextFix.ini`：字型、字號、換行等設定，可自行調整。

## 致謝與授權

- 簡體中文漢化原作者：**HaoJun0823（Randerion）**
  - GitHub：https://github.com/HaoJun0823/MajestyIExtend
  - Keylol 發布帖：https://keylol.com/t1049060-1-1
- 繁體轉換：Altair（字典以 OpenCC s2twp 轉台灣繁體用語，字型更換為思源黑體 HW TC）
- 字型：Source Han Sans HW TC（Adobe，SIL Open Font License 1.1）
- 本補丁依原專案 HJNCSA-1.0 授權：**禁止商業使用**；二次修改分發須公開源碼與改動記錄並保留原作者署名。本倉庫即為改動記錄：字典值簡轉繁、字型 SC→TC、ini 同步修改，其餘程式碼未更動。
- 非官方作品，未獲遊戲官方授權；遊戲本體版權歸原權利人所有。安裝風險自擔，請先備份存檔。
