# F:\Certs 证书与密钥维护文档

> 最后核对：2026-12-08。本目录包含明文私钥与口令。证书/密钥本体不入库；本仓库为个人私有仓库，仅存放维护文档与生成脚本，口令随文档一并保存在此私有仓库中。
>
> Git：`git@github.com:jk553633/certs.git`（`main`，私有库）。提交 `3d1f6bc` 已推送。证书目录 `llsmat.com/`、`android/`、`electron/` 由 `.gitignore` 排除；克隆后需在本机按 §3 脚本重新生成本地证书，校验清单才可用。

## 0. 目录结构

| 路径 | 内容 |
|---|---|
| `F:\Certs\llsmat.com\` | llsmat.com 的 TLS / mTLS 证书链：CA、服务端、客户端、PKCS#12、扩展配置 |
| `F:\Certs\android\` | 集中归档的 4 份 Android 应用签名库（从各工程复制，原件未移动） |
| `F:\Certs\electron\` | Auto Tile 的 Windows 自签代码签名证书、私钥、CSR 与 PFX |
| `F:\Certs\scripts\` | 分类证书生成脚本（PowerShell）；旧 19 个 `.bat` 已归档到 `legacy\` |
| `F:\Certs\SHA256SUMS.txt` | 上述证书/密钥文件的 SHA-256 校验清单 |

---

## 1. TLS / mTLS 证书现状（llsmat.com）

### 1.1 自建 CA 证书链（mTLS 用）

统一主题信息：`C=CN, ST=HuBei, L=WuHan, O=LLSMAT, OU=LLSMAT-A01, emailAddress=xiazhe@llsmat.com`。

| 角色 | 文件 | CN | 有效期（UTC） | SHA-256 指纹 |
|---|---|---|---|---|
| 根 CA | `llsmat.com\ca.key` / `ca.pem` | `llsmat.com` | 2025-04-19 → 2035-04-17 | `6D:08:50:15:D5:3E:51:3A:5C:30:5A:88:07:41:07:03:09:59:34:F6:D3:0D:C6:CE:2E:77:4F:A3:F8:B7:BD:63` |
| 服务端（正式） | `llsmat.com\server.key` / `server.pem` | `server.llsmat.com` | 2025-04-19 → 2035-04-17 | `35:D0:AF:F2:52:C7:C7:E0:FB:7E:46:49:1A:E5:FC:CE:D4:EC:7E:F1:16:29:03:D4:0B:74:B6:60:4D:86:1A:70` |
| 服务端（早期） | `llsmat.com\server.cer` | `server.llsmat.com` | 2025-04-19 → 2035-04-17 | `D3:AF:5A:45:B1:17:D8:EF:0E:28:E6:C9:AB:98:9E:97:A6:29:05:34:34:3C:A8:88:DB:8E:67:05:AD:6E:63:69` |
| 客户端 | `llsmat.com\client.key` / `client.pem` | `client.llsmat.com` | 2025-04-19 → 2035-04-17 | `F1:21:60:48:81:CE:A4:EB:45:A1:F3:7B:B1:16:95:99:5E:23:DB:32:AA:51:78:A4:E5:B4:96:7E:F3:D2:55:DE` |
| 客户端 PKCS#12 | `llsmat.com\client.p12` | 同上（由 `client.pem` + `client.key` 打包） | 同上 | 口令见 §1.3 |

- `server_ext.cnf`：`subjectAltName = DNS:server.llsmat.com`（**正式服务端证书带了 SAN**）。
- `client_ext.cnf`：`extendedKeyUsage = clientAuth`，`keyUsage = digitalSignature, keyEncipherment`。注意 `9.1.bat` 签发 `client.pem` 时**没有**带这个扩展文件，现有 `client.pem` 实际无 EKU 扩展；`15.bat` 的 `-extfile <(...)` 写法在 Windows `.bat` 中不可直接用。
- `server.cer` 是同名的早期服务端证书（无 SAN），当前有效配置以 `server.pem` 为准。

### 1.2 ZeroSSL 公钥证书（网站 HTTPS，与上面自建 CA 无关）

- `llsmat.com\fullchain.cer`：`CN=llsmat.com`，签发者 `ZeroSSL ECC DV SSL CA 2`，有效期 **2026-11-07 → 2027-02-05**。
- `llsmat.com\llsmat.com.key`：与 `fullchain.cer` 公钥匹配（已用openssl比对公钥哈希 `1072e169…`），是 ECC 私钥（227 字节）。
- **这里只是缓存副本**：该证书在别处定时更新，本目录不负责续期维护；也不要把这套证书当 mTLS 客户端证书用。

### 1.3 口令

| 项目 | 口令 |
|---|---|
| `client.p12` 导出/导入口令 | `IU887O549CwNVk6e7mYZos1EL5aunlpD` |

`client.p12` 当前使用 `PBE-SHA1-3DES` 加密 + `SHA1` MAC（`10.bat` 最终生效行），兼容旧客户端但强度弱；如对端支持，重新导出时建议改用 `AES-256-CBC` + `macalg sha256`。

### 1.4 旧脚本逐条说明（`F:\Certs\scripts\legacy\`，仅历史查阅）

脚本统一使用 `C:\Program Files\Git\usr\bin\openssl.exe`（`14.bat`、`13.bat` 未自行定义该变量，依赖外部环境）。

| 脚本 | 作用 |
|---|---|
| `1.bat` | 生成 `root.key`（RSA 2048），根链第一步 |
| `2.1.bat` | 用 `root.key` 生成 `root.csr`（`-subj` 固定主题） |
| `2.2.bat` | 查看 `root.csr` 内容 |
| `3.bat` | 用 `root.key` 自签 `root.crt`（3650 天） |
| `4.bat` | 生成 `server.key`（RSA 2048） |
| `5.1.bat` | 生成 `server.csr`（CN=server.llsmat.com） |
| `5.2.bat` | 查看 `server.csr` |
| `6.bat` | 用 **ca.pem/ca.key** 签发 `server.pem`（SHA256、3650 天、带 `server_ext.cnf`） |
| `7.bat` | 生成 `client.key`（RSA 2048） |
| `8.1.bat` | 生成 `client.csr`（CN=client.llsmat.com） |
| `8.2.bat` | 查看 `client.csr` |
| `9.1.bat` | 用 ca 签发 `client.pem`（3650 天，**未带扩展文件**） |
| `9.2.bat` | 查看 `client.pem` |
| `10.bat` | `client.pem` + `client.key` 导出 `client.p12`，最终生效行为 PBE-SHA1-3DES + SHA1 MAC；前 3 行是 AES/legacy 尝试（已注释） |
| `11.bat` | 用 curl 做双向 TLS 验证（`--cert client.pem --key client.key https://server.llsmat.com -k -v`）；第 9 行误把 `client.csr` 当证书用 |
| `12.bat` | 查看证书详情，当前生效行是 `x509 -in client.crt`，但目录里只有 `client.pem`，该行会失败 |
| `13.bat` | 从 `client.p12` 反导出 `client.pem`（未写 `-passin`，运行时会提示输入口令） |
| `14.bat` | 临时试验台：`s_server`/`s_client` 本地与 `47.97.157.195:443/8443` 连接测试、证书签发、p12 查看；不是干净流程 |
| `15.bat` | 一键生成 CA+服务端+客户端的尝试（CA/server RSA2048，客户端 secp384r1，`-days 3650`）；**会先删除 `ca.*`/`server.*`/`client.*`，且 `-extfile <(...)` 在 .bat 中不兼容，末尾有 `pause`** |

