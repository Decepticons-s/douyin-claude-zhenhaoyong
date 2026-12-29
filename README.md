# 克劳德真好用

抖音账号「克劳德真好用」的个人主页，线上地址 https://great-router.com/ 。

整个网站就是 `index.html` 一个文件：像素画、铁轨和小火车都由页面里的脚本画出来，没有外部资源。直接用浏览器打开就能预览。

- **改内容**：视频、手记和播放数在脚本里「内容：改这里」那一段。播放数是手工抄的，更新时把页脚的截止日期一起改。
- **会员计划**：`id="members"`。「专属会员」的价格和权益与商城的 `member-exclusive`、商城会员的起价都是手写的，要和仓库 `great-router-shop` 一起改。
- **改联系方式**：页面底部的 `footer`，微信号在 `id="wx"`。
- **检查**：`node tools/check.cjs`，确认脚本没有语法错误、只链接允许的网站、站内锚点有效。
- **部署**：推送 `main`，CI 通过后 `srv-deploy` 自动运行 `deploy.sh`，把文件放到 `/srv/great-router/new-api/public/vibe/`。备份在 `/root/backups/douyin-claude-zhenhaoyong/`，留最近 10 份。回滚用 `git revert`。

域名 `great-router.com` 由仓库 `great-router-home` 的 `new-api/nginx/default.conf` 管，只有这一个页面，对所有地区开放。访问统计里仍记成 `/vibe/`，和以前的数字接得上。
