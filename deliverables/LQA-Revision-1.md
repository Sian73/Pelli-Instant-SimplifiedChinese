# Pelli Instant 简体中文 LQA Revision 1

状态：QA-01-LQA-001～009 全部通过人工验收。

本地分支为 `feat/zh-cn`，基于 `b9fbe61`。下表的资源键均位于 `src/lib/i18n/locales/zh.ts`。

| 验收项 | 实施结果及资源键 |
|---|---|
| QA-01-LQA-001 S2 | 统一模型名称及「分析精度」。覆盖 `settings.analysis.precision` 下的栏目、选项及下载状态，`analysis.rerunMaximum`、`analysis.maximum`、`onboarding.precision.body`、`plus.benefits.maximum.title`、`plus.success` 的权益说明、`plus.settings.freeBody` 和 `stats.table.precision`。 |
| QA-01-LQA-002 S3 | `preAnalysis.sensitivity` 使用「筛选灵敏度」，`review.sensitivity` 使用「灵敏度」，`review.sensitivityTitle` 使用「调整筛选灵敏度」。严格、均衡、宽松保留。 |
| QA-01-LQA-003 S3 | `stats.local` 使用「仅在本地计算，绝不上传」，限定在详细统计提示。 |
| QA-01-LQA-004 S3 | `settings.about.openSource` 使用完整指定文案。 |
| QA-01-LQA-005 S3 | `settings.cache.size` 和 `settings.cache.clearHint` 使用指定标题及说明。「清除缓存」按钮保留。 |
| QA-01-LQA-006 S3 | `home.dropTitle` 和 `home.dropCompact` 使用指定标题。两处副标题保留。 |
| QA-01-LQA-007 S3 | `settings.general.background.title/hint` 使用指定文案，`machine` 和 `machineCores` 使用「当前电脑」，保留硬件变量及单位。 |
| QA-01-LQA-008 S3 | `settings.analysis.intro` 使用指定说明。「分析」保留。相关调整覆盖 `preAnalysis.criteria/remember/artisticBlurDetail`、`review.criteriaCustom/tabs/empty`、审阅状态标签、`export` 下的待审阅范围、`stats` 下的项目和审阅用语。拍摄日期、拍摄信息等摄影语境保留。 |
| QA-01-LQA-009 S3 | `plus.included`、`plus.settings.accountHint` 及购买弹窗的 `plus.accountTitle/accountBody` 使用指定文案。「登录」按钮保留。 |

## 差异与验证

- 中文资源 45 行替换。长模型名称在约 655 像素宽的 Mock 视口中曾出现逐字换行，另对 `src/components/precision/PrecisionChoice.tsx` 做了 4 增 2 删的排版调整，把容量、免费和 Plus 标签放到独立一行。选择动作和功能逻辑不变。
- TypeScript 类型检查通过，Vitest 23 个文件、189 项通过，包括资源完整性和占位符检查。差异检查通过。
- Browser Mock 检查了首页、常规、分析、Plus、缓存、关于和审阅工具栏。窄窗口下，分析卡片标题、Plus 购买按钮和账户说明复查无明显裁切。隔离 Debug 已重启并确认加载新版首页和「待审阅」。
- 完整 DPI、不同窗口宽度及各模型下载状态的桌面视觉验收仍待人工复测。正式安装包未重建。

## 上游技术问题

- **导入提示与桌面行为不一致。** `src/hooks/use-folder-drop.ts:28` 仅取首个拖入路径，`crates/cull-engine/src/lib.rs:516` 拒绝非目录。因此桌面端接受一个包含照片的文件夹，单独的照片文件不能按当前入口导入。Browser Mock 把首个拖入项的名称拼成模拟路径，不能用于证明桌面支持文件拖放。本轮保留指定标题和副标题，导入逻辑未改。
- **硬件栏把可用并行度显示为核心数。** `crates/cull-engine/src/commands.rs:125` 将 `system::cpu_cores()` 送给前端。该函数在 `crates/cull-engine/src/system.rs:116` 调用 `std::thread::available_parallelism()`，失败时回退到 4。它测的是进程可用并行度，常见 Windows 配置下可包含 SMT 逻辑线程。Ryzen 5 5600X 的 6 核 12 线程与界面报 12 一致。仅按要求改了前缀，保留「核心」和检测行为，技术修正交给上游。
- AI Search 词汇、分词、算法及 Standard／Maximum 实机对照延续原 QA 范围，等待正式 Plus 试用。
