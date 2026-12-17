'use strict';

// 构建期给上游 Disenchantry 打简体中文补丁。
// 用法：node scripts/patch-upstream.js <上游 Disenchantry 目录>
// 只修改传入的暂存目录（staging），不会碰仓库外或工作区里的上游源码。

const fs = require('fs');
const path = require('path');
const { rules } = require('./patch-rules');

const repoRoot = path.resolve(__dirname, '..');
const addonDir = path.resolve(process.argv[2] || '');

function fail(message) {
    console.error(`错误：${message}`);
    process.exit(1);
}

function warn(message) {
    console.warn(`警告：${message}`);
}

function readText(file) {
    if (!fs.existsSync(file)) fail(`找不到文件：${file}`);
    return fs.readFileSync(file, 'utf8');
}

function parseVersionFromToc(toc) {
    const line = toc.split(/\r?\n/).find((item) => /^##\s*Version\s*:/.test(item));
    return line ? line.replace(/^##\s*Version\s*:\s*/, '').trim() : '';
}

function parseUpstreamVersionFromPackage(pkg) {
    const line = pkg.split(/\r?\n/).find((item) => /^--\s*Upstream-Version\s*:/.test(item));
    return line ? line.replace(/^--\s*Upstream-Version\s*:\s*/, '').trim() : '';
}

function parseZhKeys(pkg) {
    const keys = new Set();
    for (const match of pkg.matchAll(/^\s*\["([A-Za-z0-9_]+)"\]\s*=/gm)) {
        keys.add(match[1]);
    }
    return keys;
}

function collectUpstreamKeys(dir) {
    const keys = new Set();
    const base = readText(path.join(dir, 'Locales.lua'));
    for (const match of base.matchAll(/^\s*\["([A-Za-z0-9_]+)"\]\s*=\s*\{/gm)) {
        keys.add(match[1]);
    }
    const additional = readText(path.join(dir, 'Locales', 'Additional.lua'));
    for (const match of additional.matchAll(/^([A-Za-z][A-Za-z0-9_]+)\|/gm)) {
        keys.add(match[1]);
    }
    return keys;
}

function patchToc(tocPath, toc) {
    const eol = toc.includes('\r\n') ? '\r\n' : '\n';
    const lines = toc.split(/\r?\n/);
    if (!lines.some((line) => line.trim() === 'Locales\\Additional.lua')) {
        fail('TOC 中找不到 Locales\\Additional.lua，无法插入 zhCN 语言包');
    }
    const out = [];
    let insertedZh = false;
    let titleZh = false;
    let notesZh = false;
    for (const line of lines) {
        out.push(line);
        if (/^##\s*Title\s*:/.test(line) && !titleZh && !/^##\s*Title-zhCN\s*:/.test(line)) {
            out.push('## Title-zhCN: Disenchantry 简体中文');
            titleZh = true;
        }
        if (/^##\s*Notes\s*:/.test(line) && !notesZh && !/^##\s*Notes-zhCN\s*:/.test(line)) {
            out.push('## Notes-zhCN: 专业技能工具，包含物品保护、材料预测与统计。');
            notesZh = true;
        }
        if (line.trim() === 'Locales\\Additional.lua') {
            if (!lines.some((item) => item.trim() === 'Locales\\zhCN.lua')) {
                out.push('Locales\\zhCN.lua');
                insertedZh = true;
            }
        }
    }
    if (!insertedZh && !lines.some((item) => item.trim() === 'Locales\\zhCN.lua')) {
        fail('未能把 Locales\\zhCN.lua 插入 TOC');
    }
    fs.writeFileSync(tocPath, out.join(eol), 'utf8');
    return { insertedZh, titleZh, notesZh };
}

function main() {
    if (!process.argv[2]) fail('用法：node scripts/patch-upstream.js <上游 Disenchantry 目录>');
    const tocPath = path.join(addonDir, 'Disenchantry.toc');
    if (!fs.existsSync(addonDir)) fail(`暂存目录不存在：${addonDir}`);
    const toc = readText(tocPath);
    const zhPath = path.join(repoRoot, 'zhCN.lua');
    const zhPackage = readText(zhPath);
    const upstreamVersion = parseVersionFromToc(toc);
    const baseline = parseUpstreamVersionFromPackage(zhPackage);
    if (!upstreamVersion) fail('无法从上游 TOC 解析 Version');
    if (baseline && baseline !== upstreamVersion) {
        warn(`zhCN.lua 声明 Upstream-Version ${baseline}，上游 TOC 版本为 ${upstreamVersion}，新增文本可能尚未翻译`);
    }

    // 1. 语言包：复制到上游 Locales/zhCN.lua，并让它在 Locales.lua 之前加载。
    const zhTarget = path.join(addonDir, 'Locales', 'zhCN.lua');
    fs.mkdirSync(path.dirname(zhTarget), { recursive: true });
    fs.writeFileSync(zhTarget, zhPackage, 'utf8');
    const tocResult = patchToc(tocPath, toc);

    // 2. 硬编码英文：在暂存副本中替换为 ns.Localize("English", "中文")。
    let totalReplacements = 0;
    const patchedFiles = [];
    for (const rule of rules) {
        const filePath = path.join(addonDir, rule.file);
        const original = readText(filePath);
        let content = original.replace(/\r\n/g, '\n');
        let countForFile = 0;
        for (const [find, replace] of rule.replacements) {
            const normalizedFind = find.replace(/\r\n/g, '\n');
            const hits = content.split(normalizedFind).length - 1;
            if (hits !== 1) {
                fail(`${rule.file} 中补丁原文出现 ${hits} 次（应为 1 次）：${normalizedFind.slice(0, 100)}`);
            }
            content = content.replace(normalizedFind, replace);
            countForFile += 1;
        }
        fs.writeFileSync(filePath, content, 'utf8');
        patchedFiles.push(`${rule.file}（${countForFile} 处）`);
        totalReplacements += countForFile;
    }

    // 3. 校验词条覆盖：上游新增的键如果缺失，只警告不阻断打包。
    const zhKeys = parseZhKeys(zhPackage);
    const upstreamKeys = collectUpstreamKeys(addonDir);
    const missing = [...upstreamKeys].filter((key) => !zhKeys.has(key)).sort();
    const extra = [...zhKeys].filter((key) => !upstreamKeys.has(key)).sort();
    if (missing.length > 0) {
        warn(`zhCN.lua 缺少 ${missing.length} 个上游词条，将回退到上游自带文本：${missing.slice(0, 20).join(', ')}${missing.length > 20 ? ' …' : ''}`);
    }
    if (extra.length > 0) {
        warn(`zhCN.lua 有 ${extra.length} 个上游不存在的词条（不影响运行）：${extra.join(', ')}`);
    }

    console.log('简体中文补丁已应用到暂存目录：');
    console.log(`  上游版本：${upstreamVersion}（语言包基线：${baseline || '未声明'}）`);
    console.log(`  新增：Locales/zhCN.lua（${zhKeys.size} 个词条；覆盖上游 ${upstreamKeys.size} 个键）`);
    console.log(`  TOC：${tocResult.insertedZh ? '已插入 Locales\\zhCN.lua' : '已存在 Locales\\zhCN.lua'}${tocResult.titleZh ? '，已添加中文标题' : ''}${tocResult.notesZh ? '，已添加中文说明' : ''}`);
    console.log(`  源码替换：${totalReplacements} 处`);
    for (const item of patchedFiles) console.log(`    - ${item}`);
    if (baseline === upstreamVersion) console.log('  版本一致性：OK');
}

main();
