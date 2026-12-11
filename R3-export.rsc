# 2026-12-11 21:02:53 by RouterOS 7.24.6
# system id = +yF7VH3JVKN
#
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no
set [ find default-name=ether2 ] disable-running-check=no
set [ find default-name=ether3 ] disable-running-check=no
set [ find default-name=ether4 ] disable-running-check=no
set [ find default-name=ether5 ] disable-running-check=no
/ip pool
add name=pool-laterano ranges=192.171.2.10-192.171.2.126
add name=pool-yan ranges=192.171.2.140-192.171.2.158
/ip dhcp-server
add address-pool=pool-laterano interface=ether4 lease-time=1d name=\
    dhcp-laterano
add address-pool=pool-yan interface=ether1 lease-time=1d name=dhcp-yan
/routing ospf instance
add name=ospf-v2 router-id=192.171.2.163
/routing ospf area
add instance=ospf-v2 name=backbone
/ip address
add address=192.171.2.129/27 comment="LAN Yan" interface=ether1 network=\
    192.171.2.128
add address=192.171.2.202/30 comment="Link R2-R3" interface=ether2 network=\
    192.171.2.200
add address=192.171.2.198/30 comment="Link R1-R3" interface=ether3 network=\
    192.171.2.196
add address=192.171.2.1/25 comment="LAN Laterano" interface=ether4 network=\
    192.171.2.0
add address=192.171.2.163/27 comment=Backbone interface=ether5 network=\
    192.171.2.160
/ip dhcp-client
add interface=ether1 name=client1
/ip dhcp-server lease
add address=192.171.2.130 comment=SRV-Yan mac-address=02:42:7B:39:05:00 \
    server=dhcp-yan
/ip dhcp-server network
add address=192.171.2.0/25 dns-server=192.171.2.130 gateway=192.171.2.1
add address=192.171.2.128/27 dns-server=192.171.2.130 gateway=192.171.2.129
/ip firewall address-list
add address=192.171.0.0/24 comment=RhodesIsland list=LAN-ROOMS
add address=192.171.1.0/24 comment=Ursus list=LAN-ROOMS
add address=192.171.2.0/25 comment=Laterano list=LAN-ROOMS
add address=192.171.0.0/24 comment=RhodesIsland list=RI-LATERANO
add address=192.171.2.0/25 comment=Laterano list=RI-LATERANO
/ip firewall filter
add action=accept chain=forward comment="Established Related" \
    connection-state=established,related
add action=drop chain=forward comment="Drop Invalid" connection-state=invalid
add action=accept chain=forward comment="Allow DNS UDP" dst-address=\
    192.171.2.130 dst-port=53 protocol=udp src-address-list=LAN-ROOMS
add action=accept chain=forward comment="Allow DNS TCP" dst-address=\
    192.171.2.130 dst-port=53 protocol=tcp src-address-list=LAN-ROOMS
add action=accept chain=forward comment="Allow HTTP" dst-address=\
    192.171.2.130 dst-port=80 protocol=tcp src-address-list=LAN-ROOMS
add action=accept chain=forward comment="Allow ICMP" dst-address=\
    192.171.2.130 protocol=icmp src-address-list=LAN-ROOMS
add action=accept chain=forward comment="Allow SSH Rhodes" dst-address=\
    192.171.2.130 dst-port=22 protocol=tcp src-address=192.171.0.0/24
add action=drop chain=forward comment="Drop Other Services to SRV" \
    dst-address=192.171.2.130 src-address-list=LAN-ROOMS
add action=drop chain=forward comment="Drop Ursus Other Destinations" \
    src-address=192.171.1.0/24
add action=accept chain=forward comment="Allow RI Laterano to Ursus" \
    dst-address=192.171.1.0/24 src-address-list=RI-LATERANO
add action=drop chain=forward comment="Final Log and Drop" log=yes \
    log-prefix="A10-DROP "
/routing ospf interface-template
add area=backbone interfaces=ether2,ether3 type=ptp
add area=backbone interfaces=ether1,ether4,ether5 passive
/system identity
set name=R3
