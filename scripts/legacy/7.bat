@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

if exist client.key del /s client.key

%OPENSSL_PATH% genrsa -out client.key 2048
