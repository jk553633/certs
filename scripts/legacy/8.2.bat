@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

%OPENSSL_PATH% req -in client.csr -noout -text