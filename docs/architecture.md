# Architecture

The documented lab includes a Linux endpoint, Wazuh central components and a separate test machine. Suricata and YARA are integrated with the monitored endpoint.

Data flow: endpoint logs and Suricata EVE events → agent → manager decoding and rules → Filebeat → indexer → dashboard. FIM changes may trigger YARA scanning through active response. Firewall responses must execute at the intended protected endpoint, not merely wherever the manager runs.

The original report documents Wazuh 4.14 and YARA 4.5.5. Exact OS releases, network topology and package versions should be recorded from the actual lab. Do not publish real credentials or private IP inventories.
