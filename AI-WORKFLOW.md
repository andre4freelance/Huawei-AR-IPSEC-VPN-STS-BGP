# How an AI agent built this lab

All configuration and troubleshooting on HW-AR-1 and PA-1 was done by an AI coding agent (Claude Code) running in a terminal on the lab host. I built the GNS3 topology, set the addresses on the MikroTik internet router and the two PCs, restarted nodes when asked, and approved the design decisions.

This page explains how the agent worked. It is written for engineers who want to try the same approach.

## The setup

| Part | What it is |
|---|---|
| Agent | Claude Code, with shell access on the GNS3 host |
| Second brain | My private `ai-ops` repository: an instruction file for every AI tool, plus a knowledge base of runbooks, past incidents, and lab notes |
| Device access | Telnet to the GNS3 serial consoles, driven by `expect` scripts the agent wrote for this lab |
| Credentials | Kept in the local password store (`pass`). They are not written into this repository |
| Documentation lookup | The local knowledge base first, then vendor documentation, then the live device's own CLI help |

## How the work ran

1. **Read the knowledge base first.** The instruction file requires the agent to search local notes before answering from memory. It found my earlier runbook on running the Huawei AR1000v under GNS3, which covers disk interface, vCPU sizing, and console behaviour.
2. **Asked before choosing.** The agent took the addressing from the topology diagram. It asked me two things it could not infer: the BGP AS design (eBGP, AS 65010 and AS 65020) and the crypto suite (IKEv2, AES-256, SHA-256, DH group 14, PFS).
3. **Checked syntax on the live device.** Vendor guides do not always match the exact software release. Before configuring anything, the agent used each device's `?` help to confirm the command tree on VRP 5.170 and PAN-OS 11.2.5.
4. **Configured in small, saved steps.** Each block was applied and then saved (`save` on Huawei, `commit` on PAN-OS). This was my rule after the lab host lost power once during the work.
5. **Verified with counters.** "SA established" did not count as done. The agent checked per-tunnel encrypt and decrypt counters, BGP state, the routing tables, and pings in both directions.
6. **Wrote the results back.** The findings went into a runbook in the knowledge base, so the next session and other AI tools start from them.

## Troubleshooting by evidence

Both SAs came up but no traffic passed. The agent worked from counters on each side:

- `show vpn flow tunnel-id 1` on PAN-OS showed encrypted packets leaving and `decryption errors` rising on the return path. That pointed at an ESP integrity mismatch rather than routing or policy.
- VRP has a switch for the HMAC-SHA-256 format it uses in ESP. Enabling the RFC-compatible format with `ipsec authentication sha2 compatible enable` stopped the decryption errors, and traffic passed.
- When BGP came up, the tunnel dropped. The routing table showed the Huawei had learned the PA WAN /31 through the tunnel, so the route to the IPsec peer pointed into the tunnel itself. Limiting BGP redistribution to the LAN subnet fixed it.

## What the human still did

- Built the GNS3 topology and chose the device images.
- Addressed the MikroTik internet router and the PCs.
- Restarted nodes from the GNS3 GUI when the agent asked.
- Approved the AS numbers, the crypto suite, and every change that touched a remote repository.
- Took the screenshots in the README.

## Lessons for working this way

- **Give the agent a written memory.** Most of the time saved came from notes it did not have to rediscover: console quirks, image sizing, and earlier VPN interop problems.
- **Make it prove each step.** Require counters and routing tables, not status words like "up" or "established".
- **Keep credentials outside the files it writes.** The agent pulled them from the password store, and the published configuration uses a placeholder.
