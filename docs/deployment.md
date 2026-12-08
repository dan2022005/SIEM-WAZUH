# Deployment notes

Reference setup from the Linux lab; use supported OS and matching component versions. These notes are not a tested installation script.

## Wazuh

Follow the [installation guide](https://documentation.wazuh.com/current/installation-guide/index.html) to install the Indexer, Manager and Dashboard. The documented lab uses the 4.14 installation assistant. Register the Linux agent and verify that it is online. Check collection of authentication logs (`/var/log/auth.log` where applicable).

## Suricata

Configure the monitored interface, HOME_NET and EVE JSON output using the [Suricata documentation](https://docs.suricata.io/). Add the [localfile fragment](../configs/wazuh/suricata-localfile.example.xml) inside the existing agent configuration (`/var/ossec/etc/ossec.conf`). Validate configuration and permissions before restarting services.

## FIM and YARA

Use a dedicated monitored directory rather than the entire root home. Follow the [Wazuh YARA integration guide](https://documentation.wazuh.com/current/proof-of-concept-guide/detect-malware-yara-integration.html) for the scanner, custom rules, decoder and response script. Preserve upstream license notices. Store rules in an administrator-controlled directory. The [example marker rule](../configs/yara/benign-test.example.yar) is provided for harmless testing, not real malware detection.

## Validation

Confirm that authentication, FIM and Suricata alerts reach the dashboard. Check rule IDs and decoded source addresses against raw logs. For firewall response, first validate the protected-address allowlist, execution location and rollback in an isolated lab. The recorded timeout was 180 seconds; do not treat it as a verified rollback result.

Keep components patched, verify TLS using a trusted CA and avoid publishing enrollment keys or installation archives.