两套 CA 链并存：`1/2.1/2.2/3.bat` 走 `root.*`（自签根），`15.bat` 及 `6/9.1.bat` 走 `ca.*`。目录里**没有 `root.crt`/`root.key`**，实际使用与留存的证书都是 `ca.*` 这一套；`root.*` 流程视为废弃草稿。

---

## 2. Android 签名密钥（集中归档）

5 个工程引用 5 个路径，但其中两个 `order.jks` 字节完全一致，因此归档为 4 份。全部为 **PKCS12 格式（虽然扩展名是 `.jks`）**，均含单个 `PrivateKeyEntry`，别名 `key0`，2048 位 RSA，自签名证书；`debug` 与 `release` 共用同一签名配置，v1/v2 签名均开启。

| 应用/工程 | 归档文件 | 原始 keystore 路径 | 证书有效期（CST） | 证书 SHA-256 指纹 |
|---|---|---|---|---|
| labdev | `android\labdev.jks` | `E:\git\llsmat\labdev\src\android\app\labdev.jks` | 2025-04-11 → 2050-04-05 | `F7:B7:8B:79:8D:4B:A7:AC:E9:1D:2B:2C:C7:CF:DD:10:8D:2B:E7:BC:AE:0D:FD:6E:36:26:DB:7C:03:F9:DB:80` |
| pickup | `android\pickup.jks` | `E:\git\llsmat\pickup\src\android\app\pickup.jks` | 2024-07-09 → 2049-07-03 | `85:A1:20:12:A1:BE:8A:52:23:82:70:C2:A2:22:52:FF:64:EA:F2:14:E4:95:C3:74:1D:EF:44:C5:3C:AB:B9:CB` |
| wetland | `android\wetland.jks` | `E:\git\llsmat\wetland\src\android\app\wetland.jks` | 2024-04-28 → 2049-04-22 | `24:75:A2:71:F2:62:10:E0:57:E4:98:A7:44:3B:66:3C:65:19:CA:03:A8:BB:2F:E8:1E:02:79:A8:9F:17:44:13` |
| order（厨师端 + 收银端共用） | `android\order.jks` | `…\llsmat-ui-chef\androidApp\platforms\android\app\order.jks`（与 cashier 端同文件） | 2023-09-06 → 2048-08-30 | `DC:D8:1A:E4:19:41:7B:A5:23:A1:D8:5C:7C:4D:41:04:09:A0:1A:EA:F5:E5:39:CE:5D:98:7D:94:96:6D:93:C6` |

