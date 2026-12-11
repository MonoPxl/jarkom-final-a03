# 2026-12-11 21:02:57 by RouterOS 7.24.6
# system id = Ddm+6gS6ITJ
#
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no
set [ find default-name=ether2 ] disable-running-check=no
set [ find default-name=ether3 ] disable-running-check=no
set [ find default-name=ether4 ] disable-running-check=no
set [ find default-name=ether5 ] disable-running-check=no
/ip pool
add name=pool-ursus ranges=192.171.1.10-192.171.1.254
/ip dhcp-server
add address-pool=pool-ursus interface=ether4 lease-time=1d name=dhcp-ursus
/routing ospf instance
add name=ospf-v2 router-id=192.171.2.162
/routing ospf area
add instance=ospf-v2 name=backbone
/ip address
add address=192.171.2.194/30 comment="Link R1-R2" interface=ether2 network=\
    192.171.2.192
add address=192.171.2.201/30 comment="Link R2-R3" interface=ether3 network=\
    192.171.2.200
add address=192.171.1.1/24 comment="LAN Ursus" interface=ether4 network=\
    192.171.1.0
add address=192.171.2.162/27 comment=Backbone interface=ether5 network=\
    192.171.2.160
/ip dhcp-client
# Interface not active
add interface=ether1 name=client1
/ip dhcp-server network
add address=192.171.1.0/24 dns-server=192.171.2.130 gateway=192.171.1.1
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
add area=backbone interfaces=ether4,ether5 passive
/system identity
set name=R2
