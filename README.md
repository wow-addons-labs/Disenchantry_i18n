# Disenchantry i18n

`Disenchantry` 的简体中文本地化项目，采用**发布时给上游源码打补丁、打成整合包**的方式：

- 仓库里只保存简体中文语言包 `zhCN.lua` 和构建期补丁脚本，不再发布第二个运行时插件；
- Release 会下载 CurseForge 上游，把 `zhCN.lua` 放到 `Locales/zhCN.lua` 并插入 TOC，同时对少量硬编码英文做源码替换；
- 最终压缩包里只有一个已经整合好的 `Disenchantry` 文件夹，解压放进 `Interface/AddOns` 即可；
- 没有运行时钩子、全局函数覆盖或界面拦截，不会引入插件污染（taint），也不影响其他语言客户端。

上游项目：https://www.curseforge.com/wow/addons/disenchantry

## 实现方式

上游自带 `Locales/Additional.lua` 与 `Locales.lua` 组成的语言表。构建时补丁做三件事：

1. **复制语言包**：把 `zhCN.lua` 复制为暂存目录里的 `Locales/zhCN.lua`，并在 TOC 中插到 `Locales\Additional.lua` 之后、`Locales.lua` 之前加载；
2. **填充中文词条**：`zhCN.lua` 把 237 条简体中文写入 `ns.LocaleCatalog.zhCN`，`Locales.lua` 初始化时只对 `zhCN` 客户端启用这些词条，其余客户端继续使用上游原文；
3. **替换硬编码英文**：`scripts/patch-rules.js` 列出上游源码里未走语言表、直接写死的英文，构建时替换为 `ns.Localize("English", "中文")`。`ns.Localize` 仅在 `GetLocale() == "zhCN"` 时返回中文，其余客户端（包括 ruRU 分支）保留上游原文；
4. **TOC 元数据**：补充 `## Title-zhCN` 与 `## Notes-zhCN`，让插件列表在简体中文客户端显示中文名称和说明。

所有修改只发生在 release 工作流的暂存目录中，仓库外或工作区里的上游源码不会被改动。存档键、逻辑键、物品链接、媒体资源名和脚本内部标记都不翻译。

## 覆盖范围

- 主窗口、紧凑窗口、设置窗口、黑名单窗口、统计窗口、诊断/复制窗口、预测与显示窗口中的标题、按钮、复选框、标签、提示和说明文字；
- 物品列表：预测行的“分解价值 / 利润（商人 / 拍卖行）”、套装标记、物品等级与数量等文本；
- 拍卖行面板：按钮、提示、状态行（扫描阶段、计数、轮次）、表头与排序箭头、范围与空列表提示，以及“价格来源”下拉按钮；
- 鼠标提示：分解产出、期望价值、Arcane Salvager 对比、样本说明、未验证物品提示，以及小地图按钮的鼠标提示；
- 聊天与诊断输出、统计汇总行中的标签与标点；
- 专有名称（Auctionator、TSM DBMarket、Arcane Salvager、Disenchantry 等）保持原文。

## 安装

从 Releases 下载 `Disenchantry-<上游版本>-i18n.zip`，解压后把里面的 `Disenchantry` 文件夹放进 `Interface\AddOns\`，覆盖同名旧文件夹即可。

> 如果之前装过旧版运行时叠加层 `Disenchantry_i18n`，请把它删除，避免重复加载两套汉化。

## 仓库结构

| 路径 | 说明 |
| --- | --- |
| `zhCN.lua` | 简体中文语言包（237 条词条），文件头 `-- Upstream-Version:` 声明适配的上游基线版本 |
| `scripts/patch-rules.js` | 上游硬编码英文的精确替换清单（`find` 必须恰好出现 1 次） |
| `scripts/patch-upstream.js` | 构建期补丁脚本：复制语言包、修改 TOC、应用源码替换、校验词条覆盖与版本 |
| `.github/workflows/bundle-release.yml` | 自动检查上游并打包发布整合包 |

## 本地构建与验证

需要 Node.js（仅使用内置模块）。把上游复制到一个临时暂存目录后执行：

```bash
node scripts/patch-upstream.js staging/Disenchantry
```

脚本会：

- 复制 `zhCN.lua` 到 `staging/Disenchantry/Locales/zhCN.lua` 并更新 TOC；
- 应用 `scripts/patch-rules.js` 中的所有替换；任意一条找不到或出现多次会直接失败，避免上游改写后静默漏翻；
- 对比 `zhCN.lua` 声明版本与上游 TOC 版本，不一致时警告；
- 检查上游全部词条键是否被 `zhCN.lua` 覆盖，缺失时警告并列出键名（缺失键会回退到上游自带文本）。

## 上游更新后的维护流程

1. 修改 `zhCN.lua` 补充/修正词条；如果上游新增了硬编码英文，在 `scripts/patch-rules.js` 增加对应规则；
2. 把 `zhCN.lua` 头部 `-- Upstream-Version:` 更新为新的上游版本；
3. 本地对上游副本运行一遍 `node scripts/patch-upstream.js`，确认没有替换失败、版本警告或缺少词条警告；
4. 提交后手动触发 workflow 并勾选 `force`，刷新同版本 Release 资产。

## 自动更新与发布

`.github/workflows/bundle-release.yml` 每天检查一次 CurseForge 上游：

1. 读取 `disenchantry` 的最新正式版文件，下载并解压到 `staging`；
2. 从 TOC 解析版本号，检查本地化基线与 Release 是否已存在；
3. 同版本尚未发布（或手动触发勾选 `force`）时，运行 `scripts/patch-upstream.js` 给暂存的上游打补丁；
4. 只把打好补丁的 `Disenchantry` 文件夹打包为 `Disenchantry-<版本>-i18n.zip`；
5. 用与上游版本同名的 tag（如 `v1.3.9`）创建或更新 Release。

## 已知限制

- 上游新增且 `zhCN.lua` 尚未覆盖的词条会回退到上游自带文本，需要更新语言包后重新发布；
- 玩家自己输入的内容（设置里的数字输入框等）不做替换；
- 上游若改变硬编码文本、TOC 结构或语言表机制，补丁脚本会报错，需要同步更新 `scripts/patch-rules.js` 或补丁逻辑。
