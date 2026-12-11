# 2026-12-11 21:02:28 by RouterOS 7.24.6
# system id = Pfd+R4u2zbH
#
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no
set [ find default-name=ether2 ] disable-running-check=no
set [ find default-name=ether3 ] disable-running-check=no
set [ find default-name=ether4 ] disable-running-check=no
set [ find default-name=ether5 ] disable-running-check=no
/ip pool
add name=pool-rhodes ranges=192.171.0.10-192.171.0.254
/ip dhcp-server
add address-pool=pool-rhodes interface=ether1 lease-time=1d name=dhcp-rhodes
/routing ospf instance
add name=ospf-v2 originate-default=if-installed router-id=192.171.2.161
/routing ospf area
add instance=ospf-v2 name=backbone
/ip address
add address=192.171.0.1/24 comment="LAN RhodesIsland" interface=ether1 \
    network=192.171.0.0
add address=192.171.2.193/30 comment="Link R1-R2" interface=ether2 network=\
    192.171.2.192
add address=192.171.2.197/30 comment="Link R1-R3" interface=ether3 network=\
    192.171.2.196
add address=192.171.2.161/27 comment=Backbone interface=ether5 network=\
    192.171.2.160
/ip dhcp-client
add interface=ether1 name=client1
add comment="WAN via NAT1" interface=ether4 name=client2 use-peer-dns=no
/ip dhcp-server network
add address=192.171.0.0/24 dns-server=192.171.2.130 gateway=192.171.0.1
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
/ip firewall nat
add action=masquerade chain=srcnat comment="NAT internal networks to NAT1" \
    out-interface=ether4 src-address=192.171.0.0/22
/routing ospf interface-template
add area=backbone interfaces=ether2,ether3 type=ptp
add area=backbone interfaces=ether1,ether5 passive
/system identity
set name=R1
