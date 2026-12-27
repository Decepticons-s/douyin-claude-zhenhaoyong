// 检查页面：脚本语法、允许的外部网站、站内锚点。
const { readFileSync } = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const html = readFileSync(path.join(__dirname, "../index.html"), "utf8");
const problems = [];
const allowed = new Set(["www.douyin.com", "shop.great-router.com", "www.great-router.com", "www.w3.org"]);
for (const [, host] of html.matchAll(/(?:https?:)?\/\/([a-z0-9-]+(?:\.[a-z0-9-]+)+)/gi)) if (!allowed.has(host)) problems.push(`链接到了 ${host}`);
const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)];
if (!scripts.length) problems.push("没有找到脚本");
for (const [, code] of scripts) try { new vm.Script(code); } catch (error) { problems.push(`脚本语法错误：${error.message}`); }
for (const [, id] of html.matchAll(/(?:href="#|data-copy=")([\w-]+)"/g)) if (!html.includes(`id="${id}"`)) problems.push(`找不到 id="${id}"`);
if (problems.length) { console.error(problems.join("\n")); process.exit(1); }
console.log("PASS 脚本语法、外部链接、站内锚点");
