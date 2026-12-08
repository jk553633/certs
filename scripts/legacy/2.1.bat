@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

if exist root.csr del /s root.csr

:: 使用 -subj 直接指定证书信息，避免交互式输入
%OPENSSL_PATH% req -new ^
    -subj "/C=CN/ST=HuBei/L=WuHan/O=LLSMAT/OU=LLSMAT-A01/CN=llsmat.com/emailAddress=xiazhe@llsmat.com" ^
    -out root.csr ^
    -key root.key ^
    -batch