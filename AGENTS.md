# AGENTS.md

## 日常工作流程（每次变更都必须遵守）

GitHub 私有仓库的 `main` 是唯一的正式版本，线上只能由它更新。

1. **打开工作区**：在 `/data/workspaces/douyin-claude-zhenhaoyong` 里改，本地没有就从 GitHub 克隆到这里。先 `git pull --ff-only`；有别人没提交的改动，先弄清楚再动。除非用户要求，不建 worktree。
2. **修改**：改完先在本地做检查，只提交本次相关的文件。
3. **推送**：提交后推到 GitHub 的 `main`。没做完或要先给用户看的，推到分支，分支不会上线。不 force push。
4. **等 CI**：推送后用 `gh run list --branch main --limit 1` 找到这次运行，`gh run watch <id> --exit-status` 等它结束。失败就修好再推，不要绕过检查。
5. **等自动部署**：`srv-deploy` 每 2 分钟检查一次 `main`。用 `srv-deploy status` 确认 `douyin-claude-zhenhaoyong` 的 DEPLOYED 是本次提交、FAILED 不是，再检查线上效果，才算完成。日志在 `/var/lib/srv-deploy/deploy.log`。服务忙时会自动推迟。

**不要跳过 GitHub 直接部署到 `/srv`**：不直接改 `/srv` 里的程序和配置，不手动复制文件过去，不在那里手动换版本，不手动运行 `deploy.sh`（`--dry-run` 预览可以），也不用 `DEPLOY_FORCE=1`。自动部署没接通或失败时，修好它或告诉用户，不要绕过。只有用户明确要求紧急处理时例外，事后马上把改动补回仓库。

密钥、`.env`、数据库和上传文件只留在服务器，不进 GitHub。
