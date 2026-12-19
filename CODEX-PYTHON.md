# Codex + Python（海马云）

## 一键装
```powershell
powershell -ExecutionPolicy Bypass -File C:\muse-work\bootstrap\bootstrap.ps1 -InstallPython -InstallGit -InstallCodex
```
- Python 3.12（winget `Python.Python.3.12`），自动建 `C:\muse-work\venv`。
- Node LTS（Codex 依赖）+ `npm install -g @openai/codex`。
- PyTorch 不自动下（大、版本要对驱动）：验 GPU 后按任务装，权重/安装包优先 1050Ti 缓存。

## Codex 用 Astra（用户 自己对话）
```powershell
codex -m gpt-6-astra
```
- A 字头 = `gpt-6-astra`（优先）；503/额度不足重试，备用 `gpt-6.1-sol`，如实报实际模型。
- 永久改默认：把 `codex-config.toml.template` 复制为 `%USERPROFILE%\.codex\config.toml`
  并按模板注释填 provider；**Key 只放环境变量，不写进文件/聊天/包里**，
  海马云只放当次最小权限，关机即失效。
- 更新提示（0.178→0.179）按回车更新即可，不改模型配置。

## 冒烟验收
```powershell
C:\muse-work\venv\Scripts\python.exe --version
codex --version
nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv
```
三行都有输出 + bootstrap 报告 JSON 生成 = 可派活。