### 2.1 口令与别名

以下别名均为 `key0`，口令已用 `keytool -list` 实际验证通过（可直接复制）：

- **labdev**：storePassword = `6pwBnSl7uJ54|D8my2K$EV9~G1Y]t;o-`；keyPassword = `Uwf%9^0Y[5T2nvx)3h7b/NO4mKMD;1dX`
- **pickup**：storePassword = `]u1JtT^IZ/0%W(cN9LV75nih36r4kCg{`；keyPassword = `9h#s!_GH)1054uc8q7L6XT[SpEwR|jUm`
- **wetland**：storePassword = `X+6r3ZG$84{sK2j^mcUpfMH5nT1a!B#0`；keyPassword = `pqAE3eS0#7jCGIs481,B^+(Ro5@Yaw6r`
- **order**：storePassword = `T%|k59X6m:RH?71PjZd8[tosf32]lLFA`；keyPassword = `(/IxtK0S2*a~X6sCrh8Ewi+kO59.43HU`

### 2.2 已知问题

- 5 份 keystore 全部被 git 跟踪，且口令明文写在 `build.gradle` 里。**用户已确认：均为内部开发库、项目已完结，接受该风险**，无需迁移到 `gradle.properties` 或环境变量。
- `pickup/src/android/app/build.gradle` 的 `applicationId` 笔误已于 2026-12-08 修正为 `com.llsmat.pickup`，提交 `1685540` 已推送到 `origin/master`。
- 已发布 app **不要更换签名密钥**：换密钥会导致用户无法原地升级。新密钥只用于新应用。

---

## 3. 维护流程

### 3.1 生成规则（强制）

**所有证书/密钥生成必须通过 `F:\Certs\scripts` 下的脚本调用，禁止直接执行 `openssl` / `keytool` 原生命令。** 不同类型证书使用不同脚本；脚本清单、参数与示例见 `scripts\README.md`。旧的 19 个 `.bat` 已归档到 `scripts\legacy\`，仅作历史查阅，不要再运行。

### 3.2 生成 mTLS 证书链

```powershell
powershell -ExecutionPolicy Bypass -File F:\Certs\scripts\generate-mtls-cert-chain.ps1 `
  -Name llsmat -OutputDir F:\Certs\llsmat.com -ExportP12 -P12Password '<password>' -Force
```

脚本一次生成 CA、服务端、客户端证书与可选 p12，并自动刷新 `SHA256SUMS.txt`。生成后把有效期、指纹和口令登记到 §1，CA 私钥离线保存。

### 3.3 生成 Android 签名库

```powershell
powershell -ExecutionPolicy Bypass -File F:\Certs\scripts\generate-android-keystore.ps1 `
  -AppName <app> -OutputDir F:\Certs\android `
  -StorePassword '<password>' -KeyPassword '<password>' -Force
```

