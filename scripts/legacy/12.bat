@echo off
set OPENSSL_PATH="C:\Program Files\Git\usr\bin\openssl.exe"

REM %OPENSSL_PATH% pkcs12 -info -in client.p12 -nodes
REM %OPENSSL_PATH% pkcs12 -in client.p12 -clcerts -nokeys | openssl x509 -noout -modulus
REM %OPENSSL_PATH% pkcs12 -in client.p12 -nocerts -nodes | openssl rsa -noout -modulus
REM %OPENSSL_PATH% pkcs12 -info -in client.p12 -nodes | more
REM %OPENSSL_PATH% pkcs12 -in client.p12 -clcerts -nokeys | openssl x509 -text -noout
%OPENSSL_PATH% x509 -in client.crt -noout -text