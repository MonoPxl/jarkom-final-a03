**JARKOM FINAL CHEATSHEET (Bagian A)**



1. **Config Router**

   * **R1
/system identity set name=R1
/ip address
add address=192.171.0.1/24 interface=ether1 comment="LAN RhodesIsland"
add address=192.171.2.193/30 interface=ether2 comment="Link R1-R2"
add address=192.171.2.197/30 interface=ether3 comment="Link R1-R3"
add address=192.171.2.161/27 interface=ether5 comment="Backbone"**
   * **R2
/system identity set name=R2
/ip address
add address=192.171.2.194/30 interface=ether2 comment="Link R1-R2"
add address=192.171.2.201/30 interface=ether3 comment="Link R2-R3"
add address=192.171.1.1/24 interface=ether4 comment="LAN Ursus"
add address=192.171.2.162/27 interface=ether5 comment="Backbone"**
   * **R3
/system identity set name=R3
/ip address
add address=192.171.2.129/27 interface=ether1 comment="LAN Yan"
add address=192.171.2.202/30 interface=ether2 comment="Link R2-R3"
add address=192.171.2.198/30 interface=ether3 comment="Link R1-R3"
add address=192.171.2.1/25 interface=ether4 comment="LAN Laterano"
add address=192.171.2.163/27 interface=ether5 comment="Backbone"**
2. **Check**

   * **From R1
/ping 192.171.2.162
/ping 192.171.2.163**
   * **From R2
/ping 192.171.2.161
/ping 192.171.2.163**
   * **From R3
/ping 192.171.2.161
/ping 192.171.2.162**
3. **DHCP Config**

   * **From R1
/ip pool
add name=pool-rhodes ranges=192.171.0.10-192.171.0.254

/ip dhcp-server network
add address=192.171.0.0/24 gateway=192.171.0.1

/ip dhcp-server
add name=dhcp-rhodes interface=ether1 address-pool=pool-rhodes lease-time=1d disabled=no**
   * **From R2
/ip pool
add name=pool-ursus ranges=192.171.1.10-192.171.1.254

/ip dhcp-server network
add address=192.171.1.0/24 gateway=192.171.1.1

/ip dhcp-server
add name=dhcp-ursus interface=ether4 address-pool=pool-ursus lease-time=1d disabled=no**
   * **From R3
/ip pool
add name=pool-laterano ranges=192.171.2.10-192.171.2.126
add name=pool-yan ranges=192.171.2.140-192.171.2.158

/ip dhcp-server network
add address=192.171.2.0/25 gateway=192.171.2.1
add address=192.171.2.128/27 gateway=192.171.2.129

/ip dhcp-server
add name=dhcp-laterano interface=ether4 address-pool=pool-laterano lease-time=1d disabled=no
add name=dhcp-yan interface=ether1 address-pool=pool-yan lease-time=1d disabled=no**
4. **Check**

   * **/ip pool print (except R2)**
   * **/ip dhcp-server print**
   * **/ip dhcp-server network print**
5. **Static Lease (R3)**

   * **/ip dhcp-server lease**
   * **add address=192.171.2.130 mac-address=0c:12:34:56:78:90 server=dhcp-yan comment="SRV-Yan"**
6. **Check (R3)**

   * **/ip dhcp-server lease print detail**
7. **DHCP Client (all client)**

   * **ip link set eth0 up**
   * **udhcpc -i eth0**
8. **Check (all client)**

   * **ip addr show eth0**
   * **ip route**
9. **Lease check (all router)**

   * **/ip dhcp-server lease print detail**
10. **Dynamic routing (OSPF)**

    * **From R1
/routing ospf instance
add name=ospf-v2 version=2 router-id=192.171.2.161

/routing ospf area
add name=backbone area-id=0.0.0.0 instance=ospf-v2

/routing ospf interface-template
add area=backbone interfaces=ether2,ether3 type=ptp

/routing ospf interface-template
add area=backbone interfaces=ether1,ether5 passive**
    * **From R2
/routing ospf instance
add name=ospf-v2 version=2 router-id=192.171.2.162

/routing ospf area
add name=backbone area-id=0.0.0.0 instance=ospf-v2

/routing ospf interface-template
add area=backbone interfaces=ether2,ether3 type=ptp

/routing ospf interface-template
add area=backbone interfaces=ether4,ether5 passive**
    * **From R3
/routing ospf instance
add name=ospf-v2 version=2 router-id=192.171.2.163

