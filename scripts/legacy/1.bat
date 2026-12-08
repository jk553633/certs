@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

if exist root.key del /s root.key

%OPENSSL_PATH% genrsa -out root.key 2048