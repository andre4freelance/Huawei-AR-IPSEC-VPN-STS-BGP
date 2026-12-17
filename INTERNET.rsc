# INTERNET — MikroTik RouterOS, simulates the internet between the two sites.
# Plain routing between two /31 links, no NAT. Both links are directly
# connected, so no static routes are needed.
/ip address
add address=10.201.0.125/31 interface=ether1 comment="to PA-1 ethernet1/1"
add address=10.205.23.17/31 interface=ether2 comment="to HW-AR-1 GigabitEthernet0/0/0"