/routing ospf area
add name=backbone area-id=0.0.0.0 instance=ospf-v2

/routing ospf interface-template
add area=backbone interfaces=ether2,ether3 type=ptp

/routing ospf interface-template
add area=backbone interfaces=ether1,ether4,ether5 passive**
11. **Check (all router)**

    * **/routing ospf neighbor print detail**
    * **/ip route print**
12. **Connectivity check**

    * **From RhodesIsland
ping -c 4 192.171.1.254
ping -c 4 192.171.2.126
ping -c 4 192.171.2.130**
    * **From Ursus
ping -c 4 192.171.0.253
ping -c 4 192.171.2.126
ping -c 4 192.171.2.130**
    * **From Laterano
ping -c 4 192.171.0.253
ping -c 4 192.171.1.254
ping -c 4 192.171.2.130**
    * **From SRV-Yan
ping -c 4 192.171.0.253
ping -c 4 192.171.1.254
ping -c 4 192.171.2.126**
13. **NAT (R1)**

    * **/ip dhcp-client**
    * **add interface=ether4 add-default-route=yes use-peer-dns=no disabled=no comment="WAN via NAT1"**
14. **Check**

    * **/ip dhcp-client print detail**
    * **/ip route print where dst-address=0.0.0.0/0**
15. **NAT Masquerade Configuration (R1)**

    * **/ip firewall nat**
    * **add chain=srcnat src-address=192.171.0.0/22 out-interface=ether4 action=masquerade comment="NAT internal networks to NAT1"**
16. **Check**

    * **/ip firewall nat print**
    * **/ip firewall nat print stats (later on)(optional)**
17. **Default Route Distribution (R1)**

    * **/routing ospf instance**
    * **set \[find where name="ospf-v2"] originate-default=if-installed**
18. **Check**

    * **/ip route print (R1)**
    * **/ip route print where dst-address=0.0.0.0/0 (R2 \& R3)**
19. **Check for internet connection**

    * **From all Routers
/ping 1.1.1.1**
    * **From all Clients
