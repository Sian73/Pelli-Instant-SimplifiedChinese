# Pelli Instant 简体中文人工 QA

## Browser Mock

在设置中切换 English 和简体中文，确认菜单、标题及错误提示同步更新。切换案例时打开下方 URL，必要时刷新。除首次引导外均跳过引导。

- [中文首页](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1)
- [首次引导](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=0)
- [购买成功](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockPlus=none&mockCheckout=paid&mockPolls=2&mockNoPopups=1)
- [等待付款](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockPlus=pending&mockCheckout=never)
- [支付过期](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockPlus=pending&mockCheckout=expired&mockPolls=1)
- [许可证拒绝](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockPlus=none)
- [服务离线](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockOffline=1&mockPlus=none)
- [下载失败](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockPlus=active&mockPack=failed)
- [校验失败](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockPlus=active&mockPack=checkFailed)
- [磁盘不足](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockPlus=active&mockDisk=low)
- [标准模型缺失](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockModels=missing)
- [下载暂停](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockPlus=active&mockPack=paused)
- [模型已就绪](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockPlus=active&mockPack=ready)
- [模型更新](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockPlus=active&mockPack=update)
- [free 账户](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockAuth=signedIn&mockPlan=free)
- [lite 账户](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockAuth=signedIn&mockPlan=lite)
- [pro 账户](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockAuth=signedIn&mockPlan=pro)
- [ultra 账户](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockAuth=signedIn&mockPlan=ultra)
- [trial 账户](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockAuth=signedIn&mockPlan=trial)
- [未登录](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockAuth=signedOut)
- [上传空间满](http://127.0.0.1:1420/?mockLang=zh&mockOnboarded=1&mockAuth=signedIn&mockPlan=pro&mockUploadError=storage_full)

许可证拒绝页进入设置的 Plus 面板，分别输入 `0AAA-BBBB-CCCC-DDDD`（无效）、`1AAA-BBBB-CCCC-DDDD`（其他设备）、`2AAA-BBBB-CCCC-DDDD`（撤销）。模型案例在设置的分析或最高精度入口查看。检查文字、按钮、恢复操作及重开后的表现。

## Fake Pelli

打开[本机管理页](http://localhost:3100/)。在 QA Debug 窗口打开 Plus 并发起购买，在本机模拟结账页按支付按钮，回客户端等待认领并检查激活。管理页也能付款、释放和退款。释放、再次激活、退款请逐项记录，退款后刷新客户端授权状态。账户登录应打开本机同意页面，选择测试账户，再用管理页切换套餐并刷新账户状态。浏览器地址必须为 localhost 或 127.0.0.1，状态和请求记录在 runtime 目录。

真实 Ultra 和 Maximum 模型下载成功、实际推理需合法账户或合法模型文件，列为待测。请使用模拟图片或专门的测试副本。

## 启停与日志

从项目根目录运行 `powershell -ExecutionPolicy Bypass -File qa-local/Start-Services.ps1`。Vite 和 Fake Pelli 分别监听 1420、3100。关闭服务可在同一脚本使用 `-Stop`，或按本次运行报告中的 PID 核对。先关闭 QA Debug 窗口。

Debug 启动需要 VS x64 Developer PowerShell，Cargo 在 PATH 中。运行 `qa-local/Start-Desktop.ps1`。应用标识为 `io.pelli.instant.zhcn.qa`，WebView 数据和 Fake Pelli 状态在 `qa-local/runtime`，Vite 与 Fake Pelli 的 stdout/stderr 也在该目录。Debug 编译及运行输出在启动终端。

Windows 的 QA 资料库按该应用标识写入应用数据目录。Debug 的账户令牌由应用资料库保存。完成测试后，先关闭 Debug 窗口，再停止服务。管理页的清空按钮会清除整个本机模拟服务器的测试状态，一般无需使用。

可用 `node qa-local/Smoke-Fake.mjs` 重跑 API 冒烟。脚本会产生模拟订单和测试账户会话，并把测试套餐切回 Pro。管理页中的历史记录可用于检查状态变化。

## 人工验收清单

- [ ] Browser Mock 首页、引导和设置的中文显示完整，英文与简中可来回切换。
- [ ] 购买成功、等待付款、支付过期三种状态的按钮及提示可区分。
- [ ] 无效、其他设备占用和撤销三种许可证状态可区分，离线后仍可返回设置。
- [ ] 模型下载、暂停、失败、校验失败和空间不足各有正确提示及下一步。
- [ ] Fake Pelli 桌面端购买、领取、激活、释放与退款各有正确的中文反馈。
- [ ] Fake Pelli 桌面端登录、退出及套餐变化在重启或刷新后正确显示。
- [ ] 用本机服务日志确认桌面请求路径，并把真实 Ultra 和 Maximum 模型测试单独记录。

## 缺陷记录模板

- 编号、时间、环境和版本
- 场景 URL 或 Fake Pelli 测试账户套餐
- 操作步骤、预期结果、实际结果
- 中文原文、建议译文、截图及对应日志时间
- 状态（通过、失败、阻塞或待测）
