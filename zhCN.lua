-- Disenchantry 简体中文语言包
-- 构建时由 scripts/patch-upstream.js 复制到上游 Locales/zhCN.lua 并插入 TOC。
-- Upstream-Version: 1.3.9
-- 只包含显示文本：词条键名、存档键与逻辑键保持不变。
local _, ns = ...

ns.LocaleCatalog = ns.LocaleCatalog or {}
local target = ns.LocaleCatalog.zhCN or {}
ns.LocaleCatalog.zhCN = target

-- 仅简体中文客户端返回中文，其余客户端保留上游原文。
function ns.Localize(english, chinese)
    if GetLocale() == "zhCN" then return chinese end
    return english
end

local entries = {

    -- ADDED
    ["ADDED_AUTO"] = "该物品无法分解，已加入排除列表",
    ["ADDED_MANUAL"] = "物品已加入排除列表",
    -- AH
    ["AH_ALL_MATERIALS"] = "所有材料",
    ["AH_BROWSE"] = "正在加载列表…",
    ["AH_BUYOUT"] = "一口价",
    ["AH_CLOSED"] = "拍卖行已关闭，结果可能过期",
    ["AH_COMPLETE"] = "扫描完成",
    ["AH_COUNTS"] = "候选 %d/%d · 拍卖 %d · 符合 %d · 缺少数据 %d",
    ["AH_DE_VALUE_LOT"] = "每笔分解价值",
    ["AH_DE_VALUE_PER_ITEM"] = "单件分解价值",
    ["AH_DISENCHANT_MATERIAL"] = "分解材料",
    ["AH_EMPTY"] = "暂无可盈利的拍卖。",
    ["AH_FAILED"] = "请求失败，请重新扫描。",
    ["AH_FILTERING"] = "正在筛选价格…",
    ["AH_HINT"] = "显示每笔拍卖的期望价值，不含手续费。滚轮可滚动列表，点击物品展开拍卖，点击列标题排序。",
    ["AH_IDLE"] = "点击扫描。所选价格来源必须提供材料价格。",
    ["AH_INCLUDE_LOSSES"] = "包含亏损",
    ["AH_INCOMPLETE"] = "部分物品缺少价格或数据。",
    ["AH_INITIAL_SCAN"] = "首次扫描：",
    ["AH_INTERRUPTED"] = "其他拍卖搜索中断了扫描。",
    ["AH_ITEM"] = "物品",
    ["AH_LOADING"] = "正在加载物品数据…",
    ["AH_LOSSLIMIT"] = "没有符合亏损上限的拍卖。",
    ["AH_MATERIALEMPTY"] = "没有符合所选材料的拍卖。",
    ["AH_MAXIMUM_LOSS_PER_LOT"] = "每笔最大亏损",
    ["AH_MINIMUM"] = "每笔最低利润",
    ["AH_MONITORING"] = "将在5秒后再次扫描。",
    ["AH_NOMATCH"] = "没有达到最低利润的拍卖。",
    ["AH_PROFIT"] = "利润",
    ["AH_PROFIT_EXCLUDING_DROPS_WITH_CHANCE"] = "扣除掉率不超过1%的材料后的利润：",
    ["AH_PROFIT_PERCENT"] = "利润率 %",
    ["AH_QTY"] = "数量",
    ["AH_RANGE"] = "显示 %d–%d，共 %d",
    ["AH_ROUND"] = "第%d轮 · 分组 %d · 已过滤 %d · 等待数据 %d · 无变化 %d",
    ["AH_SCAN"] = "扫描",
    ["AH_SEARCH"] = "正在检查候选物品…",
    ["AH_SHOW_DISENCHANTRY_AUCTION_TAB_AFTER_RELOAD"] = "在拍卖行显示 Disenchantry 标签页（/reload 后生效）",
    ["AH_SNIPER"] = "持续扫描：",
    ["AH_STALLED"] = "列表停止更新。请停止其他扫描，使用 /ed check 诊断。",
    ["AH_STOP"] = "停止",
    ["AH_STOPPED"] = "已停止，仅显示部分结果",
    ["AH_TIMEOUT"] = "服务器超时，请重新扫描。",
    ["AH_UNSUPPORTED"] = "不支持此拍卖行界面。",
    -- AUCTIONATOR
    ["AUCTIONATOR_AVERAGE"] = "平均价格（%d天）",
    ["AUCTIONATOR_LAST"] = "最近记录价格",
    ["AUCTIONATOR_SOURCE"] = "Auctionator价格来源",
    ["AUCTIONATOR_SOURCE_HINT"] = "平均价格使用Auctionator设置的时间范围。无历史记录时价格未知。TSM优先。",
    -- BIND
    ["BIND_ACCOUNT_SHORT"] = "战团",
    ["BIND_EQUIP_SHORT"] = "装绑",
    ["BIND_PICKUP_SHORT"] = "拾绑",
    -- BLACKLIST
    ["BLACKLIST_CLEARED"] = "排除列表已清空。",
    ["BLACKLIST_EMPTY"] = "排除列表为空。",
    ["BLACKLIST_ITEM_BUTTON"] = "排除",
    ["BLACKLIST_SUBTITLE"] = "在此将排除的物品恢复到列表",
    ["BLACKLIST_TITLE"] = "排除列表",
    -- BUY
    ["BUY_BOUGHT"] = "购买成功。",
    ["BUY_BUY"] = "购买",
    ["BUY_CANCEL"] = "取消",
    ["BUY_CHECKING"] = "检查中…",
    ["BUY_CHECKINGNOTE"] = "正在检查所选拍卖…",
    ["BUY_FAILED"] = "购买失败，请查看游戏提示。",
    ["BUY_MONEY"] = "资金不足。",
    ["BUY_READY"] = "购买",
    ["BUY_READYNOTE"] = "价格已核实。再次点击即可购买该笔拍卖。",
    ["BUY_RELEASE"] = "结束等待",
    ["BUY_SENT"] = "购买中…",
    ["BUY_SENTNOTE"] = "正在等待购买确认…",
    ["BUY_STALE"] = "拍卖已变更或过期，请刷新搜索。",
    ["BUY_UNAVAILABLE"] = "该笔拍卖已失效，请检查邮箱。",
    ["BUY_UNKNOWN"] = "购买未确认，请检查邮箱并刷新列表。",
    -- CHECK
    ["CHECK_ALL_OK"] = "检查全部通过。输入/ed copy打开可复制的报告。",
    ["CHECK_COPY_HINT"] = "Ctrl+A全选，Ctrl+C复制，然后粘贴到错误报告中。",
    ["CHECK_TITLE"] = "诊断",
    -- CLEAR
    ["CLEAR_ALL"] = "全部清除",
    ["CLEAR_SELECTION"] = "取消选择",
    -- COMPACT
    ["COMPACT_BLACKLIST_HINT"] = "右键：排除此物品",
    ["COMPACT_BLACKLIST_HINT_MILLING"] = "右键：排除此草药",
    ["COMPACT_BLACKLIST_HINT_PROSPECTING"] = "右键：排除此矿石",
    ["COMPACT_BUTTON"] = "紧凑",
    ["COMPACT_EMPTY"] = "没有可分解的物品",
    ["COMPACT_EMPTY_MILLING"] = "没有可研磨的草药",
    ["COMPACT_EMPTY_PROSPECTING"] = "没有可选矿的矿石",
    ["COMPACT_QUEUE"] = "队列：%d",
    ["COMPACT_QUEUE_MILLING"] = "待研磨：%d",
    ["COMPACT_QUEUE_PROSPECTING"] = "待选矿：%d",
    ["COMPACT_SKIPPED_MANY"] = "已跳过%d件高价值物品",
    ["COMPACT_SKIPPED_ONE"] = "已跳过1件高价值物品",
    -- DELETE
    ["DELETE"] = "移除",
    -- DE
    ["DE_ALWAYS"] = "始终",
    ["DE_AUTO_LOOT"] = "自动拾取分解材料",
    ["DE_BASELINE_VALUE"] = "大致分解价值",
    ["DE_EXPECTED_VALUE"] = "预计分解价值",
    ["DE_MATERIALS"] = "可能获得的材料",
    ["DE_RESULTS"] = "可能获得的材料（估计几率）",
    ["DE_RETAIL_ESTIMATE"] = "基础估值，不含技能和专精影响。R＝材料品质等级。",
    ["DE_SALVAGER_VALUE"] = "使用 Arcane Salvager（估值）",
    ["DE_TOOLTIP_ENCHANTING_ONLY"] = "仅为学会附魔的角色显示提示信息",
    ["DE_TOOLTIP_MODE"] = "显示分解提示信息",
    ["DE_UNKNOWN"] = "无数据",
    -- DIAG
    ["DIAG_BAGS"] = "背包API",
    ["DIAG_BAG_DETAIL"] = "容器：%d；材料包：%s",
    ["DIAG_BROKER"] = "启动按钮代理",
    ["DIAG_CANDIDATES"] = "候选：%d；已入队：%d",
    ["DIAG_CLICKS"] = "点击注册",
    ["DIAG_CLIENT"] = "客户端",
    ["DIAG_COVERAGE"] = "背包扫描范围",
    ["DIAG_DEFERRED"] = "延后至战斗结束",
    ["DIAG_DISABLED"] = "已禁用",
    ["DIAG_ENABLED"] = "已启用",
    ["DIAG_EQUIPMENT"] = "装备API",
    ["DIAG_FAIL"] = "失败",
    ["DIAG_HEADER"] = "Disenchantry诊断",
    ["DIAG_IDENTITY"] = "物品识别",
    ["DIAG_LEARNED"] = "已学专业",
    ["DIAG_LIBRARIES"] = "库注册表",
    ["DIAG_LOCALE"] = "语言",
    ["DIAG_MARKET"] = "市场数据",
    ["DIAG_MINIMAP"] = "小地图库",
    ["DIAG_NO_SOURCE"] = "无来源",
    ["DIAG_OK"] = "正常",
    ["DIAG_PROFESSIONS"] = "专业支持",
    ["DIAG_PROTECTION"] = "保护设置",
    ["DIAG_PROTECTION_DETAIL"] = "等级：%s/%s；排除数：%d；紧凑：%s",
    ["DIAG_REFRESH"] = "背包刷新",
    ["DIAG_SLOT_FALLBACK"] = "备用：背包/格位",
    ["DIAG_SPELL"] = "法术：%s",
    ["DIAG_TARGET"] = "操作目标",
    ["DIAG_THRESHOLD"] = "阈值：%s",
    -- DISENCHANT
    ["DISENCHANT"] = "分解",
    ["DISENCHANT_COUNT"] = "分解（%d）",
    -- FOUND
    ["FOUND_COUNT"] = "找到：%d",
    -- FULL
    ["FULL_BUTTON"] = "完整",
    -- HELP
    ["HELP_CHECK"] = "运行诊断",
    ["HELP_CLEARBLACKLIST"] = "清空当前模式的排除列表",
    ["HELP_COMPACT"] = "显示/隐藏紧凑栏",
    ["HELP_COPY"] = "打开可复制的诊断报告",
    ["HELP_HEADER"] = "Disenchantry — 命令：",
    ["HELP_MINIMAP"] = "显示/隐藏/重置小地图按钮",
    ["HELP_OPTIONS"] = "打开设置",
    ["HELP_REFRESH"] = "重新扫描背包",
    ["HELP_TOGGLE"] = "打开/关闭窗口",
    -- HIDE
    ["HIDE_MATERIALS"] = "隐藏",
    -- HOTKEY
    ["HOTKEY_CLEAR"] = "清除",
    ["HOTKEY_HINT"] = "分解模式窗口打开时，处理队列中的一件物品，并暂时覆盖按键原有功能。支持Ctrl/Alt/Shift。自动保存。",
    ["HOTKEY_PRESS"] = "请按键（Esc取消）",
    ["HOTKEY_SET"] = "点击绑定",
    ["HOTKEY_TITLE"] = "分解快捷键",
    -- ILVL
    ["ILVL_BELOW"] = "仅自动加入低于此等级的物品：",
    ["ILVL_CAP_EMPTY"] = "已启用物品等级保护，但未设置等级！请输入等级或关闭保护。",
    ["ILVL_HINT"] = "建议值为已装备物品中的最低等级，仅供参考。受保护物品仍可手动选择。",
    ["ILVL_PROTECT"] = "自动队列物品等级保护",
    ["ILVL_SUGGEST"] = "建议",
    -- ITEM
    ["ITEM_LEVEL_SHORT"] = "装等%d",
    -- LANGUAGE
    ["LANGUAGE"] = "插件语言",
    ["LANGUAGE_APPLY"] = "应用并重载",
    ["LANGUAGE_AUTO"] = "自动",
    ["LANGUAGE_HINT"] = "插件自动使用当前游戏客户端的语言。",
    -- LIST
    ["LIST_REFRESHED"] = "列表已刷新。",
    -- MILL
    ["MILL"] = "研磨",
    ["MILL_COUNT"] = "研磨（%d）",
    -- MINIMAP
    ["MINIMAP_SHOW_OPTION"] = "显示小地图按钮",
    -- MM
    ["MM_ALT_HIDE"] = "Alt+点击：隐藏按钮",
    ["MM_COMPACT_HINT"] = "/ed compact切换紧凑栏",
    ["MM_DRAG"] = "拖动：移动按钮",
    ["MM_HIDDEN"] = "按钮已隐藏。输入/ed show恢复。",
    ["MM_LEFT"] = "左键：打开/关闭窗口",
    ["MM_RESET"] = "按钮位置已重置。",
    ["MM_RIGHT"] = "右键：设置",
    ["MM_SHOWN"] = "已显示小地图按钮。",
    -- MODE
    ["MODE_CHANGE_IN_COMBAT"] = "战斗中无法切换模式。",
    ["MODE_DISENCHANT"] = "分解",
    ["MODE_MILLING"] = "研磨",
    ["MODE_NOT_LEARNED_HINT"] = "尚未学习专业技能",
    ["MODE_NO_PROTECTION_SETTINGS"] = "此模式无保护设置。",
    ["MODE_PROSPECTING"] = "选矿",
    ["MODE_SWITCH_HINT"] = "选择处理模式",
    -- NEXT
    ["NEXT_ITEM"] = "下一个物品",
    -- NOT
    ["NOT_IN_COMBAT"] = "战斗中不可用。",
    -- NO
    ["NO_QUEUE_ITEM"] = "队列中未选择物品。",
    -- OPEN
    ["OPEN_BLACKLIST"] = "打开排除列表",
    -- PREVIOUS
    ["PREVIOUS_ITEM"] = "上一个物品",
    -- PRICE
    ["PRICE_AT_LEAST"] = "保护价值不低于此金额的物品：",
    ["PRICE_GOLD"] = "金币",
    ["PRICE_HINT"] = "自动队列跳过达到此价值及以上的物品，以及价格未知的物品。仍可手动选择。需要TSM或Auctionator。",
    ["PRICE_PROTECT"] = "自动队列高价值物品保护",
    ["PRICE_THRESHOLD_EMPTY"] = "已启用价值保护，但未设置金额！请输入金额或关闭保护。",
    -- PROSPECT
    ["PROSPECT"] = "选矿",
    ["PROSPECT_COUNT"] = "选矿（%d）",
    -- QUALITY
    ["QUALITY_2"] = "优秀",
    ["QUALITY_3"] = "精良",
    ["QUALITY_4"] = "史诗",
    ["QUALITY_HEADER"] = "显示以下品质的物品：",
    -- QUEUE
    ["QUEUE_EMPTY"] = "未选择物品",
    ["QUEUE_IN_COMBAT"] = "战斗中锁定",
    ["QUEUE_NEXT"] = "下一个：%s",
    ["QUEUE_NOT_LEARNED"] = "尚未学习分解",
    ["QUEUE_TITLE"] = "队列",
    -- REFRESH
    ["REFRESH"] = "刷新",
    -- REMOVED
    ["REMOVED_FROM_BLACKLIST"] = "已从排除列表移除：%s",
    -- SELECT
    ["SELECT_ALL"] = "全选",
    -- SETTINGS
    ["SETTINGS_BUTTON"] = "设置",
    ["SETTINGS_TITLE"] = "设置",
    -- SHOW
    ["SHOW_DE_CHANCES"] = "显示获得几率（%）",
    ["SHOW_DE_MATERIALS"] = "显示可能获得的材料",
    ["SHOW_DE_VALUE"] = "显示预计分解价值",
    ["SHOW_MATERIALS"] = "显示",
    ["SHOW_SALVAGER_VALUE"] = "在提示中显示使用 Arcane Salvager 的估值",
    -- SKIP
    ["SKIP_BUTTON"] = "跳过",
    ["SKIP_HINT"] = "在关闭插件窗口前跳过此物品。",
    -- STATS
    ["STATS_AH_ITEMS"] = "物品拍卖价值：",
    ["STATS_AH_MATERIALS"] = "材料拍卖价值：",
    ["STATS_BASIS_AH"] = "比较基准：拍卖行",
    ["STATS_BASIS_VENDOR"] = "比较基准：商人",
    ["STATS_BUTTON"] = "统计",
    ["STATS_COUNT"] = "数量",
    ["STATS_EMPTY"] = "尚未获得材料。",
    ["STATS_ESTIMATE"] = "拍卖价格为估值。统计按角色分别记录。",
    ["STATS_INCOMPLETE"] = "估值不完整：部分价格未知。",
    ["STATS_LOSS"] = "亏损：",
    ["STATS_MATERIALS"] = "获得的材料",
    ["STATS_OVERVIEW"] = "已分解：%d\n商人售价总计：%s\n最贵物品：%s",
    ["STATS_PROFIT"] = "利润：",
    ["STATS_QUALITY"] = "物品品质：",
    ["STATS_RESET"] = "重置本次统计",
    ["STATS_SESSION"] = "本次",
    ["STATS_TOTAL"] = "累计",
    ["STATS_UNIT"] = "单价",
    ["STATS_VALUE"] = "总计",
    -- STATUS
    ["STATUS_IN_COMBAT"] = "战斗中锁定。",
    ["STATUS_NOT_LEARNED"] = "此角色尚未学习分解。",
    -- SUBTITLE
    ["SUBTITLE"] = "选择物品，每次点击“分解”处理一件物品",
    ["SUBTITLE_MILLING"] = "选择要研磨的草药",
    ["SUBTITLE_PROSPECTING"] = "选择要选矿的矿石",
    -- TOGGLE
    ["TOGGLE_MATERIALS_HINT"] = "在两种视图和物品提示中显示或隐藏材料及几率",
    -- UNKNOWN
    ["UNKNOWN"] = "未知",
    ["UNKNOWN_ITEM"] = "未知物品",
    -- VALUE
    ["VALUE_TOOLTIP"] = "市场价值：%s（%s）",
}

for key, value in pairs(entries) do target[key] = value end