ping -c 4 1.1.1.1**
20. **SRV-Yan BIND Installation (GNS)**

    * **(don't forget to add nameserver 8.8.8.8 and nameserver 1.1.1.1 in /etc/resolv.conf)**
    * **apk update**
    * **apk add bind bind-openrc bind-tools**
21. **BIND Configurations**

    * **cat > /etc/bind/named.conf.options <<'EOF'**
    * **options {**
    * &#x20;   **directory "/var/bind";**
    * 
    * &#x20;   **listen-on {**
    * &#x20;       **127.0.0.1;**
    * &#x20;       **192.171.2.130;**
    * &#x20;   **};**
    * 
    * &#x20;   **listen-on-v6 { none; };**
    * 
    * &#x20;   **recursion yes;**
    * 
    * &#x20;   **allow-query {**
    * &#x20;       **localhost;**
    * &#x20;       **192.171.0.0/22;**
    * &#x20;   **};**
    * 
    * &#x20;   **allow-recursion {**
    * &#x20;       **localhost;**
    * &#x20;       **192.171.0.0/22;**
    * &#x20;   **};**
    * 
    * &#x20;   **allow-query-cache {**
    * &#x20;       **localhost;**
    * &#x20;       **192.171.0.0/22;**
    * &#x20;   **};**
    * 
    * &#x20;   **forwarders {**
    * &#x20;       **1.1.1.1;**
    * &#x20;       **8.8.8.8;**
    * &#x20;   **};**
    * 
    * &#x20;   **dnssec-validation auto;**
    * 
    * &#x20;   **allow-transfer { none; };**
    * 
    * &#x20;   **pid-file "/var/run/named/named.pid";**
    * **};**
    * **EOF**

    * **cat > /etc/bind/named.conf.local <<'EOF'**
    * **zone "netics.org" IN {**
    * &#x20;   **type master;**
    * &#x20;   **file "/etc/bind/db.netics.org";**
    * &#x20;   **allow-update { none; };**
    * **};**
    * **EOF**

    * **cat > /etc/bind/db.netics.org <<'EOF'**
    * **$TTL 86400**
    * 
    * **@   IN  SOA ns1.netics.org. hostmaster.netics.org. (**
    * &#x20;       **2026121201**
    * &#x20;       **3600**
    * &#x20;       **1800**
    * &#x20;       **604800**
    * &#x20;       **86400**
    * **)**
    * 
    * **@       IN  NS  ns1.netics.org.**
    * **@       IN  A   192.171.2.130**
    * **ns1     IN  A   192.171.2.130**
    * **www     IN  A   192.171.2.130**
    * **EOF**
22. **Granting permission for files**

    * **chown root:named /etc/bind/named.conf**
    * **chown root:named /etc/bind/named.conf.options**
    * **chown root:named /etc/bind/named.conf.local**
    * **chown root:named /etc/bind/db.netics.org**

    * **chmod 640 /etc/bind/named.conf**
    * **chmod 640 /etc/bind/named.conf.options**
    * **chmod 640 /etc/bind/named.conf.local**
    * **chmod 640 /etc/bind/db.netics.org**
23. **Main named.conf BIND file**

    * **cat > /etc/bind/named.conf <<'EOF'**
    * **include "/etc/bind/named.conf.options";**
    * **include "/etc/bind/named.conf.local";**
    * **EOF**
24. **Granting permission**

    * **chown root:named /etc/bind/named.conf**
    * **chmod 640 /etc/bind/named.conf**
25. **Syntax check**

    * **named-checkconf /etc/bind/named.conf**
    * **named-checkzone netics.org /etc/bind/db.netics.org**
    * **named-checkconf -z /etc/bind/named.conf**
26. **Main BIND working directory**

    * **mkdir -p /var/bind**
    * **mkdir -p /var/run/named**
    * **chown named:named /var/bind**
    * **chown named:named /var/run/named**
27. **Run BIND**

    * **named -g -u named -c /etc/bind/named.conf**
28. **DNS Test (from client)**

    * **dig @192.171.2.130 www.netics.org**
29. **HTTP Server setup (SRV-Yan)**

    * **apk update**
    * **apk add nginx**
30. **index.html setup**

    * **mkdir -p /var/lib/nginx/html**
    * **cat > /var/lib/nginx/html/index.html <<'EOF'**
    * **<!DOCTYPE html>**
    * **<html lang="id">**
    * **<head>**
    * &#x20;   **<meta charset="UTF-8">**
    * &#x20;   **<meta name="viewport" content="width=device-width, initial-scale=1.0">**
    * &#x20;   **<title>www.netics.org</title>**
    * 
    * &#x20;   **<style>**
    * &#x20;       **\* {**
    * &#x20;           **box-sizing: border-box;**
    * &#x20;       **}**
    * 
    * &#x20;       **body {**
    * &#x20;           **margin: 0;**
    * &#x20;           **min-height: 100vh;**
    * &#x20;           **display: flex;**
    * &#x20;           **align-items: center;**
    * &#x20;           **justify-content: center;**
    * &#x20;           **font-family: Arial, sans-serif;**
    * &#x20;           **background: #f1f5f9;**
    * &#x20;           **color: #1e293b;**
    * &#x20;       **}**
    * 
    * &#x20;       **.container {**
    * &#x20;           **max-width: 600px;**
    * &#x20;           **margin: 20px;**
    * &#x20;           **padding: 45px 35px;**
    * &#x20;           **text-align: center;**
    * &#x20;           **background: white;**
    * &#x20;           **border-radius: 12px;**
    * &#x20;           **box-shadow: 0 4px 15px rgba(0, 0, 0, 0.08);**
    * &#x20;       **}**
    * 
    * &#x20;       **h1 {**
    * &#x20;           **margin-bottom: 15px;**
    * &#x20;           **color: #2563eb;**
    * &#x20;           **font-size: 2rem;**
    * &#x20;       **}**
    * 
    * &#x20;       **p {**
    * &#x20;           **color: #64748b;**
    * &#x20;           **line-height: 1.7;**
    * &#x20;       **}**
    * 
    * &#x20;       **.message {**
    * &#x20;           **margin: 25px 0;**
    * &#x20;           **font-size: 1.1rem;**
    * &#x20;           **color: #334155;**
    * &#x20;       **}**
    * 
    * &#x20;       **.footer {**
    * &#x20;           **margin-top: 30px;**
    * &#x20;           **padding-top: 20px;**
    * &#x20;           **border-top: 1px solid #e2e8f0;**
    * &#x20;           **font-size: 0.9rem;**
    * &#x20;       **}**
    * 
    * &#x20;       **.highlight {**
    * &#x20;           **font-weight: bold;**
    * &#x20;           **color: #2563eb;**
    * &#x20;       **}**
    * &#x20;   **</style>**
    * **</head>**
    * 
    * **<body>**
    * &#x20;   **<div class="container">**
    * &#x20;       **<h1>Selamat! 🎉🎉</h1>**
    * 
    * &#x20;       **<p class="message">**
    * &#x20;           **Sudah berhasil menamatkan**
    * &#x20;           **<span class="highlight">Praktikum Jarkom</span>!**
    * &#x20;       **</p>**
    * 
    * &#x20;       **<div class="footer">**
    * &#x20;           **<p>**
    * &#x20;               **Hosted on <span class="highlight">SRV-Yan</span><br>**
    * &#x20;               **<span class="highlight">A03</span>**
    * &#x20;           **</p>**
    * &#x20;       **</div>**
    * &#x20;   **</div>**
    * **</body>**
    * **</html>**
    * **EOF**
31. **Granting permission**

    * **chmod 644 /var/lib/nginx/html/index.html**
32. **NGINX configuration**

    * **cat > /etc/nginx/http.d/netics.org.conf <<'EOF'**
    * **server {**
    * &#x20;   **listen 80;**
    * &#x20;   **server\_name www.netics.org netics.org;**
    * 
    * &#x20;   **root /var/lib/nginx/html;**
    * &#x20;   **index index.html;**
    * 
    * &#x20;   **location / {**
    * &#x20;       **try\_files $uri $uri/ =404;**
    * &#x20;   **}**
    * **}**
    * **EOF**
33. **Verify**

    * **nginx -t**
34. **Run**

    * **nginx**
    * **or nginx -s reload (if already running)**
35. **DNS distribution using DHCP (R1)**

    * **/ip dhcp-server network**
    * **set \[find where address="192.171.0.0/24"] dns-server=192.171.2.130**
36. **DNS distribution using DHCP (R2)**

    * **/ip dhcp-server network**
    * **set \[find where address="192.171.1.0/24"] dns-server=192.171.2.130**
37. **DNS distribution using DHCP (R3)**

    * **/ip dhcp-server network**
    * **set \[find where address="192.171.2.0/25"] dns-server=192.171.2.130**
    * **set \[find where address="192.171.2.128/27"] dns-server=192.171.2.130**
38. **Check (all routers)**

    * **/ip dhcp-server network print detail**
39. **Renew DHCP (all clients)**

    * **ip addr flush dev eth0**
    * **udhcpc -i eth0 -q**
40. **Check (all clients)**

    * **nslookup www.netics.org**
    * **wget -qO- http://www.netics.org/**
41. **Firewall configuration (all routers)**

    * **/ip firewall address-list**
    * **add list=LAN-ROOMS address=192.171.0.0/24 comment="RhodesIsland"**
    * **add list=LAN-ROOMS address=192.171.1.0/24 comment="Ursus"**
    * **add list=LAN-ROOMS address=192.171.2.0/25 comment="Laterano"**
    * **add list=RI-LATERANO address=192.171.0.0/24 comment="RhodesIsland"**
    * **add list=RI-LATERANO address=192.171.2.0/25 comment="Laterano"**

    * **/ip firewall filter**
    * **add chain=forward action=accept connection-state=established,related comment="Established Related"**
    * **add chain=forward action=drop connection-state=invalid comment="Drop Invalid"**
    * **add chain=forward action=accept src-address-list=LAN-ROOMS dst-address=192.171.2.130 protocol=udp dst-port=53 comment="Allow DNS UDP"**
    * **add chain=forward action=accept src-address-list=LAN-ROOMS dst-address=192.171.2.130 protocol=tcp dst-port=53 comment="Allow DNS TCP"**
    * **add chain=forward action=accept src-address-list=LAN-ROOMS dst-address=192.171.2.130 protocol=tcp dst-port=80 comment="Allow HTTP"**
    * **add chain=forward action=accept src-address-list=LAN-ROOMS dst-address=192.171.2.130 protocol=icmp comment="Allow ICMP"**
    * **add chain=forward action=accept src-address=192.171.0.0/24 dst-address=192.171.2.130 protocol=tcp dst-port=22 comment="Allow SSH Rhodes"**
    * **add chain=forward action=drop src-address-list=LAN-ROOMS dst-address=192.171.2.130 comment="Drop Other Services to SRV"**
    * **add chain=forward action=drop src-address=192.171.1.0/24 comment="Drop Ursus Other Destinations"**
    * **add chain=forward action=accept src-address-list=RI-LATERANO dst-address=192.171.1.0/24 comment="Allow RI Laterano to Ursus"**
    * **add chain=forward action=drop log=yes log-prefix="A10-DROP " comment="Final Log and Drop"**



