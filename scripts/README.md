# F:\Certs 脚本目录

## 规则（必须遵守）

1. **所有证书/密钥生成必须通过本目录的脚本调用，禁止直接执行 `openssl` / `keytool` 原生命令。**
2. 不同类型证书使用不同脚本；不要在一个脚本里混用生成逻辑。
3. 脚本默认拒绝覆盖已有文件。确认要替换时显式加 `-Force`；脚本只删除自己负责的固定文件名，不会清空整个目录。
4. 不传口令时脚本会随机生成并打印，生成后必须立刻登记到 `F:\Certs\README.md`，否则无法恢复。
5. 每次生成/替换后执行：
   - `powershell -ExecutionPolicy Bypass -File F:\Certs\scripts\update-checksums.ps1`
   - `powershell -ExecutionPolicy Bypass -File F:\Certs\scripts\verify-checksums.ps1`
6. 旧的 19 个 `.bat` 已归档到 `legacy\`，仅作历史查阅，**不要再运行**。

## 脚本清单

| 脚本 | 用途 |
|---|---|
| `generate-mtls-cert-chain.ps1` | 自签 CA + 服务端 + 客户端 mTLS 证书链，可附带导出客户端 p12 |
| `generate-electron-code-sign.ps1` | Electron/Windows 自签代码签名证书与 PFX（codeSigning EKU） |
| `generate-android-keystore.ps1` | Android 应用签名库（PKCS12 内容，`.jks` 扩展名） |
| `update-checksums.ps1` | 重建 `F:\Certs\SHA256SUMS.txt` |
| `verify-checksums.ps1` | 校验所有受管文件的 SHA-256 |
| `lib\common.ps1` | 公共函数：工具定位、口令生成、主题拼装、覆盖保护、清单更新 |

## 调用示例

统一用 PowerShell 调用（本机为 Windows PowerShell 5.1）：

```powershell
# mTLS 证书链（含客户端 p12，新口令由脚本生成并打印）
powershell -ExecutionPolicy Bypass -File F:\Certs\scripts\generate-mtls-cert-chain.ps1 `
  -Name llsmat -OutputDir F:\Certs\llsmat.com -ExportP12

# 兼容旧客户端的 p12 算法（不推荐，仅在必须兼容旧 PBE-SHA1-3DES 时使用）
powershell -ExecutionPolicy Bypass -File F:\Certs\scripts\generate-mtls-cert-chain.ps1 `
  -Name llsmat -OutputDir F:\Certs\llsmat.com -ExportP12 -LegacyP12 -P12Password '<password>'

# Electron 自签代码签名证书 + PFX
powershell -ExecutionPolicy Bypass -File F:\Certs\scripts\generate-electron-code-sign.ps1 `
  -Name auto-tile-code-sign -OutputDir F:\Certs\electron -Password '<password>' -Force

# 用已有私钥重新签发（例如延长有效期）
powershell -ExecutionPolicy Bypass -File F:\Certs\scripts\generate-electron-code-sign.ps1 `
  -Name auto-tile-code-sign -OutputDir F:\Certs\electron `
  -ExistingKey F:\Certs\electron\auto-tile-code-sign.key -Password '<password>' -Force

# Android 应用签名库
powershell -ExecutionPolicy Bypass -File F:\Certs\scripts\generate-android-keystore.ps1 `
  -AppName labdev -OutputDir F:\Certs\android `
  -StorePassword '<password>' -KeyPassword '<password>' -Force
```

## 验证记录

2026-12-08 已在临时目录端到端验证：mTLS 链生成（含 p12）、Electron 自签证书生成、复用已有私钥重新签发、Android keystore 生成、完整性校验，全部退出码 0；`verify-checksums.ps1` 校验 23 项全部 OK。验证产物未写入 `F:\Certs` 的受管目录。

## 工具依赖

- OpenSSL：优先 `C:\Program Files\Git\usr\bin\openssl.exe`，否则从 `PATH` 查找。
- keytool：优先 `JAVA_HOME\bin\keytool.exe`，否则扫描 `C:\Program Files\Java\jdk-*`，最后查 `PATH`。
- 脚本内容保持 ASCII，避免 Windows PowerShell 5.1 的编码问题。
