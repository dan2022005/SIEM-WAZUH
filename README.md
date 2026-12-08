# SIEM-WAZUH

![Wazuh](https://img.shields.io/badge/SIEM-Wazuh-00A9E5?style=for-the-badge)
![Suricata](https://img.shields.io/badge/NIDS-Suricata-EF7623?style=for-the-badge)
![YARA](https://img.shields.io/badge/Malware_detection-YARA-8B0000?style=for-the-badge)
![Linux](https://img.shields.io/badge/OS-Linux-555555?style=for-the-badge&logo=linux&logoColor=white)

A Blue Team lab integrating Wazuh, Suricata and YARA for Linux endpoint monitoring, network intrusion detection and active response.

The project focuses on deploying the monitoring stack and verifying its detection and response capabilities in a controlled lab.

## Architecture

![Lab topology](docs/images/1.png)

```mermaid
flowchart LR
    S[Suricata EVE JSON] --> A[Wazuh Agent]
    L[Linux authentication logs] --> A
    F[File integrity monitoring] --> A
    A --> M[Wazuh Manager]
    M -->|Filebeat| I[Wazuh Indexer]
    I --> D[Wazuh Dashboard]
    M -->|Active Response| A
    A --> Y[YARA scan]
    A --> R[Firewall drop]
```

## Lab setup

- Wazuh central components and Linux endpoint with Wazuh Agent.
- Suricata for network alerts and YARA for file scanning.
- Wazuh installation assistant 4.14 and YARA 4.5.5 in the documented setup.

See [deployment notes](docs/deployment.md) for configuration paths and setup references.

## Lab results

| Use case | Detection source | Observed result |
| --- | --- | --- |
| File integrity | Wazuh FIM | File change alert |
| SSH brute force | Authentication logs | Alert and firewall response |
| Network scanning | Suricata | Network alert and firewall response |
| Suspicious file | FIM + YARA | Signature match alert |

### File integrity monitoring

Wazuh monitors file changes and reports the affected path and event details on the dashboard.

![File integrity alert](docs/images/2.png)

### SSH brute force

Authentication failures trigger rule `5763`. The lab uses `firewall-drop` with a configured timeout of 180 seconds.

![SSH alert](docs/images/3.png)

<details>
<summary>Response evidence</summary>

![Response log](docs/images/4.png)

![Firewall verification](docs/images/5.png)

</details>

### Network intrusion detection

Suricata forwards EVE JSON events through the Wazuh Agent. The documented scan test uses rule `86601` and a configured firewall response of 180 seconds.

![Suricata alert](docs/images/6.png)

<details>
<summary>Response evidence</summary>

![Network response](docs/images/7.png)

![Firewall verification](docs/images/8.png)

</details>

### YARA integration

File changes trigger a YARA scan through Active Response. Matching rules are reported to Wazuh for investigation.

![YARA alert](docs/images/9.png)

<details>
<summary>Alert details</summary>

![YARA event](docs/images/10.png)

</details>

## Configuration

- [`suricata-localfile.example.xml`](configs/wazuh/suricata-localfile.example.xml): EVE JSON collection fragment.
- [`benign-test.example.yar`](configs/yara/benign-test.example.yar): harmless example rule for testing a scan pipeline.

These are reference configurations, not a complete export from the deployed lab. Validate them before use. Full deployed scripts and configuration exports are not included.

## Limitations

The results are from a controlled lab. Detection accuracy, throughput and response rollback have not been systematically benchmarked. A YARA match alone does not establish host compromise. See [security notes](SECURITY.md) before enabling automated actions.

## Related projects

- [Logs Analysis with SIEM Wazuh](https://github.com/dan2022005/Logs-Analysis-with-SIEM-Wazuh) — alert investigation.
- [Multi-Agent SOAR Wazuh n8n](https://github.com/dan2022005/Multi-Agent-SOAR-Wazuh-n8n) — security automation.
