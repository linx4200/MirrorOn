# MirrorOn

<p align="center">
  <img src="Support/AppIcon-source.png" alt="MirrorOn 图标" width="128">
</p>

[English](README.md) | [简体中文](README.zh-CN.md)

MirrorOn 是一个轻量的 macOS 菜单栏工具，用来快速切换外接显示器是否镜像内建显示器。

- 常驻菜单栏
- 一键切换镜像状态
- 支持全局快捷键

默认快捷键：`Control + Command + M`

## 下载

可以从本仓库的 GitHub Releases 页面下载最新的 DMG。

## 工作方式

当连接外接显示器后，MirrorOn 可以让你在以下两种状态间快速切换：

- 镜像内建显示器
- 不镜像，独立使用外接显示器

你既可以从菜单栏触发这个操作，也可以使用全局快捷键。

## 在 macOS 上打开下载后的应用

如果你从 GitHub 下载 `MirrorOn.dmg` 后被 macOS 拦截，这是当前未公证版本的预期行为。

你可以通过下面的方式打开：

1. 打开 DMG，并将 `MirrorOn.app` 拖到 `Applications`。
2. 在 Finder 中进入 `Applications`。
3. 右键点击 `MirrorOn.app`，选择 `Open`。
4. 在确认弹窗中再次点击 `Open`。

如果 macOS 仍然阻止启动：

1. 打开 `System Settings`。
2. 进入 `Privacy & Security`。
3. 滚动到页面靠下的安全设置区域。
4. 找到 `MirrorOn` 后点击 `Open Anyway`。

只有当你确认应用来自可信来源时才这样做，例如本仓库的 GitHub Releases 页面。

## 分发说明

当前构建已经适合通过 GitHub Releases 分发，但还没有经过 Apple 公证。

- 应用目前使用 ad hoc 签名进行打包。
- 其他用户首次打开时，macOS Gatekeeper 可能会给出安全提示。
- 如果要更顺畅地公开分发，下一步应补上 `Developer ID` 签名和 notarization。

## 给开发者

开发、构建、打包和发布相关说明请见 [DEVELOPMENT.md](DEVELOPMENT.md)。
