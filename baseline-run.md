# Wazuh baseline run — 1 December 2026 UTC

Ubuntu 22.04.5 LTS amd64 • Wazuh agent 4.14.10-1 • Wazuh Cloud • lab endpoint manar-a3-ubuntu (001).

## Reproduce the observations
1. Use the enrolled lab endpoint, or provision the same Ubuntu AMI with a dedicated Systems Manager role. No inbound rules were used. Enroll the agent using the environment's registration credential through a hidden prompt. Keep secrets outside Git.
2. Capture UTC time, `dpkg-query -W openssl libssl3 wazuh-agent`, and `snap list lxd`. Verify the endpoint is Active.
3. In Wazuh Server management → Dev Tools, run `GET /syscollector/001/packages?q=name=openssl&select=name,version,architecture`. Repeat with libssl3 and lxd. Both Debian packages returned 3.0.2-0ubuntu1.30. LXD returned 5.0.11-e42d773 and the endpoint reported snap revision 41283.
4. Pin endpoint 001 in Vulnerability Detection → Inventory. Enter each DQL query below. Retain the endpoint filter, visible output and run time. Feed and image changes can change results.

| Run | Inventory query | Returned hits |
|---|---|---:|
| NEG-01 | `package.name: "openssl" AND vulnerability.id: "CVE-2023-0286"` | 0 |
| NEG-02 | `package.name: "libssl3" AND vulnerability.id: "CVE-2023-0286"` | 0 |
| POS-01 | `package.name: "lxd" AND vulnerability.id: "CVE-2026-9639"` | 1 |
| POS-02 | `package.name: "lxd" AND vulnerability.id: "CVE-2025-54293"` | 1 |

The Canonical notice names libssl3 as the Jammy fixed binary at 3.0.2-0ubuntu1.8. NEG-01 is a related binary-name check. Both completed searches returned no records. The two LXD checks were selected after viewing the inventory to verify retrieval of existing findings. They share one installed snap. Neither provides a blinded detection estimate. These runs were operated with ChatGPT assistance. Student reproduction and independent adjudication remain pending. The separate fixture-results.tsv records offline package checks.

Sources: https://ubuntu.com/security/notices/USN-5844-1 • https://ubuntu.com/security/CVE-2026-9639 • https://ubuntu.com/security/CVE-2025-54293
