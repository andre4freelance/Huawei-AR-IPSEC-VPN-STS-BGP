# Huawei AR ↔ Palo Alto IPsec VPN (Site-to-Site) with BGP

This repository holds a GNS3 lab of a **route-based IPsec site-to-site VPN** between a **Huawei AR router** and a **Palo Alto VM-Series firewall**. The two sites run **eBGP over the tunnel** to exchange their LAN subnets.

My work includes site-to-site VPNs from cloud to on-prem, and I had not yet met a Huawei router on the on-prem side. I built this lab so the first Huawei peer I meet at a customer is not also the first one I configure.

All device configuration and troubleshooting in this project was done by an AI agent working from my personal knowledge base ("second brain"). I built the GNS3 topology, addressed the internet router and the two PCs, and directed the work. See [AI-WORKFLOW.md](AI-WORKFLOW.md) for how the agent worked.

---

## Topology

![Project topology](images/1-topology.png)

| Device | Interface | Address |
|---|---|---|
| PA-1 | ethernet1/1 (WAN) | 10.201.0.124/31 |
| PA-1 | ethernet1/2 (LAN) | 192.168.101.1/24 |
| PA-1 | tunnel.1 | 10.10.1.1/30 |
| HW-AR-1 | GigabitEthernet0/0/0 (WAN) | 10.205.23.16/31 |
| HW-AR-1 | GigabitEthernet0/0/1 (LAN) | 192.168.201.1/24 |
| HW-AR-1 | Tunnel0/0/0 | 10.10.1.2/30 |
| INTERNET | ether1 / ether2 | 10.201.0.125/31, 10.205.23.17/31 |
| PC1 | e0 | 192.168.101.10/24 |
| PC2 | e0 | 192.168.201.10/24 |

| Parameter | Value |
|---|---|
| IKE | IKEv2, pre-shared key |
| Phase 1 | AES-256, SHA-256, DH group 14 |
| Phase 2 | ESP AES-256, SHA-256, PFS DH group 14 |
| BGP | PA-1 AS 65020 ↔ HW-AR-1 AS 65010, peered on the tunnel addresses |

---

## IKE and IPsec SA

The IKEv2 SA and the IPsec child SA are established on both peers.

![IKE and IPsec SA on HW-AR-1](images/2-hw-ike-ipsec-sa.png)

![IKE and IPsec SA on PA-1](images/3-pa-ike-ipsec-sa.png)

---

## BGP over the tunnel

HW-AR-1 learns the PA-1 LAN `192.168.101.0/24` over eBGP, with Tunnel0/0/0 as the outgoing interface.

![BGP routes on HW-AR-1](images/4-hw-bgp.png)

On PA-1, the peer HW-AR is Established, and the HW-AR-1 LAN `192.168.201.0/24` is installed with next hop 10.10.1.2.

![BGP peer and routes on PA-1](images/5-pa-bgp.png)

---

## Site-to-site connectivity

PC1 and PC2 ping each other. The trace from each side goes through the tunnel addresses: PC1 reaches PC2 via 192.168.101.1 and then 10.10.1.2, and PC2 reaches PC1 via 192.168.201.1 and then 10.10.1.1. The last hop replies with "port unreachable", which is how a VPCS trace normally ends.

![Ping and trace between PC1 and PC2](images/6-ping-and-trace.png)

---

## Encrypted traffic counters

On PA-1, the tunnel counters show packets encrypted and decrypted, with zero authentication and decryption errors.

![PA-1 tunnel counters](images/7-pa-vpn-flow.png)

---

## Interoperability notes

Two settings are needed for Huawei VRP and PAN-OS to work together.

1. **SHA-256 in ESP.** With VRP's default ESP HMAC-SHA-256 setting, PAN-OS could not verify packets from the Huawei. Both SAs show as up, but no traffic passes, and `show vpn flow tunnel-id <id>` on PA-1 shows `decryption errors` climbing. Enabling the RFC-compatible format on the Huawei fixed it:
   ```
   ipsec authentication sha2 compatible enable
   ```
2. **Advertise only the LAN into BGP.** If PA-1 redistributes every connected route, the Huawei learns the PA WAN /31 through the tunnel. The route to the IPsec peer then points into the tunnel itself, and the tunnel drops. The redistribution profile is limited to `192.168.101.0/24`.

PAN-OS also needs an interface management profile with ping enabled before it replies to pings on its own interfaces.

---

## Configuration files

| File | Device |
|---|---|
| [HW-AR-1.cfg](HW-AR-1.cfg) | Huawei AR1000v |
| [PA-1.set](PA-1.set) | Palo Alto VM-Series (set format) |
| [INTERNET.rsc](INTERNET.rsc) | MikroTik internet simulator |

The pre-shared key is replaced with `<PSK>` in both files. Use the same value on both peers.

---

## Devices

- **HW-AR-1**: Huawei AR1000v, VRP 5.170 (V300R019C00SPC300)
- **PA-1**: Palo Alto VM-Series, PAN-OS 11.2.5
- **INTERNET**: MikroTik RouterOS
- **PC1, PC2**: GNS3 VPCS

---

## Links

Origin:
<https://github.com/andre4freelance/Huawei-AR-IPSEC-VPN-STS-BGP>

LinkedIn post:
<!-- add the post URL after publishing -->
