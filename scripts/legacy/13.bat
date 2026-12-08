@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

%OPENSSL_PATH% pkcs12 -in client.p12 -out client.pem -nodes
