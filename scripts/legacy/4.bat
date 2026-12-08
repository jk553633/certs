@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

if exist server.key del /s server.key

%OPENSSL_PATH% genrsa -out server.key 2048
