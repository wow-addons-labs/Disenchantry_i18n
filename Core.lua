-- Disenchantry_i18n / Core.lua
-- 运行时汉化层：不修改上游文件，通过共享词条表、界面控件 SetText 与提示框/聊天钩子完成显示文本替换。

local addonName, ns = ...
local T = ns.Translate
local unpack = unpack or table.unpack
local PREFIX = "|cff33ff99" .. (ns.TITLE_ZH or "Disenchantry 简体中文") .. "|r："

local function Say(message)
    local chat = _G.DEFAULT_CHAT_FRAME
    if chat and chat.AddMessage then
        chat:AddMessage(PREFIX .. message)
    end
end

local function Trim(text)
    return (tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

----------------------------------------------------------------------
-- 读取上游私有运行时
----------------------------------------------------------------------
local function ScanUpvalues(fn, matcher, maxIndex)
    if type(fn) ~= "function" then return nil end
    for index = 1, maxIndex or 60 do
        local ok, name, value = pcall(debug.getupvalue, fn, index)
        if not ok or name == nil then return nil end
        if matcher(name, value) then return value end
    end
    return nil
end

local function FindApp()
    local slash = _G.SlashCmdList and _G.SlashCmdList["DISENCHANTRY"]
    if type(slash) ~= "function" then return nil end
    return ScanUpvalues(slash, function(_, value)
        return type(value) == "table"
            and type(value.L) == "table"
            and type(value.Print) == "function"
            and type(value.OpenPreferences) == "function"
    end, 60)
end

local function FindUpstreamNs(app)
    local function matches(value)
        return type(value) == "table" and value.App == app and type(value.DisenchantResults) == "table"
    end
    local slash = _G.SlashCmdList and _G.SlashCmdList["DISENCHANTRY"]
    if type(slash) == "function" then
        local found = ScanUpvalues(slash, function(_, value) return matches(value) end, 40)
        if found then return found end
    end
    for _, fn in pairs(app) do
        if type(fn) == "function" then
            local found = ScanUpvalues(fn, function(_, value) return matches(value) end, 40)
            if found then return found end
        end
    end
    return nil
end

----------------------------------------------------------------------
-- 写入中文词条
----------------------------------------------------------------------
function ns.ApplyChinese()
    local app = ns.app
    local upns = ns.upns
    local tables, seen = {}, {}
    local function addTable(tbl)
        if type(tbl) == "table" and not seen[tbl] then
            seen[tbl] = true
            tables[#tables + 1] = tbl
        end
    end
    if app then addTable(app.L) end
    if upns then addTable(upns.L) end
    if #tables == 0 then return false end

    for _, L in ipairs(tables) do
        for key, value in pairs(ns.KEY_ZH) do
            L[key] = value
        end
        for key, value in pairs(L) do
            if ns.KEY_ZH[key] == nil and type(value) == "string" then
                ns.RememberMissing(value)
            end
        end
    end
    return true
end

----------------------------------------------------------------------
-- 界面控件 Patch
----------------------------------------------------------------------
local patched = setmetatable({}, { __mode = "k" })

local function IsWidget(value)
    if value == nil then return false end
    local valueType = type(value)
    if valueType ~= "table" and valueType ~= "userdata" then return false end
    local ok, objType = pcall(function() return value:GetObjectType() end)
    return ok and type(objType) == "string"
end

local function PatchWidget(obj)
    if obj == nil or patched[obj] then return end
    local valueType = type(obj)
    if valueType ~= "table" and valueType ~= "userdata" then return end

    local okType, objType = pcall(function() return obj:GetObjectType() end)
    if not okType then return end

    -- 输入框里的文本是用户输入，不做替换；也不包装它的 SetText。
    if objType == "EditBox" then
        patched[obj] = true
        return
    end
    patched[obj] = true

    local okGetSet, rawSetText = pcall(function() return obj.SetText end)
    local hasSetText = okGetSet and type(rawSetText) == "function"
    if hasSetText then
        pcall(function()
            obj.SetText = function(self, text, ...)
                if type(text) == "string" then
                    text = T(text, true)
                end
                return rawSetText(self, text, ...)
            end
        end)
    end

    -- 翻译已存在的文本（适用于补丁生效前已创建的控件）
    if hasSetText then
        local okGet, current = pcall(function() return obj:GetText() end)
        if okGet and type(current) == "string" then
            local translated = T(current, true)
            if translated ~= current then
                pcall(rawSetText, obj, translated)
            end
        end
    end

    -- 让之后通过 parent:CreateFontString 创建的文字也自动接入
    local okCfs, rawCreateFontString = pcall(function() return obj.CreateFontString end)
    if okCfs and type(rawCreateFontString) == "function" then
        pcall(function()
            obj.CreateFontString = function(self, ...)
                local fontString = rawCreateFontString(self, ...)
                PatchWidget(fontString)
                return fontString
            end
        end)
    end

    local okRegions, regions = pcall(function() return obj:GetRegions() end)
    if okRegions and type(regions) == "table" then
        for _, region in pairs(regions) do PatchWidget(region) end
    end
    local okChildren, children = pcall(function() return obj:GetChildren() end)
    if okChildren and type(children) == "table" then
        for _, child in pairs(children) do PatchWidget(child) end
    end
end

-- 尽早接管全局 CreateFrame：之后命名的 Disenchantry 窗口及其子控件自动 Patch
if not _G.__disenchantryI18nCreateFrame and type(_G.CreateFrame) == "function" then
    local rawCreateFrame = _G.CreateFrame
    _G.CreateFrame = function(frameType, name, parent, template, ...)
        local frame = rawCreateFrame(frameType, name, parent, template, ...)
        if frame then
            local named = type(name) == "string" and name:find("^Disenchantry") ~= nil
            if named or (parent ~= nil and patched[parent]) then
                PatchWidget(frame)
            end
        end
        return frame
    end
    _G.__disenchantryI18nCreateFrame = true
end

----------------------------------------------------------------------
-- 拍卖行面板（匿名窗口，需要按字段特征识别）
----------------------------------------------------------------------
local function IsAuctionPanel(value)
    if type(value) ~= "table" and type(value) ~= "userdata" then return false end
    return value.headers ~= nil
        and value.moneyFields ~= nil
        and value.scan ~= nil
        and value.status ~= nil
        and value.hint ~= nil
        and value.rows ~= nil
        and value.materialMenu ~= nil
end

local function SearchAuctionPanel(root, depth)
    if root == nil or depth > 6 then return nil end
    if IsAuctionPanel(root) then return root end
    local ok, children = pcall(function() return root:GetChildren() end)
    if ok and type(children) == "table" then
        for _, child in pairs(children) do
            local found = SearchAuctionPanel(child, depth + 1)
            if found then return found end
        end
    end
    return nil
end

local function PatchAuctionPanel()
    local panel = ns.auctionPanel
    if panel and not IsAuctionPanel(panel) then panel = nil end
    if not panel then
        local ah = _G.AuctionHouseFrame
        if ah then panel = SearchAuctionPanel(ah, 0) end
        ns.auctionPanel = panel
    end
    if not panel then return false end

    PatchWidget(panel)
    if type(panel) == "table" then
        for _, value in pairs(panel) do
            if IsWidget(value) then PatchWidget(value) end
        end
    end
    return true
end

local function ScheduleAuctionPatch(delay, tries)
    if type(_G.C_Timer) ~= "table" or type(_G.C_Timer.After) ~= "function" then
        PatchAuctionPanel()
        return
    end
    _G.C_Timer.After(delay, function()
        if PatchAuctionPanel() then return end
        if tries > 1 then
            ScheduleAuctionPatch(delay, tries - 1)
        end
    end)
end

----------------------------------------------------------------------
-- 汇总补丁：App 内的窗口 + 已知命名全局框体
----------------------------------------------------------------------
local function PatchAll()
    local app = ns.app
    if app then
        for _, value in pairs(app) do
            if IsWidget(value) then PatchWidget(value) end
        end
    end
    for key, value in pairs(_G) do
        if type(key) == "string" and key:sub(1, 12) == "Disenchantry" and IsWidget(value) then
            PatchWidget(value)
        end
    end
    PatchAuctionPanel()
end

----------------------------------------------------------------------
-- 提示框钩子
----------------------------------------------------------------------
local function IsOurTooltip(tooltip)
    if (ns.tooltipDepth or 0) > 0 then return true end
    if tooltip == nil then return false end
    if not ns.tooltipWrapped and tooltip.disenchantryResults then return true end
    local okOwner, owner = pcall(function() return tooltip:GetOwner() end)
    if okOwner and owner then
        if patched[owner] then return true end
        local okName, name = pcall(function() return owner:GetName() end)
        if okName and type(name) == "string" then
            if name == "LibDBIcon10_Disenchantry" or name:find("^Disenchantry") then
                return true
            end
        end
    end
    return false
end

local tooltipsPatched = setmetatable({}, { __mode = "k" })

local function PatchTooltip(tooltip)
    if tooltip == nil or tooltipsPatched[tooltip] then return end
    if not IsWidget(tooltip) then return end
    tooltipsPatched[tooltip] = true

    local rawAddLine = tooltip.AddLine
    if type(rawAddLine) == "function" then
        tooltip.AddLine = function(self, text, ...)
            if type(text) == "string" and IsOurTooltip(self) then
                text = T(text, true)
            end
            return rawAddLine(self, text, ...)
        end
    end

    local rawAddDoubleLine = tooltip.AddDoubleLine
    if type(rawAddDoubleLine) == "function" then
        tooltip.AddDoubleLine = function(self, left, right, ...)
            if IsOurTooltip(self) then
                if type(left) == "string" then left = T(left, true) end
                if type(right) == "string" then right = T(right, true) end
            end
            return rawAddDoubleLine(self, left, right, ...)
        end
    end
end

local function HookTooltips()
    PatchTooltip(_G.GameTooltip)
    PatchTooltip(_G.ItemRefTooltip)
    PatchTooltip(_G.ShoppingTooltip1)
    PatchTooltip(_G.ShoppingTooltip2)
end

----------------------------------------------------------------------
-- 聊天消息钩子（只处理上游 Disenchantry 前缀的打印）
----------------------------------------------------------------------
local CHAT_PREFIX = "|cff7dd3fcDisenchantry:|r"

local function InstallChatHook()
    if ns.chatHooked then return end
    local chat = _G.DEFAULT_CHAT_FRAME
    if not chat or type(chat.AddMessage) ~= "function" then return end
    local rawAddMessage = chat.AddMessage
    chat.AddMessage = function(self, message, ...)
        if type(message) == "string" and message:sub(1, #CHAT_PREFIX) == CHAT_PREFIX then
            local rest = message:sub(#CHAT_PREFIX + 1)
            local lead, body = rest:match("^(%s*)(.-)$")
            if body and body ~= "" then
                message = CHAT_PREFIX .. lead .. T(body, true)
            end
        end
        return rawAddMessage(self, message, ...)
    end
    ns.chatHooked = true
end

----------------------------------------------------------------------
-- 上游函数包装
----------------------------------------------------------------------
local function WrapAfterCall(raw, after)
    return function(...)
        local results = { raw(...) }
        after()
        return unpack(results)
    end
end

local function TryHookUpstream()
    if not ns.app then
        ns.app = FindApp()
    end
    local app = ns.app
    if not app then return false end

    if not ns.upns then
        ns.upns = FindUpstreamNs(app)
    end
    local upns = ns.upns

    ns.ApplyChinese()

    -- OpenPreferences 内会调用 ns.ApplyLocale()，之后补回中文
    if type(app.OpenPreferences) == "function" and not ns.openPrefsWrapped then
        local rawOpenPreferences = app.OpenPreferences
        app.OpenPreferences = WrapAfterCall(rawOpenPreferences, ns.ApplyChinese)
        ns.openPrefsWrapped = true
    end

    if type(app.ShowInspection) == "function" and not ns.showInspectionWrapped then
        local rawShowInspection = app.ShowInspection
        app.ShowInspection = function(report, ...)
            if type(report) == "string" then
                report = T(report, true)
            end
            return rawShowInspection(report, ...)
        end
        ns.showInspectionWrapped = true
    end

    if upns then
        if type(upns.ApplyLocale) == "function" and not ns.applyLocaleWrapped then
            local rawApplyLocale = upns.ApplyLocale
            upns.ApplyLocale = WrapAfterCall(rawApplyLocale, ns.ApplyChinese)
            ns.applyLocaleWrapped = true
        end

        local dr = upns.DisenchantResults
        if type(dr) ~= "table" and type(app.DisenchantResults) == "table" then
            dr = app.DisenchantResults
        end
        if type(dr) == "table" and type(dr.AddTooltip) == "function" and not ns.tooltipWrapped then
            local rawAddTooltip = dr.AddTooltip
            dr.AddTooltip = function(...)
                ns.tooltipDepth = (ns.tooltipDepth or 0) + 1
                local results = { pcall(rawAddTooltip, ...) }
                ns.tooltipDepth = ns.tooltipDepth - 1
                if ns.tooltipDepth < 0 then ns.tooltipDepth = 0 end
                if not results[1] then
                    error(results[2], 0)
                end
                return unpack(results, 2)
            end
            ns.tooltipWrapped = true
        end
    end

    return true
end

function ns.TryHookUpstream()
    return TryHookUpstream()
end

----------------------------------------------------------------------
-- 事件与初始化
----------------------------------------------------------------------
local function ApplyAll()
    TryHookUpstream()
    InstallChatHook()
    HookTooltips()
    PatchAll()
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("AUCTION_HOUSE_SHOW")
eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == "Disenchantry" or arg1 == addonName then
            ApplyAll()
        end
        if arg1 == "Disenchantry" then
            -- 上游的 ADDON_LOADED 处理会创建主界面，下一帧再补一次
            if type(_G.C_Timer) == "table" and type(_G.C_Timer.After) == "function" then
                _G.C_Timer.After(0, ApplyAll)
            else
                ApplyAll()
            end
        end
    elseif event == "PLAYER_LOGIN" then
        ApplyAll()
    elseif event == "AUCTION_HOUSE_SHOW" then
        -- 上游在 C_Timer.After(0) 中创建匿名拍卖面板，稍后重试识别
        ScheduleAuctionPatch(0.1, 20)
    end
end)

ApplyAll()

----------------------------------------------------------------------
-- 斜杠命令
----------------------------------------------------------------------
local function GetUpstreamVersion()
    local getMeta = (_G.C_AddOns and _G.C_AddOns.GetAddOnMetadata) or _G.GetAddOnMetadata
    if type(getMeta) == "function" then
        local ok, version = pcall(getMeta, "Disenchantry", "Version")
        if ok and version then return tostring(version) end
    end
    return nil
end

local function PrintStatus()
    Say(ns.TITLE_ZH .. " 版本 " .. tostring(ns.VERSION))
    local upstream = GetUpstreamVersion() or "未知"
    local line = "上游 Disenchantry 版本：" .. upstream .. "（适配基线 " .. tostring(ns.UPSTREAM_VERSION) .. "）"
    if upstream ~= "未知" and upstream ~= ns.UPSTREAM_VERSION then
        line = line .. "，版本不同，部分文本可能尚未翻译"
    end
    Say(line)
    if ns.app then
        Say("词条注入：" .. (ns.upns and "正常" or "正常（未取得上游私有表，工具提示按标记翻译）"))
        Say("界面控件与提示框钩子：已启用")
    else
        Say("尚未找到上游 Disenchantry 运行时，请确认已启用 Disenchantry")
    end
    Say("未翻译英文记录：" .. tostring(#ns.missing or 0) .. " 条")
    Say("命令：/dei18n missing 查看未翻译文本；/dei18n clear 清空记录；/dei18n reload 重新应用")
end

local function PrintMissing()
    local missing = ns.missing or {}
    if #missing == 0 then
        Say("没有记录到未翻译文本。")
        return
    end
    local list = {}
    for i = 1, #missing do list[i] = missing[i] end
    table.sort(list)
    Say("未翻译文本共 " .. #list .. " 条：")
    for i = 1, #list do
        Say("  " .. list[i])
    end
end

SLASH_DISENCHANTRYI18N1 = "/dei18n"
SLASH_DISENCHANTRYI18N2 = "/dezh"
SlashCmdList["DISENCHANTRYI18N"] = function(message)
    local command = Trim(message):lower()
    local first = command:match("^(%S+)") or ""
    if first == "missing" or first == "m" then
        PrintMissing()
    elseif first == "clear" or first == "reset" then
        ns.ClearMissing()
        Say("已清空未翻译文本记录。")
    elseif first == "reload" or first == "r" then
        ApplyAll()
        Say("已重新应用汉化钩子。")
    else
        PrintStatus()
    end
end
