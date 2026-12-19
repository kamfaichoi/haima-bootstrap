# haima-bootstrap

海马云电脑（关机无存档）一键恢复包。无任何密钥、账号、密码；登录与 UAC 必须本人手动。

## 用法（每次开机）
1. 装豆包、装云界线并登录选节点。
2. 把仓库根目录 `DOUBAO-FIXED-SENTENCE.txt` 里的固定句粘给豆包（或自己在 PowerShell 跑下面命令）。
3. 豆包下载 `bootstrap.ps1`、核 SHA-256、运行装 Python/Git/Node/Codex 并报 GPU。

固定下载地址：
https://raw.githubusercontent.com/kamfaichoi/haima-bootstrap/main/bootstrap.ps1

手动运行：
```powershell
powershell -ExecutionPolicy Bypass -File C:\muse-work\bootstrap\bootstrap.ps1 -InstallPython -InstallGit -InstallCodex
```

文件：bootstrap.ps1（主脚本，幂等）、SOP-10MIN.md、SWITCH-GUIDE-ZH.md、PROXY-YUNJIE.md、CODEX-PYTHON.md、codex-config.toml.template（无密钥，Key 只走环境变量）。
