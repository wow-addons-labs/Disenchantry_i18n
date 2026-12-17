-- Disenchantry_i18n / Localization.lua
-- 只把“显示文本”映射成中文：插件的存档键、逻辑键、物品链接与媒体名一律不动。
-- 没有命中的英文会记录到 ns.missing，供 /dei18n missing 查看，方便上游更新后补词条。

local addonName, ns = ...

----------------------------------------------------------------------
-- 硬编码英文（上游未走 App.L 的界面/提示文本）
----------------------------------------------------------------------
local HARD = {
    -- UI/ForecastPreferences.lua
    ["Forecast and display"] = "预测与显示",
    ["Minimap button opens:"] = "小地图按钮打开：",
    ["Last used"] = "上次使用的视图",
    ["Full list price (per item):"] = "完整列表价格（按单件）：",
    ["Auction house"] = "拍卖行",
    ["Vendor"] = "商人",
    ["Arcane Salvager:"] = "Arcane Salvager：",
    ["Detect buff"] = "检测增益",
    ["No bonus"] = "无加成",
    ["Plan with bonus"] = "按加成规划",
    ["Estimated value bonus (%):"] = "估值加成（%）：",
    ["The exact Salvager bonus is unverified. 0% keeps the baseline. Your percentage models expected value, not in-game probabilities; additional materials are not included.\n\nYour yields are saved separately with and without the Salvager buff. After 20 samples per item, forecasts use observed mean yields. Until then, forecasts use item type and level."] =
        "Arcane Salvager 的确切加成尚未验证。0% 保持基础估值。你填写的百分比用于模拟期望价值，并非游戏内实际概率；不包含额外材料。\n\n有和没有 Arcane Salvager 增益时的分解产出会分开保存。每个物品达到 20 个样本后，预测使用观察到的平均产出；在此之前，预测使用物品类型和等级。",
    ["Profit protection"] = "利润保护",
    ["Profit protection: on"] = "利润保护：开启",
    ["Profit protection: off"] = "利润保护：关闭",
    ["Minimum profit (% of selected price):"] = "最低利润（所选价格的 %）：",
    ["Protects the automatic queue; manual selection overrides it.\nMissing prices skip the item. Profit is before AH fees."] =
        "保护自动队列；手动选择不受此限制。\n缺少价格的物品会被跳过。利润为扣除拍卖行手续费前的数值。",

    -- UI/Settings.lua
    ["Forecast and display…"] = "预测与显示…",
    ["Auto"] = "自动",

    -- DisenchantResults.lua
    ["Disenchant: this new Forever rare has no verified yield data."] =
        "分解：这个新的 Forever 精良物品没有经过验证的产出数据。",

    -- UI/Diagnostics.lua
    ["AH scanner"] = "拍卖行扫描器",

    -- 品质名回退（部分客户端会使用 ITEM_QUALITY*_DESC）
    ["Legendary"] = "传说",

    -- 上游存在同名的按钮/标题，统一取标题译法
    ["Blacklist"] = "排除列表",
}

local Dict = ns.EN_ZH
for text, translated in pairs(HARD) do Dict[text] = translated end
ns.Dict = Dict

----------------------------------------------------------------------
-- 未翻译字符串记录
----------------------------------------------------------------------
local missing, missingSeen = {}, {}
ns.missing = missing

local IGNORE = {
    ["Disenchantry"] = true,
    ["Arcane Salvager"] = true,
    ["Arcane Salvager:"] = true,
    ["TSM"] = true,
    ["Auctionator"] = true,
    ["TSM DBMarket"] = true,
    ["Shift"] = true,
    ["Ctrl"] = true,
    ["Alt"] = true,
    ["Esc"] = true,
    ["enUS"] = true,
    ["zhCN"] = true,
    ["AnyDown"] = true,
    ["AnyUp"] = true,
    ["GUID"] = true,
    ["OK"] = true,
    ["AH"] = true,
    ["DE"] = true,
    ["R"] = true,
}

