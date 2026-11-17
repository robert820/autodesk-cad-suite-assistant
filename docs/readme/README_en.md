
<div align="center">

<a href="https://blog.dei3c.com" target="_blank" rel="noopener noreferrer">
  <img src="https://github.com/user-attachments/assets/2830eb70-512c-4ddb-87ec-5213a6e465b1" alt="得翼科技 | Autodesk CAD Suite Assistant" height="70" />
</a>

<br /><br />

[繁體中文](../../README.md) · [简体中文](README_zh-CN.md) · **English**

# Autodesk Environment, Antivirus & Firewall Fix Script

### Pre- and post-install environment problems for AutoCAD, Revit, Inventor Pro, Maya and 3ds Max · one command · automatic backup, restorable

[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011-blue?style=flat-square)](https://github.com/robert820/autodesk-cad-suite-assistant)
[![License](https://img.shields.io/badge/License-Freeware-informational?style=flat-square)](../../LICENSE)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1-5391FE?style=flat-square)](#-requirements)

</div>

---

## 📖 Overview

**`Autodesk-Fix.ps1`** is a PowerShell script that helps with common environment problems for AutoCAD, Revit, Inventor Pro, Maya and 3ds Max (2020 to latest): **installs blocked by antivirus / firewall / system settings**, and **products that fail to launch or license after installation**.

- Tested on **Windows 10 / 11 (PowerShell 5.1)**.
- Needs administrator rights; the one-line command requests UAC elevation automatically.
- Backs up before changing anything and includes a restore mode.

> ⚠️ The script changes security-related settings (Defender, services, registry, firewall). Read "What it changes" below before running it.

---

## 🚀 Usage

### Option 1: one-line command (PowerShell)

```powershell
irm "https://raw.githubusercontent.com/robert820/autodesk-cad-suite-assistant/main/Autodesk-Fix.ps1" | iex
```

### Option 2: download from Releases

Download `Autodesk-Fix.ps1` from the [Releases page](https://github.com/robert820/autodesk-cad-suite-assistant/releases), right-click → "Run with PowerShell", or run it from an elevated PowerShell. Verify the file with the SHA-256 below first.

### Modes

| Choice | Mode | What it does |
| :---: | :--- | :--- |
| `1` | **Pre-Install** | Removes old firewall Block rules and IFEO Debugger entries, adds Autodesk-related Defender exclusions, and **temporarily disables** Defender network-file scanning so setup can finish |
| `2` | **Post-Install** | Same cleanup, **restores** network-file scanning, and adds the installed Autodesk executables to the exclusion and Controlled Folder Access allow lists |
| `3` | **Restore** | Restores service start types, the network-file-scan setting, `Common AppData` and IFEO Debugger values from the local backups, then archives them |

---

## 🛡️ What it changes (safety boundaries)

**It does not**
- create any new firewall Allow rule or pre-open any TCP port;
- turn off Defender or the firewall as a whole.

**Modes 1 / 2 do**

| Area | Change |
| :--- | :--- |
| Firewall | Removes only **Block** rules whose program path contains `Autodesk` (recorded in the backup first) |
| Defender exclusions | Autodesk install/data folders (including each user's `AppData\...\Autodesk`), licensing executables, detected Autodesk main executables, and a set of Autodesk file extensions (`dwg`, `rvt`, `ipt`, `max`, …) |
| Defender, other | Detected Autodesk executables are added to the Controlled Folder Access allow list; network-file scanning is turned off in mode 1 and restored in mode 2 |
| Services | Services with `Killer` in the name are stopped and disabled (original state backed up) |
| Registry | Restores a missing `Common AppData` value; removes the IFEO `Debugger` value on a fixed list of Autodesk-related executables (original value backed up) |

**Backup and restore**
- Backups: `%LOCALAPPDATA%\deitech_AutodeskFix\backups\` (`backup_*.json`).
- Restore merges backups oldest-to-newest and moves used backups into a `restored_*` subfolder.
- Restore does **not** remove Defender exclusions and does **not** recreate deleted firewall Block rules (those are only recorded in the backup for reference).

---

## 🔐 File integrity (SHA-256)

```text
Autodesk-Fix.ps1
SHA-256: BE2F2EB3E77DAB8F25893ED876CD7D78627FF7CBCEB6C2D0E9BF9EF998CF222A
```

Verify in PowerShell:

```powershell
(Get-FileHash .\Autodesk-Fix.ps1 -Algorithm SHA256).Hash
```

> Running via `irm | iex` skips hash verification; use the download option if you want to verify.

---

## 🖥️ Requirements

- Windows 10 / 11 with PowerShell 5.1 (built in).
- Administrator rights (UAC).
- If a third-party antivirus manages protection, the Defender steps may be skipped.
- Output is plain ASCII English to avoid PowerShell 5.1 encoding problems.

---

## 🧩 Also: native diagnostic GUI (in development)

A separate native Windows diagnostic/repair app (Rust + Slint; read-only scanning, preview, backup and restore framework) is **in development and temporarily frozen; no downloadable build has been released**. Its conservative policy (no Allow rules, no broad Defender exclusions) **differs from this script's behavior**; do not confuse the two.

---

## ❓ FAQ

<details>
<summary><b>Do I need administrator rights?</b></summary>

Yes. The script changes Defender, services, registry and firewall settings; it requests UAC automatically.

</details>

<details>
<summary><b>Will it fix my Autodesk problem for sure?</b></summary>

No. It only handles common antivirus, firewall, IFEO and service conflicts. Other causes (logs, dependencies, licensing accounts) still need separate troubleshooting.

</details>

<details>
<summary><b>What should I do after installation?</b></summary>

Run mode `2` (Post-Install) to restore network-file scanning. Run mode `3` to revert service/registry changes.

</details>

---

## 💬 Feedback & support

- 🐛 **Bug reports and suggestions**: [Issues page](https://github.com/robert820/autodesk-cad-suite-assistant/issues)
- 🌐 **DEI 3C website & blog**: [https://blog.dei3c.com](https://blog.dei3c.com)

---

## ⚠️ Disclaimer & license

Provided AS IS, without warranty of any kind. Running it changes security settings and is at your own risk; DEI Tech (DEI 3C) is not liable for any loss caused by its use. Back up important data and understand each step before use.

Copyright © 2026 DEI Tech (DEI 3C). All rights reserved. Proprietary Freeware, not open source; see [LICENSE](../../LICENSE). Third-party notices: [THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md).
