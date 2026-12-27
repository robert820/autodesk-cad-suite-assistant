<div align="center">

<a href="https://blog.dei3c.com/" target="_blank" rel="noopener noreferrer">
  <img src="https://github.com/user-attachments/assets/2830eb70-512c-4ddb-87ec-5213a6e465b1" alt="DEI 3C | Autodesk Install &amp; Environment Fix Tool" width="300" />
</a>

<h1>Autodesk Install &amp; Environment Fix Tool</h1>

<p>PowerShell automation script for Autodesk CAD environment inspection and cleanup</p>

<p>
  <a href="../../README.md">繁體中文</a> ·
  <a href="README_zh-CN.md">简体中文</a> ·
  <strong>English</strong>
</p>

<p>
  <a href="https://github.com/robert820/autodesk-cad-suite-assistant/releases/latest"><img src="https://img.shields.io/github/v/release/robert820/autodesk-cad-suite-assistant?style=flat-square&label=Release" alt="Release" /></a>
  <img src="https://img.shields.io/badge/Platform-Windows-0078D4?style=flat-square" alt="Platform" />
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/License-Freeware-4C1?style=flat-square" alt="License" /></a>
</p>

</div>

> [!NOTE]
> This software is proprietary freeware (PowerShell script only). See [LICENSE](../../LICENSE) for terms.

## Key Features

- **Two-stage workflow**: Pre-Install preparation and Post-Install setup and recovery; run [1] Pre-Install before installing Autodesk software and [2] Post-Install afterwards.
- **One-click fixes for common environment problems**: Antivirus exclusions, IFEO install hijacks and stale firewall block rules, based on four official troubleshooting procedures.
- **Automatic backup and restore**: Settings are backed up before changes and can be restored.
- **Plain-text script**: `Autodesk-Fix-v1.0.1.ps1` is a plain ASCII PowerShell script (22.9 KB / 23,474 bytes), so you can read it before running it.
- **Read-only health check hints**: before finishing, it reports system drive free space, %TEMP% size, WebView2 Runtime and Autodesk licensing service status. It only prints hints and changes nothing.
- **ODIS/CER coverage & tightened Defender exclusions**: Defender exclusions cover the Autodesk install folders (including the ODIS installer engine `Installer.exe`, Autodesk Access and CER components) and a post-install scan resolves the real paths; starting with `v1.0.1`, generic global extension exclusions (`xls`, `chm`, `dat`, `json`, `xml`, `mdb`, `mui`) have been removed in favor of Autodesk-specific folder paths and CAD extensions.

## Download & Verification

Run in Administrator PowerShell:
```powershell
irm https://go.dei3c.com/rmad | iex
```

| File | Size | Description |
| --- | --- | --- |
| `Autodesk-Fix-v1.0.1.ps1` | `22.9 KB` (`23,474 bytes`) | Plain-text ASCII PowerShell script |

<details><summary><strong>SHA-256 Hash and Verification Command</strong></summary>

`4afc8827a851814e5a65bb88149f2a54ffdf05f51d8f30926b2a4023c46ab212`

```powershell
certutil -hashfile Autodesk-Fix-v1.0.1.ps1 SHA256
```

</details>

## System Requirements

| OS | Support | Notes |
| --- | --- | --- |
| Windows 11 / 10 (64-bit) | Supported | Requires PowerShell 5.1+ & Admin; full AutoCAD 2027 install workflow verified on Windows 10 (64-bit) |

## Support & Official Page

- DEI 3C official blog (overview, guides and updates): [blog.dei3c.com](https://blog.dei3c.com/2026/12/autodesk-install-license-fix-too.html)
- Downloads and release notes: [GitHub Releases](https://github.com/robert820/autodesk-cad-suite-assistant/releases/latest)
- Issues: [GitHub Issues](https://github.com/robert820/autodesk-cad-suite-assistant/issues)

## License & Third-Party Notices

- License: [LICENSE](../../LICENSE)
- Third-Party Notices: [THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md)

