@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

%OPENSSL_PATH% x509 -in client.pem -noout -text