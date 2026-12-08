@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

if exist server.csr del /s server.csr

:: 使用 -subj 直接指定证书信息，避免交互式输入
%OPENSSL_PATH% req -new ^
    -subj "/C=CN/ST=HuBei/L=WuHan/O=LLSMAT/OU=LLSMAT-A01/CN=server.llsmat.com/emailAddress=xiazhe@llsmat.com" ^
    -out server.csr ^
    -key server.key ^
    -batch