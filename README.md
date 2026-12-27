<div align="center">

<a href="https://blog.dei3c.com/" target="_blank" rel="noopener noreferrer">
  <img src="https://github.com/user-attachments/assets/2830eb70-512c-4ddb-87ec-5213a6e465b1" alt="得翼科技 | Autodesk 安裝失敗修復工具" width="300" />
</a>

<h1>Autodesk 安裝失敗修復工具</h1>

<p>提供 PowerShell 自動化腳本協助檢查與清理 Autodesk CAD 環境（GUI 版本目前凍結，僅發行 PowerShell 腳本）</p>

<p>
  <strong>繁體中文</strong> ·
  <a href="docs/readme/README_zh-CN.md">简体中文</a> ·
  <a href="docs/readme/README_en.md">English</a>
</p>

<p>
  <a href="https://github.com/robert820/autodesk-cad-suite-assistant/releases/latest"><img src="https://img.shields.io/github/v/release/robert820/autodesk-cad-suite-assistant?style=flat-square&label=Release" alt="Release" /></a>
  <img src="https://img.shields.io/badge/Platform-Windows-0078D4?style=flat-square" alt="Platform" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Freeware-4C1?style=flat-square" alt="License" /></a>
</p>

</div>

> [!NOTE]
> 本軟體為閉源免費軟體（Freeware），僅發行 PowerShell 腳本，授權條款請見 [LICENSE](LICENSE)。

## 主要功能

- **兩階段作業**：「安裝前準備」與「安裝後設定與復原」，建議安裝 Autodesk 軟體前先執行 [1] Pre-Install，裝完再執行 [2] Post-Install。
- **一鍵處理常見環境問題**：防毒排除、IFEO 安裝劫持與舊防火牆封鎖規則，整合四篇官方常見環境排除流程。
- **自動備份與還原**：處理前自動備份，並提供還原機制。
- **純明文腳本**：`Autodesk-Fix-v1.0.1.ps1` 為純 ASCII 明文 PowerShell 腳本（22.9 KB / 23,474 bytes），可先檢視內容再執行。
- **唯讀環境健檢提示**：結束前檢查系統槽剩餘空間、暫存資料夾大小、WebView2 Runtime 與 Autodesk 授權服務狀態，只顯示提示，不修改系統。
- **涵蓋 ODIS 與 CER 元件並收緊防毒排除**：Defender 排除涵蓋 Autodesk 安裝目錄（含 ODIS 安裝引擎 `Installer.exe`、Autodesk Access 與 CER 元件）並於安裝後動態掃描實際路徑；`v1.0.1` 起已移除 `xls`、`chm`、`dat`、`json`、`xml`、`mdb`、`mui` 等非 Autodesk 專用之全域副檔名排除，改由 Autodesk 專屬資料夾路徑與 CAD 專用副檔名涵蓋。

## 下載與驗證

前往 [GitHub Releases](https://github.com/robert820/autodesk-cad-suite-assistant/releases/latest) 下載最新版本與查看更新紀錄。

在系統管理員 PowerShell 執行：
```powershell
irm https://go.dei3c.com/rmad | iex
```

| 檔案 | 大小 | 說明 |
| --- | --- | --- |
| `Autodesk-Fix-v1.0.1.ps1` | `22.9 KB` (`23,474 bytes`) | 純明文 ASCII PowerShell 腳本 |

<details><summary><strong>SHA-256 雜湊值與驗證指令</strong></summary>

`4afc8827a851814e5a65bb88149f2a54ffdf05f51d8f30926b2a4023c46ab212`

```powershell
certutil -hashfile Autodesk-Fix-v1.0.1.ps1 SHA256
```

</details>

## 系統需求

| 作業系統 | 支援狀態 | 說明 |
| --- | --- | --- |
| Windows 11 / 10 (64-bit) | 支援 | 需 PowerShell 5.1+ 與管理員權限；完整 AutoCAD 2027 安裝流程已於 Windows 10 (64-bit) 實測驗證 |

## 支援與官方專頁

- DEI 3C 官方部落格（介紹、教學與更新）：[blog.dei3c.com](https://blog.dei3c.com/2026/12/autodesk-install-license-fix-too.html)
- 下載與更新紀錄：[GitHub Releases](https://github.com/robert820/autodesk-cad-suite-assistant/releases/latest)
- 問題回報與建議：[GitHub Issues](https://github.com/robert820/autodesk-cad-suite-assistant/issues)

## 授權與第三方聲明

- 授權條款：[LICENSE](LICENSE)
- 第三方元件授權聲明：[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)

