# 改動記錄

## 繁體中文版 v1.1（2026-12-20）
- 改用原作者新核心（2026-12-09 版，winmm.dll＋update 資料夾）：中文文本在 CAM/DAT 資料檔以 UTF-16LE 儲存、由遊戲本身繪字，消除 v1.0 人物移動時頭上文字殘影；經實機測試正常
- 轉換腳本 tools/convert_v11.py（OpenCC s2twp 台灣用語）：9,080 條二進位字串同長度替換（檔案大小與偏移不變，字型資源不更動）、ASI 內 222 條 UTF-8 字串（DLC 單元名、解析度介面）、40 個 XML/MQXML/INI 全文轉換，另加少量同長度人工修正（成為、除錯器、打坐、宣布等）
- 新增自動安裝工具「安裝Majesty繁體補丁.bat」：自動偵測 Steam 遊戲目錄（含其他遊戲庫）、備份舊補丁後安裝、卸載與狀態檢查
- 安裝方式變更：刪除 v1.0 的 winmm.dll＋scripts，改放 winmm.dll＋update 資料夾
- winmm.dll、MajestyI_StrFix.asi 與字型為原作者二進位，未更動程式邏輯（ASI 僅替換其中文字串）

## 繁體中文版 v1.0（2026-12-20）
- 基於 HaoJun0823《Majesty HD》簡體中文漢化 V2.3（https://github.com/HaoJun0823/MajestyIExtend）
- 字典檔（dict.json、dict_0~4.json、rollback.json，共 15,955 條）的值以 OpenCC s2twp 轉換為台灣繁體用語，其中 11,500 條有變更；鍵（英文原文）未更動
- 版本標示「簡體中文」改為「繁體中文」
- 字型由 SourceHanSansHWSC-VF.ttf（簡體）更換為 SourceHanSansHWTC-VF.ttf（繁體），MajestyI_TextFix.ini 同步修改 FontFile 與 FontName
- winmm.dll 與 MajestyI_Text_Fix.asi 為原作者二進位，未更動，隨 Release 附件發布
