%OPENSSL_PATH% s_server -accept 8090 -key server.key -cert server.pem -CAfile ca.pem -Verify 6
%OPENSSL_PATH% s_client -connect localhost:8090 -key client.key -cert client.pem -CAfile ca.pem -showcerts

%OPENSSL_PATH% s_server -accept 8090 -key server.key -cert server.crt -CAfile root.crt -Verify 1
%OPENSSL_PATH% s_client -connect localhost:8090 -key client.key -cert client.crt -CAfile root.crt -showcerts

%OPENSSL_PATH% s_client -connect 47.97.157.195:443 -key client.key -cert client.pem -CAfile ca.pem -showcerts

%OPENSSL_PATH% pkcs12 -export -in client.pem -inkey client.key -out client.p12
%OPENSSL_PATH%  pkcs12 -in client.p12 -info -noout -passout pass:IU887O549CwNVk6e7mYZos1EL5aunlpD
IU887O549CwNVk6e7mYZos1EL5aunlpD


%OPENSSL_PATH% s_client -connect 47.97.157.195:8443 -key client.key -cert client.pem -CAfile ca.pem -showcerts
%OPENSSL_PATH% s_client -connect server.llsmat.com:8443 -key client.key -cert client.pem -CAfile ca.pem -showcerts

%OPENSSL_PATH% x509 -req -in server.csr -out server.cer -CA ca.pem -CAkey ca.key -CAcreateserial -days 3650
