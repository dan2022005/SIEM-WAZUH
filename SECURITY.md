# Security Policy

## Scope

This repository is an educational defensive security lab based on Wazuh, Suricata and YARA. It is not a production-ready deployment.

## Vulnerability reporting

Please use GitHub private vulnerability reporting when enabled. If unavailable, request a private contact channel without posting sensitive details in a public issue.

## Deployment precautions

- Use isolated, authorized test environments and supported operating systems.
- Keep Wazuh and dependencies patched; do not permanently disable security updates.
- Restrict management interfaces and verify TLS certificates.
- Never commit passwords, enrollment keys, certificates, raw logs or private network inventories.
- Validate configuration and rule IDs before enabling active response.
- Protect management IPs, verify the firewall execution location, and test rollback.
- Restrict FIM scope and avoid exposing sensitive file contents through change reports.
- Do not download or execute live malware for routine testing; use benign fixtures.
- Preserve third-party copyright and license notices.

## Known limitations

The original lab report contains examples requiring review, including TLS verification bypass, broad file monitoring, a temporary YARA rule directory, and decoder field mapping requiring validation. These are review findings, not independently reproduced vulnerabilities. No production security guarantee is provided.
