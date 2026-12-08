@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

if exist client.pem del /s client.pem

%OPENSSL_PATH% x509 -req -in client.csr -out client.pem -CA ca.pem -CAkey ca.key -CAcreateserial -days 3650
