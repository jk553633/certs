@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

if exist client.p12 del /s client.p12

rem %OPENSSL_PATH% pkcs12 -export -in client.pem -inkey client.key -out client.p12 -passout pass:IU887O549CwNVk6e7mYZos1EL5aunlpD
rem %OPENSSL_PATH% pkcs12 -export -in client.pem -inkey client.key -out client.p12 -passout pass:IU887O549CwNVk6e7mYZos1EL5aunlpD -name "client" -certpbe AES-128-CBC -keypbe AES-128-CBC -macalg sha256
rem %OPENSSL_PATH%  pkcs12 -export -in client.pem -inkey client.key -out client.p12 -passout pass:IU887O549CwNVk6e7mYZos1EL5aunlpD -name "client" -certpbe AES-128-CBC -keypbe AES-128-CBC -macalg sha256 -provider-path "/usr/lib/openssl/ossl-modules" -provider default -legacy
%OPENSSL_PATH% pkcs12 -export -in client.pem -inkey client.key -out client.p12 -passout pass:IU887O549CwNVk6e7mYZos1EL5aunlpD -name "client" -certpbe PBE-SHA1-3DES -keypbe PBE-SHA1-3DES -macalg SHA1         