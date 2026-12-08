@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

if exist root.crt del /s root.crt

%OPENSSL_PATH% x509 -req -in root.csr -out root.crt -signkey root.key -CAcreateserial -days 3650