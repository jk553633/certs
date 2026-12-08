@echo off
:: 关闭命令回显，使脚本运行时不显示执行的命令本身

:: 设置OpenSSL可执行文件的路径（Git自带的OpenSSL）
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

:: 清理旧证书文件（如果存在）
if exist ca.* del /q ca.*     :: 删除所有CA相关文件
if exist server.* del /q server.*  :: 删除所有服务器证书文件
if exist client.* del /q client.*   :: 删除所有客户端证书文件

:: 1. 生成CA根证书
:: 生成2048位的RSA私钥（CA私钥）
%OPENSSL_PATH% genrsa -out ca.key 2048

:: 创建自签名的CA根证书（有效期10年）
%OPENSSL_PATH% req -new -x509 -days 3650 -key ca.key -out ca.pem ^
  -subj "/C=CN/ST=HuBei/L=WuHan/O=LLSMAT/OU=LLSMAT-A01/CN=llsmat.com/emailAddress=xiazhe@llsmat.com"
  :: -subj参数直接指定证书主题信息，避免交互式输入
  :: C=国家 ST=省 L=市 O=组织 OU=部门 CN=通用名 emailAddress=邮箱

:: 2. 生成服务器证书
:: 生成服务器私钥（2048位RSA）
%OPENSSL_PATH% genrsa -out server.key 2048

:: 创建服务器证书签名请求(CSR)
%OPENSSL_PATH% req -new -key server.key -out server.csr ^
  -subj "/C=CN/ST=HuBei/L=WuHan/O=LLSMAT/OU=LLSMAT-A01/CN=server.llsmat.com/emailAddress=xiazhe@llsmat.com"

:: 用CA根证书签发服务器证书（有效期10年，SHA256签名）
%OPENSSL_PATH% x509 -req -sha256 -CA ca.pem -CAkey ca.key ^
  -CAcreateserial -days 3650 -in server.csr -out server.pem
  :: -CAcreateserial 自动创建序列号文件

:: 3. 生成客户端证书
:: 生成客户端私钥（使用更安全的secp384r1椭圆曲线算法）
%OPENSSL_PATH% ecparam -genkey -name secp384r1 -out client.key

:: 创建客户端证书签名请求(CSR)
%OPENSSL_PATH% req -new -key client.key -out client.csr ^
  -subj "/C=CN/ST=HuBei/L=WuHan/O=LLSMAT/OU=LLSMAT-A01/CN=client.llsmat.com/emailAddress=xiazhe@llsmat.com"

:: 用CA根证书签发客户端证书（有效期10年，SHA256签名）
%OPENSSL_PATH% x509 -req -sha256 -CA ca.pem -CAkey ca.key ^
  -CAcreateserial -days 3650 -in client.csr -out client.pem -extfile <(echo extendedKeyUsage=clientAuth)

pause
:: 暂停脚本执行，方便查看结果（按任意键继续）