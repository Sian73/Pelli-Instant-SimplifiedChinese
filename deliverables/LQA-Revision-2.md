# Simplified Chinese Localization — LQA Revision 2

| 缺陷 | 状态 | 资源键与修订 |
|---|---|---|
| QA-01-LQA-010（S3） | 已通过人工复测 | `review.sensitivityBody` 使用「调整即时生效，不影响您的手动标记。」 |
| QA-01-LQA-011（S3） | 已通过人工复测 | `plus.headline` 使用「重要的拍摄，值得更精细的选片。」。`plus.lead` 使用「婚礼、合影、活动摄影：Plus 能够识别免费版可能遗漏的细节。」。 |

本轮在 `feat/zh-cn` 的现有工作树上编辑 `src/lib/i18n/locales/zh.ts`，仅替换三条字符串（3 增 3 删）。`src/components/plus/PlusDialog.tsx` 增 6 行、删 1 行，只有简中标题在第一个中文逗号后加换行。字号、字重、行距及已有卡片样式保留，行内文字仍可在狭窄空间自然换行。第一轮改动继续保留在工作树。

TypeScript 类型检查和 4 个前端测试文件的 62 项测试通过。Browser Mock 验证了面板新说明及中文标题两行显示。用多个浏览器视口检查了标题宽度，未观察到标题横向溢出。英语、法语抽查验证两者原文和无强制换行的渲染路径。其他非中文语言走同一路径。多档实际 Windows DPI 未自动修改及验证，留给人工复测。

Fake Pelli Debug 通过本机 Vite 加载前端资源。项目负责人已确认本轮人工复测通过。两张 Browser Mock 截图分别为 `LQA-010-Sensitivity.jpg` 和 `LQA-011-Plus.jpg`。
