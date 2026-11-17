
<div align="center">

<a href="https://blog.dei3c.com" target="_blank" rel="noopener noreferrer">
  <img src="https://github.com/user-attachments/assets/2830eb70-512c-4ddb-87ec-5213a6e465b1" alt="得翼科技 | Autodesk CAD Suite Assistant" height="70" />
</a>

<br /><br />

**繁體中文** · [简体中文](docs/readme/README_zh-CN.md) · [English](docs/readme/README_en.md)

# Autodesk 環境、防毒與防火牆修復腳本

### AutoCAD、Revit、Inventor Pro、Maya、3ds Max 安裝前後環境問題 · 一行指令 · 自動備份、可還原

[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011-blue?style=flat-square)](https://github.com/robert820/autodesk-cad-suite-assistant)
[![License](https://img.shields.io/badge/License-Freeware-informational?style=flat-square)](LICENSE)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1-5391FE?style=flat-square)](#-系統需求)

</div>

---

## 📖 簡介

**`Autodesk-Fix.ps1`** 是一支 PowerShell 腳本，協助處理 AutoCAD、Revit、Inventor Pro、Maya、3ds Max（2020 至最新版）**安裝前被防毒／防火牆／系統設定擋下**，以及**安裝後無法啟動或授權失敗**的常見環境問題。

- 以 **Windows 10／11（PowerShell 5.1）** 實測通過。
- 需要系統管理員權限；以一行指令執行時會自動要求 UAC 提升。
- 變更前自動備份，並提供還原模式。

> ⚠️ 本腳本會修改系統安全相關設定（Defender、服務、登錄檔、防火牆）。請先閱讀下方「會變更什麼」，並在理解後再執行。

---

## 🚀 使用方式

### 方式一：一行指令（PowerShell）

```powershell
irm "https://raw.githubusercontent.com/robert820/autodesk-cad-suite-assistant/main/Autodesk-Fix.ps1" | iex
```

### 方式二：從 Releases 下載

至 [Releases 頁面](https://github.com/robert820/autodesk-cad-suite-assistant/releases) 下載 `Autodesk-Fix.ps1`，對檔案按右鍵選「以 PowerShell 執行」，或在系統管理員 PowerShell 中執行。下載後建議先以下方 SHA-256 驗證檔案。

### 三種模式

| 選項 | 模式 | 做什麼 |
| :---: | :--- | :--- |
| `1` | **Pre-Install（安裝前）** | 清除舊的防火牆 Block 規則與 IFEO Debugger、加入 Autodesk 相關 Defender 排除、**暫時關閉** Defender 網路檔案掃描，讓安裝順利進行 |
| `2` | **Post-Install（安裝後）** | 同上清理，**自動恢復**網路檔案掃描，並把已安裝的 Autodesk 執行檔加入排除與受控資料夾存取白名單 |
| `3` | **Restore（還原）** | 依最新本機備份，還原服務啟動類型、網路檔案掃描設定、`Common AppData` 與 IFEO Debugger，並將備份歸檔 |

---

## 🛡️ 會變更什麼（安全邊界）

**不會做的事**
- 不建立任何新的防火牆 Allow 規則、不預先開放 TCP 埠。
- 不會停用整個 Defender 或防火牆。

**模式 1／2 會做的事**

| 類別 | 內容 |
| :--- | :--- |
| 防火牆 | 只移除程式路徑含 `Autodesk` 且動作為 **Block** 的規則（刪除前記錄於備份） |
| Defender 排除 | Autodesk 安裝／資料目錄（含各使用者 `AppData\...\Autodesk`）、授權相關執行檔、偵測到的 Autodesk 主程式，以及一組 Autodesk 檔案副檔名（`dwg`、`rvt`、`ipt`、`max`…） |
| Defender 其他 | 偵測到的 Autodesk 主程式加入受控資料夾存取（Controlled Folder Access）允許清單；模式 1 暫時關閉網路檔案掃描、模式 2 恢復 |
| 服務 | 名稱含 `Killer` 的網路服務停止並設為停用（備份原狀態） |
| 登錄檔 | 補回遺失的 `Common AppData`；移除指定 Autodesk 相關執行檔上的 IFEO `Debugger`（先備份原值） |

**備份與還原**
- 備份位置：`%LOCALAPPDATA%\deitech_AutodeskFix\backups\`（`backup_*.json`）。
- 還原模式會依「由舊到新」合併備份後還原，並將已使用的備份歸檔至 `restored_*` 子資料夾。
- **還原不會**移除 Defender 排除，也**不會**重建已刪除的防火牆 Block 規則（後者僅記錄於備份供參考）。

---

## 🔐 檔案完整性（SHA-256）

```text
Autodesk-Fix.ps1
SHA-256: BE2F2EB3E77DAB8F25893ED876CD7D78627FF7CBCEB6C2D0E9BF9EF998CF222A
```

在 PowerShell 驗證：

```powershell
(Get-FileHash .\Autodesk-Fix.ps1 -Algorithm SHA256).Hash
```

> 以 `irm | iex` 執行時不會經過雜湊驗證；如需驗證，請改用下載方式。

---

## 🖥️ 系統需求

- Windows 10 / 11、PowerShell 5.1（系統內建）。
- 系統管理員權限（UAC）。
- 第三方防毒軟體若接管防護，Defender 相關步驟可能被略過。
- 腳本輸出為純 ASCII 英文，避免 PowerShell 5.1 編碼亂碼。

---

## 🧩 另有：原生診斷 GUI（開發中）

另有以 Rust + Slint 開發的原生 Windows 診斷與修復程式（唯讀掃描、預覽、備份與還原框架），**目前開發中並暫時凍結，尚未發布可下載的執行檔**；其「不建立 Allow 規則、不加廣泛 Defender 排除」等保守政策**與本腳本的行為不同**，請勿混淆。

---

## ❓ 常見問題 (FAQ)

<details>
<summary><b>一定要用管理員執行嗎？</b></summary>

是。腳本會修改 Defender、服務、登錄檔與防火牆；以一行指令或雙擊執行時會自動要求 UAC。

</details>

<details>
<summary><b>可以保證修好我的 Autodesk 問題嗎？</b></summary>

不能。腳本只處理常見的防毒、防火牆、IFEO 與服務衝突；若原因在別處（日誌、相依元件、授權帳號等），仍需另行排查。

</details>

<details>
<summary><b>安裝完成後要做什麼？</b></summary>

建議再執行一次模式 `2`（Post-Install），以恢復網路檔案掃描。若要撤銷服務／登錄檔變更，執行模式 `3`。

</details>

---

## 💬 問題反饋與支援

- 🐛 **錯誤回報與功能建議**：[Issues 頁面](https://github.com/robert820/autodesk-cad-suite-assistant/issues)
- 🌐 **得翼科技官方網站與部落格**：[https://blog.dei3c.com](https://blog.dei3c.com)

---

## ⚠️ 免責聲明與授權

本腳本依現況（AS IS）提供，不附任何明示或默示保證。執行會變更系統安全設定，風險由使用者自行承擔；得翼科技（DEI 3C）不對因使用本腳本造成的任何損失負責。建議先備份重要資料，並在了解各步驟後使用。

Copyright © 2026 得翼科技 DEI Tech (DEI 3C). All rights reserved. 本軟體為專有免費軟體（Proprietary Freeware），非開源授權，完整條款見 [LICENSE](LICENSE)；第三方元件聲明見 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
