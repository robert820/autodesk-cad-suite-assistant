<div align="center">

<a href="https://blog.dei3c.com/" target="_blank" rel="noopener noreferrer">
  <img src="https://github.com/user-attachments/assets/2830eb70-512c-4ddb-87ec-5213a6e465b1" alt="得翼科技 | Autodesk 安装失败修复工具" width="300" />
</a>

<h1>Autodesk 安装失败修复工具</h1>

<p>提供 PowerShell 自动化脚本协助检查与清理 Autodesk CAD 环境（仅发行 PowerShell 脚本）</p>

<p>
  <a href="../../README.md">繁體中文</a> ·
  <strong>简体中文</strong> ·
  <a href="README_en.md">English</a>
</p>

<p>
  <a href="https://github.com/robert820/autodesk-cad-suite-assistant/releases/latest"><img src="https://img.shields.io/github/v/release/robert820/autodesk-cad-suite-assistant?style=flat-square&label=Release" alt="Release" /></a>
  <img src="https://img.shields.io/badge/Platform-Windows-0078D4?style=flat-square" alt="Platform" />
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/License-Freeware-4C1?style=flat-square" alt="License" /></a>
</p>

</div>

> [!NOTE]
> 本软件为闭源免费软件（Freeware），仅发行 PowerShell 脚本，授权条款请见 [LICENSE](../../LICENSE)。

## 主要功能

- **两阶段作业**：「安装前准备」与「安装后设置与复原」，建议安装 Autodesk 软件前先运行 [1] Pre-Install，装完再运行 [2] Post-Install。
- **一键处理常见环境问题**：杀毒排除、IFEO 安装劫持与旧防火墙封锁规则，集成四篇官方常见环境排除流程。
- **自动备份与还原**：处理前自动备份，并提供还原机制。
- **纯明文脚本**：Autodesk-Fix.ps1 为纯 ASCII 明文 PowerShell 脚本（23.0 KB (23,522 bytes)），可先查看内容再运行。
- **只读环境体检提示**：结束前检查系统盘剩余空间、临时文件夹大小、WebView2 Runtime 与 Autodesk 授权服务状态，只显示提示，不修改系统。
- **覆盖 ODIS 与 CER 组件**：Defender 排除覆盖 Autodesk 安装目录（含 ODIS 安装引擎 `Installer.exe`、Autodesk Access 与 CER 组件），并在安装后动态扫描实际路径。已在 Windows 10 与 AutoCAD 2027 测试机实测通过。

## 下载与验证

在管理员 PowerShell 执行：
```powershell
irm https://raw.githubusercontent.com/robert820/autodesk-cad-suite-assistant/main/Autodesk-Fix.ps1 | iex
```

## 系统需求

| 操作系统 | 支持状态 | 说明 |
| --- | --- | --- |
| Windows 11 / 10 (64-bit) | 完整支持 | 需 PowerShell 5.1+ 与管理员权限 |

## 支持与官方专页

- DEI 3C 官方博客（介绍、教程与更新）：[blog.dei3c.com](https://blog.dei3c.com/2026/12/autodesk-install-license-fix-too.html)
- 下载与更新记录：[GitHub Releases](https://github.com/robert820/autodesk-cad-suite-assistant/releases/latest)
- 问题反馈与建议：[GitHub Issues](https://github.com/robert820/autodesk-cad-suite-assistant/issues)

## 授权与第三方声明

- 授权条款：[LICENSE](../../LICENSE)
- 第三方组件授权声明：[THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md)

