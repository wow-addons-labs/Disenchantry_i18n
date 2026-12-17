'use strict';

// 上游源码里硬编码英文的构建期补丁清单。
// 每条规则把上游原文替换为 ns.Localize("English", "中文")：
// 简体中文客户端显示中文，其他客户端保持上游原文（ruRU 分支原样保留）。
// find 必须在上游文件中恰好出现一次，找不到或数量变化都会让构建失败。

// 生成 Lua 字符串字面量。参数里的 \n 等转义按 Lua 源码原样写入，
// 因此只需转义双引号，不能再把反斜杠加倍。
const luaString = (value) => `"${value.replace(/"/g, '\\"')}"`;
const L = (english, chinese) => `ns.Localize(${luaString(english)}, ${luaString(chinese)})`;

const rules = [
    {
        file: 'UI/ForecastPreferences.lua',
        replacements: [
            [
                'window.title:SetText(ru and "Оценка и отображение" or "Forecast and display")',
                `window.title:SetText(ru and "Оценка и отображение" or ${L('Forecast and display', '预测与显示')})`,
            ],
            [
                'UI.Text(window,ru and "Кнопка миникарты открывает:" or "Minimap button opens:",nil,{{"TOPLEFT",18,-45}})',
                `UI.Text(window,ru and "Кнопка миникарты открывает:" or ${L('Minimap button opens:', '小地图按钮打开：')},nil,{{"TOPLEFT",18,-45}})`,
            ],
            [
                'choice({{"compact",ru and "Компактный" or "Compact"},{"full",ru and "Полный" or "Full"},{"last",ru and "Последний" or "Last used"}},66,"minimapOpenMode")',
                `choice({{"compact",ru and "Компактный" or ${L('Compact', '紧凑')}},{"full",ru and "Полный" or ${L('Full', '完整')}},{"last",ru and "Последний" or ${L('Last used', '上次使用的视图')}}},66,"minimapOpenMode")`,
            ],
            [
                'UI.Text(window,ru and "Цена в полном списке (за единицу):" or "Full list price (per item):",nil,{{"TOPLEFT",18,-108}})',
                `UI.Text(window,ru and "Цена в полном списке (за единицу):" or ${L('Full list price (per item):', '完整列表价格（按单件）：')},nil,{{"TOPLEFT",18,-108}})`,
            ],
            [
                'choice({{"auction",ru and "Аукцион" or "Auction house"},{"vendor",ru and "Торговец" or "Vendor"}},129,"listPriceSource")',
                `choice({{"auction",ru and "Аукцион" or ${L('Auction house', '拍卖行')}},{"vendor",ru and "Торговец" or ${L('Vendor', '商人')}}},129,"listPriceSource")`,
            ],
            [
                'UI.Text(window,"Arcane Salvager:",nil,{{"TOPLEFT",18,-172}})',
                `UI.Text(window,${L('Arcane Salvager:', 'Arcane Salvager：')},nil,{{"TOPLEFT",18,-172}})`,
            ],
            [
                'choice({{"auto",ru and "По бафу" or "Detect buff"},{"off",ru and "Без бонуса" or "No bonus"},{"on",ru and "Планировать" or "Plan with bonus"}},193,"salvagerMode")',
                `choice({{"auto",ru and "По бафу" or ${L('Detect buff', '检测增益')}},{"off",ru and "Без бонуса" or ${L('No bonus', '无加成')}},{"on",ru and "Планировать" or ${L('Plan with bonus', '按加成规划')}}},193,"salvagerMode")`,
            ],
            [
                'UI.Text(window,ru and "Оценочный бонус к стоимости (%):" or "Estimated value bonus (%):",nil,{{"TOPLEFT",18,-242}})',
                `UI.Text(window,ru and "Оценочный бонус к стоимости (%):" or ${L('Estimated value bonus (%):', '估值加成（%）：')},nil,{{"TOPLEFT",18,-242}})`,
            ],
            [
                '"The exact Salvager bonus is unverified. 0% keeps the baseline. Your percentage models expected value, not in-game probabilities; additional materials are not included.\\n\\nYour yields are saved separately with and without the Salvager buff. After 20 samples per item, forecasts use observed mean yields. Until then, forecasts use item type and level."',
                L(
                    'The exact Salvager bonus is unverified. 0% keeps the baseline. Your percentage models expected value, not in-game probabilities; additional materials are not included.\\n\\nYour yields are saved separately with and without the Salvager buff. After 20 samples per item, forecasts use observed mean yields. Until then, forecasts use item type and level.',
                    'Arcane Salvager 的确切加成尚未验证。0% 保持基础估值。你填写的百分比用于模拟期望价值，并非游戏内实际概率；不包含额外材料。\\n\\n有和没有 Arcane Salvager 增益时的分解产出会分开保存。每个物品达到 20 个样本后，预测使用观察到的平均产出；在此之前，预测使用物品类型和等级。'
                ),
            ],
            [
                'text=ru and "Защита по прибыли" or "Profit protection"',
                `text=ru and "Защита по прибыли" or ${L('Profit protection', '利润保护')}`,
            ],
            [
                'UI.Text(window,ru and "Минимальная прибыль (% от цены выше):" or "Minimum profit (% of selected price):",nil,{{"TOPLEFT",18,-460}})',
                `UI.Text(window,ru and "Минимальная прибыль (% от цены выше):" or ${L('Minimum profit (% of selected price):', '最低利润（所选价格的 %）：')},nil,{{"TOPLEFT",18,-460}})`,
            ],
            [
                '"Protects the automatic queue; manual selection overrides it.\\nMissing prices skip the item. Profit is before AH fees."',
                L(
                    'Protects the automatic queue; manual selection overrides it.\\nMissing prices skip the item. Profit is before AH fees.',
                    '保护自动队列；手动选择不受此限制。\\n缺少价格的物品会被跳过。利润为扣除拍卖行手续费前的数值。'
                ),
            ],
            [
                'protection:SetText((ru and "Защита по прибыли: " or "Profit protection: ")..(App.db.profitProtection and (ru and "вкл." or "on") or (ru and "выкл." or "off")))',
                `protection:SetText((ru and "Защита по прибыли: " or ${L('Profit protection: ', '利润保护：')})..(App.db.profitProtection and (ru and "вкл." or ${L('on', '开启')}) or (ru and "выкл." or ${L('off', '关闭')})))`,
            ],
        ],
    },
    {
        file: 'UI/Settings.lua',
        replacements: [
            [
                'UI.Text(window, App.L.LANGUAGE_AUTO .. " (" .. GetLocale() .. ")", nil, {{"TOPLEFT", 18, -464}})',
                'UI.Text(window, App.L.LANGUAGE_AUTO .. ns.Localize(" (" .. GetLocale() .. ")", "（" .. GetLocale() .. "）"), nil, {{"TOPLEFT", 18, -464}})',
            ],
            [
                'text=GetLocale()=="ruRU" and "Оценка и отображение…" or "Forecast and display…"',
                `text=GetLocale()=="ruRU" and "Оценка и отображение…" or ${L('Forecast and display…', '预测与显示…')}`,
            ],
            [
                'auto=GetLocale()=="ruRU" and "Авто" or "Auto"',
                `auto=GetLocale()=="ruRU" and "Авто" or ${L('Auto', '自动')}`,
            ],
            [
                'sourceButton:SetText((GetLocale()=="ruRU" and "Цены: " or "Prices: ") .. source .. "  v")',
                `sourceButton:SetText((GetLocale()=="ruRU" and "Цены: " or ${L('Prices: ', '价格：')}) .. source .. "  v")`,
            ],
        ],
    },
    {
        file: 'UI/ItemList.lua',
        replacements: [
            [
                'text=(ru and "Распыление: " or "DE value: ")..(expected and money(expected) or "?")',
                `text=(ru and "Распыление: " or ${L('DE value: ', '分解价值：')})..(expected and money(expected) or "?")`,
            ],
            [
                '.."   "..color..(ru and "Прибыль: " or "Profit: ")..amount',
                `.."   "..color..(ru and "Прибыль: " or ${L('Profit: ', '利润：')})..amount`,
            ],
            [
                '.." ("..(profitSource=="vendor" and (ru and "торговец" or "vendor") or (ru and "аукцион" or "AH"))..")|r"',
                `..(profitSource=="vendor" and (ru and " (торговец)" or ${L(' (vendor)', '（商人）')}) or (ru and " (аукцион)" or ${L(' (AH)', '（拍卖行）')})).."|r"`,
            ],
        ],
    },
    {
        file: 'DisenchantResults.lua',
        replacements: [
            [
                'GetLocale()=="ruRU" and "Распыление: данные нового синего предмета Forever не подтверждены." or "Disenchant: this new Forever rare has no verified yield data."',
                `GetLocale()=="ruRU" and "Распыление: данные нового синего предмета Forever не подтверждены." or ${L('Disenchant: this new Forever rare has no verified yield data.', '分解：这个新的 Forever 精良物品没有经过验证的产出数据。')}`,
            ],
            [
                'L.DE_EXPECTED_VALUE or "Expected disenchant value"',
                `L.DE_EXPECTED_VALUE or ${L('Expected disenchant value', '预计分解价值')}`,
            ],
            [
                '(GetLocale()=="ruRU" and "По вашим распылениям: " or "Based on your disenchants: ") .. results.samples .. (GetLocale()=="ruRU" and ". Наблюдаемые частоты, не гарантии." or ". Observed frequencies, not guarantees.")',
                `(GetLocale()=="ruRU" and "По вашим распылениям: " or ${L('Based on your disenchants: ', '基于你的分解记录：')}) .. results.samples .. (GetLocale()=="ruRU" and ". Наблюдаемые частоты, не гарантии." or ${L('. Observed frequencies, not guarantees.', ' 次。这是观察到的频率，并非保证。')})`,
            ],
            [
                '(GetLocale()=="ruRU" and "Arcane Salvager: оценка с пользовательским бонусом +" or "Arcane Salvager: user-estimated bonus +")',
                `(GetLocale()=="ruRU" and "Arcane Salvager: оценка с пользовательским бонусом +" or ${L('Arcane Salvager: user-estimated bonus +', 'Arcane Salvager：用户估算加成 +')})`,
            ],
        ],
    },
    {
        file: 'Core/Inventory.lua',
        replacements: [
            [
                '"|cffff7f00SET|r"',
                L('|cffff7f00SET|r', '|cffff7f00套装|r'),
            ],
        ],
    },
    {
        file: 'UI/Diagnostics.lua',
        replacements: [
            [
                'add("AH scanner", not failed, scan.Diagnostic())',
                `add(${L('AH scanner', '拍卖行扫描器')}, not failed, scan.Diagnostic())`,
            ],
        ],
    },
    {
        file: 'Statistics.lua',
        replacements: [
            [
                '.. (_G["ITEM_QUALITY" .. quality .. "_DESC"] or tostring(quality)) .. ": " .. count .. "|r"',
                `.. (_G["ITEM_QUALITY" .. quality .. "_DESC"] or tostring(quality)) .. ns.Localize(": ", "：") .. count .. "|r"`,
            ],
            [
                '.. "\\n" .. L.STATS_QUALITY .. " " .. table.concat(qualities, "   "))',
                `.. "\\n" .. L.STATS_QUALITY .. ns.Localize(" ", "") .. table.concat(qualities, "   "))`,
            ],
        ],
    },
];

module.exports = { rules };
