
<div align="center">

<a href="https://blog.dei3c.com" target="_blank" rel="noopener noreferrer">
  <img src="https://github.com/user-attachments/assets/2830eb70-512c-4ddb-87ec-5213a6e465b1" alt="得翼科技 | Autodesk CAD Suite Assistant" height="70" />
</a>

<br /><br />

[繁體中文](../../README.md) · **简体中文** · [English](README_en.md)

# Autodesk 环境、杀毒与防火墙修复脚本

### AutoCAD、Revit、Inventor Pro、Maya、3ds Max 安装前后环境问题 · 一行命令 · 自动备份、可还原

[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011-blue?style=flat-square)](https://github.com/robert820/autodesk-cad-suite-assistant)
[![License](https://img.shields.io/badge/License-Freeware-informational?style=flat-square)](../../LICENSE)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1-5391FE?style=flat-square)](#-系统需求)

</div>

---

## 📖 简介

**`Autodesk-Fix.ps1`** 是一支 PowerShell 脚本，协助处理 AutoCAD、Revit、Inventor Pro、Maya、3ds Max（2020 至最新版）**安装前被杀毒／防火墙／系统设置拦截**，以及**安装后无法启动或授权失败**的常见环境问题。

- 在 **Windows 10／11（PowerShell 5.1）** 实测通过。
- 需要管理员权限；用一行命令执行时会自动请求 UAC 提升。
- 更改前自动备份，并提供还原模式。

> ⚠️ 本脚本会修改系统安全相关设置（Defender、服务、注册表、防火墙）。请先阅读下方“会更改什么”，理解后再执行。

---

## 🚀 使用方式

### 方式一：一行命令（PowerShell）

```powershell
irm "https://raw.githubusercontent.com/robert820/autodesk-cad-suite-assistant/main/Autodesk-Fix.ps1" | iex
```

### 方式二：从 Releases 下载

到 [Releases 页面](https://github.com/robert820/autodesk-cad-suite-assistant/releases) 下载 `Autodesk-Fix.ps1`，右键选择“使用 PowerShell 运行”，或在管理员 PowerShell 中执行。下载后建议先用下方 SHA-256 校验文件。

### 三种模式

| 选项 | 模式 | 做什么 |
| :---: | :--- | :--- |
| `1` | **Pre-Install（安装前）** | 清除旧的防火墙 Block 规则与 IFEO Debugger、加入 Autodesk 相关 Defender 排除、**临时关闭** Defender 网络文件扫描，让安装顺利进行 |
| `2` | **Post-Install（安装后）** | 同样清理，**自动恢复**网络文件扫描，并把已安装的 Autodesk 可执行文件加入排除与受控文件夹访问白名单 |
| `3` | **Restore（还原）** | 依最新本机备份，还原服务启动类型、网络文件扫描设置、`Common AppData` 与 IFEO Debugger，并将备份归档 |

---

## 🛡️ 会更改什么（安全边界）

**不会做的事**
- 不创建任何新的防火墙 Allow 规则、不预先开放 TCP 端口。
- 不会停用整个 Defender 或防火墙。

**模式 1／2 会做的事**

| 类别 | 内容 |
| :--- | :--- |
| 防火墙 | 只移除程序路径含 `Autodesk` 且动作为 **Block** 的规则（删除前记录于备份） |
| Defender 排除 | Autodesk 安装／数据目录（含各用户 `AppData\...\Autodesk`）、授权相关可执行文件、检测到的 Autodesk 主程序，以及一组 Autodesk 文件扩展名（`dwg`、`rvt`、`ipt`、`max`…） |
| Defender 其他 | 检测到的 Autodesk 主程序加入受控文件夹访问（Controlled Folder Access）允许列表；模式 1 临时关闭网络文件扫描、模式 2 恢复 |
| 服务 | 名称含 `Killer` 的网络服务停止并设为禁用（备份原状态） |
| 注册表 | 补回缺失的 `Common AppData`；移除指定 Autodesk 相关可执行文件上的 IFEO `Debugger`（先备份原值） |

**备份与还原**
- 备份位置：`%LOCALAPPDATA%\deitech_AutodeskFix\backups\`（`backup_*.json`）。
- 还原模式按“由旧到新”合并备份后还原，并将已使用的备份归档到 `restored_*` 子文件夹。
- **还原不会**移除 Defender 排除，也**不会**重建已删除的防火墙 Block 规则（后者仅记录在备份中供参考）。

---

## 🔐 文件完整性（SHA-256）

```text
Autodesk-Fix.ps1
SHA-256: BE2F2EB3E77DAB8F25893ED876CD7D78627FF7CBCEB6C2D0E9BF9EF998CF222A
```

在 PowerShell 校验：

```powershell
(Get-FileHash .\Autodesk-Fix.ps1 -Algorithm SHA256).Hash
```

> 用 `irm | iex` 执行时不会经过哈希校验；如需校验，请改用下载方式。

---

## 🖥️ 系统需求

- Windows 10 / 11、PowerShell 5.1（系统内置）。
- 管理员权限（UAC）。
- 若由第三方杀毒软件接管防护，Defender 相关步骤可能被略过。
- 脚本输出为纯 ASCII 英文，避免 PowerShell 5.1 编码乱码。

---

## 🧩 另有：原生诊断 GUI（开发中）

另有以 Rust + Slint 开发的原生 Windows 诊断与修复程序（只读扫描、预览、备份与还原框架），**目前开发中并暂时冻结，尚未发布可下载的可执行文件**；其“不创建 Allow 规则、不加广泛 Defender 排除”等保守策略**与本脚本的行为不同**，请勿混淆。

---

## ❓ 常见问题 (FAQ)

<details>
<summary><b>一定要用管理员运行吗？</b></summary>

是。脚本会修改 Defender、服务、注册表与防火墙；执行时会自动请求 UAC。

</details>

<details>
<summary><b>可以保证修好我的 Autodesk 问题吗？</b></summary>

不能。脚本只处理常见的杀毒、防火墙、IFEO 与服务冲突；若原因在别处（日志、依赖组件、授权账号等），仍需另行排查。

</details>

<details>
<summary><b>安装完成后要做什么？</b></summary>

建议再执行一次模式 `2`（Post-Install），以恢复网络文件扫描。若要撤销服务／注册表更改，执行模式 `3`。

</details>

---

## 💬 问题反馈与支持

- 🐛 **错误报告与功能建议**：[Issues 页面](https://github.com/robert820/autodesk-cad-suite-assistant/issues)
- 🌐 **得翼科技官方网站与博客**：[https://blog.dei3c.com](https://blog.dei3c.com)

---

## ⚠️ 免责声明与授权

本脚本按现状（AS IS）提供，不附任何明示或默示保证。执行会更改系统安全设置，风险由用户自行承担；得翼科技（DEI 3C）不对因使用本脚本造成的任何损失负责。建议先备份重要数据，并在了解各步骤后使用。

Copyright © 2026 得翼科技 DEI Tech (DEI 3C). All rights reserved. 本软件为专有免费软件（Proprietary Freeware），非开源许可，完整条款见 [LICENSE](../../LICENSE)；第三方组件声明见 [THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md)。