生成后把路径、alias、口令、证书指纹和有效期登记到 §2；如用于已上架应用，不要替换签名密钥。

### 3.4 常用校验脚本

```powershell
# 重建并校验完整性清单
powershell -ExecutionPolicy Bypass -File F:\Certs\scripts\update-checksums.ps1
powershell -ExecutionPolicy Bypass -File F:\Certs\scripts\verify-checksums.ps1
```

---

## 3.5 Auto Tile（Electron）Windows 代码签名（自签）

项目：`E:\git\llsmat\AutoTile\src\llsmat`（分支 `v1.0`），应用 `apps/auto-tile`，打包目标为 NSIS。按用户确认，采用**自签证书**，不提交 CA。

### 已有材料

| 文件 | 内容 |
|---|---|
| `electron\auto-tile-code-sign.key` | RSA 4096 私钥（未加密，目录本身需保持可信） |
| `electron\auto-tile-code-sign.csr` | CSR，保留备查；自签流程不再需要 |
| `electron\auto-tile-code-sign.crt` | 自签代码签名证书，有效期 2026-12-08 → 2036-12-05 |
| `electron\auto-tile-code-sign.pfx` | 由上面私钥 + 证书合成，供 electron-builder 签名使用 |
| `electron\code_sign_ext.cnf` | 签发扩展：`CA:FALSE`、`digitalSignature`、`codeSigning` |

- 证书主题/签发者：`C=CN, ST=HuBei, L=WuHan, O=LLSMAT, OU=LLSMAT-A01, CN=LLSMAT Auto Tile, emailAddress=xiazhe@llsmat.com`
- 证书 SHA-256 指纹：`03:2B:C0:C4:6F:20:68:44:1E:95:15:B9:2C:F7:0D:11:C8:D5:70:72:A2:7F:BA:BF:C3:CE:55:52:A9:91:C2:F8`
- 扩展（均为 critical）：`Basic Constraints = CA:FALSE`、`Key Usage = Digital Signature`、`Extended Key Usage = Code Signing`
- PFX 口令：`tlQrReZDqQTRlSQiD6LX2YJqTp8HDvra`（同时写在应用的 `.env.signing.local`，该文件被 `*.local` 规则忽略，不入库）
- PFX 算法：PBES2 / PBKDF2 / AES-256-CBC，MAC = SHA-256

### 信任范围（重要）

自签证书**不会被 Windows 公开信任**。内部部署时，需要在目标机器上以管理员权限导入：

```bat
certutil -addstore -f Root F:\Certs\electron\auto-tile-code-sign.crt
certutil -addstore -f TrustedPublisher F:\Certs\electron\auto-tile-code-sign.crt
```

> 这两条命令我没有执行——会修改本机信任存储，需你确认后再在目标机器上运行。未导入的机器安装时会提示发布者未知。

### 验证记录

- 本机已找到 `signtool.exe`（Windows Kits 10 的 x64/x86 版本）。已用 PFX 对临时 EXE 副本做签名冒烟测试：`sign` 成功；`verify /pa` 因自签根未导入而报「根证书不受信任」，符合预期，导入证书后即可通过。
- **工程接入由另一个任务维护**：`apps/auto-tile/electron-builder.ts` 的签名配置已提交（AutoTile `c31ebe5`），`.env.signing.local` 也在应用目录就位。本任务只负责生成并管理证书文件与口令，不改动任何工程配置。

---

## 4. 已确认事项 / 待处理

- 已确认：Android keystore 所在的 5 个仓库均为内部开发库、项目已完结，git 跟踪 + 明文口令的风险由用户接受，不做迁移。
- 已确认：`llsmat.com\fullchain.cer` 只是缓存副本，续期在别处定时处理，本目录不维护。
- 已确认：`pickup` 的 `applicationId` 笔误已修正并推送。
- 已确认：Electron 代码签名使用自签证书，PFX 已生成并接入打包配置。
- 待决策：若要重做 mTLS 客户端证书，是否仍要兼容旧 `PBE-SHA1-3DES` 客户端，决定 p12 导出的算法。
- 待处理：在需要免警告安装的目标机器上导入自签证书到 `Root` / `TrustedPublisher`（命令见 §3.5）。
