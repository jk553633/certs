@echo off
rem #--cert 指定客户端公钥证书的路径
rem #--key 指定客户端私钥文件的路径
rem #-k 使用本参数不校验证书的合法性，因为我们用的是自签名证书
rem #-v 可以使用 -v 来观察具体的SSL握手过程
@echo off
set CURL_PATH="C:\Program Files\Git\mingw64\bin\curl.exe"

%CURL_PATH% --cert client.csr --key client.key https://server.llsmat.com -k -v
REM %CURL_PATH% --cert client.crt --key client.key https://server.llsmat.com -k -v
REM %CURL_PATH% --cert "client.p12" --pass IU887O549CwNVk6e7mYZos1EL5aunlpD https://server.llsmat.com -k -v
REM %CURL_PATH% --cert-type P12 --cert client.p12:IU887O549CwNVk6e7mYZos1EL5aunlpD --key client.p12:IU887O549CwNVk6e7mYZos1EL5aunlpD https://server.llsmat.com -k -v
REM %CURL_PATH% --cert client.pem --key client.pem https://server.llsmat.com -k -v
%CURL_PATH% --cert client.pem --key client.key https://server.llsmat.com -k -v
curl --cert-type P12 --cert client.p12:IU887O549CwNVk6e7mYZos1EL5aunlpD --key client.p12:IU887O549CwNVk6e7mYZos1EL5aunlpD --cacert ca.pem https://server.llsmat.com