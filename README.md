# Disenchantry i18n

`Disenchantry` 的本地化插件（当前为简体中文），以**独立插件**的形式实现：

- 不修改 `Disenchantry` 目录下的任何文件；
- 上游发布新版本时，直接覆盖 `Disenchantry` 即可，汉化不受影响；
- 通过 TOC 的 `## Dependencies: Disenchantry` 保证先加载上游、再加载本插件；
- 仓库的 Release 会**把上游原版和本插件打包成一个压缩包**，解压即可使用。

上游项目：https://www.curseforge.com/wow/addons/disenchantry

## 覆盖范围

- 主窗口、紧凑窗口、设置窗口、黑名单窗口、统计窗口、诊断/复制窗口、预测与显示窗口中的标题、按钮、复选框、标签、提示和说明文字；
- 物品列表：预测行的“分解价值 / 利润（商人 / 拍卖行）”、套装标记、物品等级与数量等文本；
- 拍卖行面板：按钮、提示、状态行（扫描阶段、计数、轮次）、表头与排序箭头、范围与空列表提示，以及“价格来源”下拉按钮；
- 鼠标提示：分解产出、期望价值、Arcane Salvager 对比、样本说明、未验证物品提示，以及小地图按钮的鼠标提示；
- 聊天与诊断输出：`Disenchantry:` 前缀的打印消息、诊断报告、未学会专业的提示；
- 设置中的别名：Auctionator、TSM DBMarket 等专有名称保持原文。

上游已自带 `zhCN` 词条但会随客户端语言重置的文本，统一由本插件在运行时写回中文；上游硬编码的英文（未走 `App.L` 的部分）通过控件 `SetText`、聊天和提示框钩子替换。存档键、逻辑键、物品链接与媒体资源名不做翻译，因此不会破坏配置和物品数据库查找。

## 安装

方式一（推荐）：从 Releases 下载 `Disenchantry-<上游版本>-i18n.zip`，解压后把
`Disenchantry` 和 `Disenchantry_i18n` 两个文件夹一起放进 `Interface\AddOns\`。

方式二：已经装好上游 `Disenchantry` 的，只把 `Disenchantry_i18n`
文件夹放进 `Interface\AddOns\` 即可。

## 已知限制

- 插件列表里的插件名来自上游 TOC，仍是 `Disenchantry`（本插件在列表里显示为 `Disenchantry 简体中文`）；
- 玩家自己输入的内容（设置里的数字输入框等）不会做任何替换；
- 下游其他插件直接读取上游私有表而生成、且不经过本插件拦截点的文本可能仍为英文；
- 上游若把某些文本改成图片或把字符串拼进不可拦截的 API，这部分无法汉化。

## 自动更新与发布

`.github/workflows/bundle-release.yml` 会每天检查一次 CurseForge 上游：

1. 读取 `disenchantry` 的最新正式版文件；
2. 下载上游压缩包，从 TOC 解析版本号；
3. 如果同版本还没发布过，就把上游原版 + `Disenchantry_i18n` 一起打包；
4. 用**与上游版本同名的 tag**（如 `v1.3.9`）创建 Release，资产名为
   `Disenchantry-<版本>-i18n.zip`。

手动触发 workflow 时勾选 `force`，可以在上游版本不变的情况下重新打包（用于本地化词条更新）。

## 上游更新后的维护流程

1. Release 包自动跟进上游版本；
2. 进游戏输入 `/dei18n`，如果显示的上游版本与当前不一致，说明有新版本需要核对；
3. 输入 `/dei18n missing` 查看没有命中的英文文本；
4. 词条翻译更新到 `Locales.lua`（`ns.KEY_ZH` / `ns.EN_ZH` / `ns.FORMATS`），硬编码英文和动态文本规则更新到 `Localization.lua`；
5. 更新 `Locales.lua` 里的 `ns.UPSTREAM_VERSION` 和 TOC 的 `## X-Upstream-Version`；
6. 提交后手动触发 workflow 并勾选 `force`，刷新同版本 Release 资产。

`/dei18n missing` 记录的是运行期间实际出现过的未翻译文本，不会误报已经翻译的内容。

## 命令

| 命令 | 说明 |
| --- | --- |
| `/dei18n` | 显示本地化版本、上游版本、钩子状态和未翻译条目数量 |
| `/dei18n missing` | 列出运行期间收集到的未翻译英文文本 |
| `/dei18n clear` | 清空未翻译文本记录 |
| `/dei18n reload` | 重新应用词条与界面/提示框钩子 |
| `/dezh` | 同上，兼容短命令 |
