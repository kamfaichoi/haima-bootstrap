# 海马云一键恢复 SOP（目标 10 分钟可派活）

前提：关机无存档，一切在机外。包主份在小莫工作区
`workspace/proactivity/haima-cloud-20261219/bootstrap/`，副份同步 1050Ti
`D:\muse-work\haima-bootstrap\`（待同步），Drive 第三份待上传。密钥不进包。

## 计时表（夜间 0–9 点 120 金币/小时优先，白天 240 只短验）
| 时间 | 谁 | 做什么 |
|---|---|---|
| 0–2 分 | 用户 | 开海马云 70 标配；开云界线登录选节点（见 PROXY-YUNJIE.md）；开豆包 |
| 2–4 分 | 用户+豆包 | 豆包粘贴 RUN-ME-FIRST.txt 固定句；装/开 Muse，用户 登录配对 |
| 4–5 分 | 用户 | Muse 设置开两个开关（见 SWITCH-GUIDE-ZH.md），UAC 点允许 |
| 5–8 分 | 小莫/豆包 | 把本包放 `C:\muse-work\bootstrap\`，跑一键脚本（下） |
| 8–10 分 | 小莫 | 验开关三动作+GPU+回传小文件，过线派短任务，不过关机止损 |

## 一键命令（PowerShell，选一）
```powershell
# 快验（默认，约1分钟）：建目录+验GPU/Python/Codex/网络+出报告
powershell -ExecutionPolicy Bypass -File C:\muse-work\bootstrap\bootstrap.ps1

# 全装（首次/需要时）：+Python3.12+Git+Node+Codex，venv自动建
powershell -ExecutionPolicy Bypass -File C:\muse-work\bootstrap\bootstrap.ps1 -InstallPython -InstallGit -InstallCodex
```
旧 `install.ps1`（全装 Chrome/VSCode）已降级备用，无人值守不需要，不默认跑。

## 过线判定（Astra 方案）
- 显存 ≥12GB 且回传 ≤5 分钟且重装 ≤10 分钟 → 夜间长跑候选，分段 30–60 分钟、段段回传。
- 显存 8–12GB / 回传 5–15 分钟 → 只短段高频回传。
- 显存 <8GB / GPU 不可用 / 回传 >15 分钟 / 重装 >30 分钟 → 放弃长跑，关机止损，长活回 Kaggle/AutoDL。
- 验机封顶 1 小时；空转/弹窗无人点 → 立即关机，不挂机扣费。

## 关机前必查
1. `C:\muse-work\out\` + `logs\` 已回传机外并确认可读；
2. 无后台任务在跑；3. 记金币余额/扣减（对 120/小时）；4. 截会员页查续费与金币有效期（仍未知）。
