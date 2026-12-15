# 更新日志

## v1.1 — 2026-12-15

当前公开发布版本（词典基线 Screen Studio 4.2.1）。

### 其他

- 在工具底部、README、安装说明与 Release 说明中加入作者另一款作品 CutGuild 的金色品牌入口（版本号不变）


### 汉化覆盖

- 主窗口渲染层：DOM 文本、`placeholder`、`title`、`aria-label`、`alt`、`data-tooltip`
- 早期初始化窗口（preload 注入）
- 主进程逐窗口注入（`about:blank` 窗口也生效）
- 菜单栏、窗口标题、原生对话框、系统通知
- 语言声明：`zh-Hans.lproj` + `CFBundleLocalizations` + `CFBundleDevelopmentRegion`，让系统菜单和 Dock 菜单也跟着中文走
- 词库 3029 条，随构建自动同步
- 4.2.1 新增文案：智能体 / MCP 设置、团队预设、录制标记、YouTube Shorts 预览、Shift 快键显示等
- 设备选择菜单的 `Default` 徽标（`badge` 字段）、日志级别 `Info / Verbose / Warn`、
  托盘与程序坞菜单项纳入翻译
- 修复动态文案模板 `\1` 引用在 JavaScript 中不生效的问题（`5 seconds` 等现在正确显示为 `5 秒`）
- 新增未译文本收集：渲染层写入 `zh-misses.json`，主进程/原生菜单写入 `zh-misses-main.json`，便于后续版本补译

### 运行前检查

界面固定显示三项，**全部通过才能点「开始汉化」**：

1. **已找到 Screen Studio** —— 未找到时给「选择位置…」手动指定
2. **Screen Studio 已启动过** —— 系统要完成注册，权限才可判定
3. **App 管理权限已开启** —— 由引擎实际写一次文件判断，写不进去就是未开启

任一项不通过时，「开始汉化」置灰；提示里会说明具体原因并给出下一步
（去「隐私与安全性 → App 管理」授权，或先去掉下载隔离标记）。

### 关键修复

- **汉化后 App 无法启动**：重签名不再带 `--options runtime`。
  hardened runtime 要求签名锚定受信任的开发者身份，本地自签名证书满足不了，
  系统会以「adhoc signed or signed by an unknown certificate chain」直接拒绝启动。
  只保留 `--deep`（Electron 必须逐层签名，否则 dyld 报 `Library missing`）。
- **「系统不允许修改 Screen Studio」**：多半是 App 带着下载隔离标记，
  提示里直接给出 `xattr -cr` 与授权两种解法，而不是干巴巴报错退出。
- 证书未被信任时自动加入用户级信任，不再静默降级成 ad-hoc。
- **4.2.1 系统菜单残留英文**：`Window`、`Clear recently opened documents...` 等 role 型菜单项
  在菜单构建后才由 Electron 填入标签，之前在应用菜单之外的 Dock 菜单上没被替换；
  现在构建菜单后立即按 role 重新标注，并补全中文 role 映射。

### 体验

- 汉化结束输出体检：词典条目数 / 注入文件数 / 目标版本
- 日志框随进度自动滚到底，汉化过程中能一直看到最新一行
- 权限探测放到后台执行，窗口打开不再卡顿；完成后自动刷新检查项
- 汉化结束后自动刷新状态，备份刚生成时「恢复英文原版」立即可用
- 版本与词典不一致时给橙色提示，说明新增界面可能仍是英文
- 「运行前检查」标题加大，「重新检查」改为带图标的紫色半透明按钮
- 未安装 Screen Studio 时只保留一条带「选择位置」的提示，不堆无用信息

### 构建

- 词库条数由构建脚本从 `dict.json` 自动写入，不再手写
- 组装与签名改在 `/tmp` 完成后再搬回，避开 Finder 写回 `com.apple.FinderInfo`
  导致的 `resource fork, Finder information, or similar detritus not allowed`

### 打包与干净安装

- 运行时完全自包含：App 内置汉化引擎，**不依赖 Python、Node、Homebrew 或任何第三方运行时**
- 移除未使用的 LaunchAgent 监控（watchdog）代码，安装后不留下后台服务
- 删除旧的 `build/install.sh`（带 `--options runtime`，会导致 App 无法启动）与未使用的 entitlements 资产
- `apply.sh` 改为直接调用内置引擎，不再依赖 Node
- 首次运行先准备并验证本地签名证书（如未信任会自动加入用户信任并弹出系统授权），
  未通过前不改动 Screen Studio，避免签出无法启动的 App
- 不再编译闲置的 `Engine.swift`（保留为纯 Swift 参考实现）
- 新增 `tools/audit_distribution.py`：发布前一键检查 DMG/App 文件清单、外部依赖、后台钩子、
  签名、文档哈希、公开仓库边界