local function StripColors(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
    text = text:gsub("|T.-|t", "")
    text = text:gsub("|r", "")
    return text
end

local function RememberMissing(text)
    if type(text) ~= "string" or text == "" then return end
    if missingSeen[text] then return end
    local plain = StripColors(text):gsub("^%s+", ""):gsub("%s+$", "")
    if #plain <= 1 then return end
    if not plain:find("%a") then return end
    if plain:find("[\228-\233]") then return end
    if IGNORE[plain] then return end
    if plain:match("^[A-Z0-9%-%+]+$") then return end
    if text:find("=", 1, true) then return end
    if text:find("|H", 1, true) then return end
    missingSeen[text] = true
    missing[#missing + 1] = text
end
ns.RememberMissing = RememberMissing

function ns.ClearMissing()
    for i = #missing, 1, -1 do missing[i] = nil end
    for key in pairs(missingSeen) do missingSeen[key] = nil end
end

----------------------------------------------------------------------
-- 动态文本规则
----------------------------------------------------------------------
local RULES, FULL_RULES = {}, {}
local function AddRule(fn)
    RULES[#RULES + 1] = fn
end
local function AddFullRule(fn)
    FULL_RULES[#FULL_RULES + 1] = fn
end

local function EscapePattern(text)
    return (text:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"))
end

-- 把上游英文格式模板生成匹配规则，例如 "Found: %d" -> "找到：%d"。
local function AddFormatRule(english, chinese)
    local parts, count = {}, 0
    local index = 1
    while true do
        local startAt, endAt = english:find("%%[%-%+ #0]*%d*%.?%d*[ds]", index)
        if not startAt then break end
        parts[#parts + 1] = EscapePattern(english:sub(index, startAt - 1))
        local spec = english:sub(startAt, endAt)
        if spec:sub(-1) == "d" then
            parts[#parts + 1] = "(%-?%d+)"
        else
            parts[#parts + 1] = "(.-)"
        end
        count = count + 1
        index = endAt + 1
    end
    if count == 0 then return end
    parts[#parts + 1] = EscapePattern(english:sub(index))
    local pattern = "^" .. table.concat(parts) .. "$"

    local replacement, captureIndex = {}, 0
    local zhIndex = 1
    while true do
        local startAt, endAt = chinese:find("%%[%-%+ #0]*%d*%.?%d*[ds]", zhIndex)
        if not startAt then break end
        replacement[#replacement + 1] = (chinese:sub(zhIndex, startAt - 1):gsub("%%", "%%%%"))
        captureIndex = captureIndex + 1
        replacement[#replacement + 1] = captureIndex <= count and ("%" .. captureIndex) or "%%"
        zhIndex = endAt + 1
    end
    if captureIndex ~= count then return end
    replacement[#replacement + 1] = (chinese:sub(zhIndex):gsub("%%", "%%%%"))
    local replace = table.concat(replacement)

    local function apply(line)
        return (line:gsub(pattern, replace))
    end
    if english:find("\n", 1, true) then
        AddFullRule(apply)
    else
        AddRule(apply)
    end
end

for _, entry in ipairs(ns.FORMATS or {}) do
    AddFormatRule(entry[1], entry[2])
end

-- 拍卖/扫描状态行：阶段前缀 + 上游缓存的英文状态
-- 例如 "首次扫描：Scan complete" -> "首次扫描：扫描完成"
-- 兼容英文前缀 "Initial scan: Scan complete" -> "首次扫描：扫描完成"
AddRule(function(line)
    local prefix, rest
    if line:find("：", 1, true) then
        prefix, rest = line:match("^(.-：)(.+)$")
    end
    if not prefix and line:find(": ", 1, true) then
        prefix, rest = line:match("^(.-: )(.+)$")
    end
    if not prefix or not rest then return line end
    local translatedPrefix = Dict[prefix]
    local translatedRest = Dict[rest]
    if not translatedPrefix and not translatedRest then return line end
    return (translatedPrefix or prefix) .. (translatedRest or rest)
end)

-- 价格来源按钮：Prices: Auto  v -> 价格：自动  v
AddRule(function(line)
    if not line:find("^Prices: ") then return line end
    return (line:gsub("^Prices: (.-)  v$", function(source)
        return "价格：" .. (Dict[source] or source) .. "  v"
    end))
end)

-- 拍卖表头排序："Lot buyout v" -> "一口价 v"
AddRule(function(line)
    if not line:find("[v^]$") then return line end
    return (line:gsub("^(.-) ([v^])$", function(base, arrow)
        local translated = Dict[base]
        if translated then return translated .. " " .. arrow end
    end))
end)

-- 物品列表预测行（UI/ItemList.lua 硬编码）
AddRule(function(line)
    if line:find("^DE value: ", 1) or line:find("Profit: ", 1, true) then
        line = line:gsub("^DE value: ", "分解价值：")
        line = line:gsub("(|cff%x%x%x%x%x%x)Profit: ", "%1利润：")
        line = line:gsub("%(vendor%)|r$", "（商人）|r")
        line = line:gsub("%(AH%)|r$", "（拍卖行）|r")
    end
    return line
end)

-- 套装标记（Core/Inventory.lua 硬编码）
AddRule(function(line)
    if line:find("|cffff7f00SET|r", 1, true) then
        line = line:gsub("(|cffff7f00)SET(|r)", "%1套装%2")
    end
    return line
end)

-- 统计窗口的品质汇总：|cff1eff00Uncommon: 2|r
AddRule(function(line)
    for _, quality in ipairs({ "Uncommon", "Rare", "Epic", "Legendary" }) do
        if line:find(quality .. ": ", 1, true) then
            line = line:gsub(quality .. ": (%d+)", function(count)
                return (Dict[quality] or quality) .. "：" .. count
            end)
        end
    end
    return line
end)

-- 分解提示框里的硬编码英文行
AddRule(function(line)
    line = line:gsub("^Based on your disenchants: (%d+)%. Observed frequencies, not guarantees%.$",
        "基于你的分解记录：%1 次。这是观察到的频率，并非保证。")
    line = line:gsub("^Arcane Salvager: user%-estimated bonus %+(.+)%%$",
        "Arcane Salvager：用户估算加成 +%1%%")
    return line
end)

-- 诊断报告/聊天中的扫描器名称
AddRule(function(line)
    if line:find("AH scanner", 1, true) then
        return (line:gsub("AH scanner", "拍卖行扫描器"))
    end
    return line
end)

----------------------------------------------------------------------
-- 翻译入口
----------------------------------------------------------------------
local function TranslateLine(line, track)
    local exact = Dict[line]
    if exact then return exact end
    local out = line
    for i = 1, #RULES do
        out = RULES[i](out)
    end
    if track and out == line then RememberMissing(line) end
    return out
end

local function Translate(text, track)
    if type(text) ~= "string" or text == "" then return text end

    local exact = Dict[text]
    if exact then return exact end

    if text:find("\n", 1, true) then
        for i = 1, #FULL_RULES do
            local out = FULL_RULES[i](text)
            if out ~= text then return out end
        end
        local lines = {}
        for line in (text .. "\n"):gmatch("(.-)\n") do
            lines[#lines + 1] = TranslateLine(line, track)
        end
        return table.concat(lines, "\n")
    end

    return TranslateLine(text, track)
end

ns.Translate = Translate
