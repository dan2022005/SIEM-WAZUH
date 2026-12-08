# SIEM-WAZUH | Security Monitoring & Active Response

### Hệ thống giám sát an ninh tập trung, phát hiện và ứng phó sự cố

![SIEM](https://img.shields.io/badge/SIEM-WAZUH-00A9E5?style=for-the-badge)
![NIDS](https://img.shields.io/badge/NIDS-SURICATA-EF7623?style=for-the-badge)
![Malware Detection](https://img.shields.io/badge/MALWARE_DETECTION-YARA-8B0000?style=for-the-badge)
![FIM](https://img.shields.io/badge/FILE_INTEGRITY-MONITORING-7952B3?style=for-the-badge)
![Linux](https://img.shields.io/badge/OS-LINUX-555555?style=for-the-badge&logo=linux&logoColor=white)
![Response](https://img.shields.io/badge/SECURITY-ACTIVE_RESPONSE-2EA44F?style=for-the-badge)
![Status](https://img.shields.io/badge/STATUS-LAB_PROJECT-2563EB?style=for-the-badge)

> Dự án thực nghiệm Blue Team: triển khai Wazuh SIEM kết hợp Suricata NIDS và YARA để giám sát endpoint Linux, phát hiện mối đe dọa và phản hồi chủ động.

## Mục lục

- [Tổng quan](#1-tổng-quan)
- [Kiến trúc](#2-kiến-trúc)
- [Công nghệ](#3-công-nghệ)
- [Triển khai](#4-triển-khai)
- [Thực nghiệm](#5-thực-nghiệm)
- [Cấu trúc repository](#6-cấu-trúc-repository)
- [Bảo mật và giới hạn](#7-bảo-mật-và-giới-hạn)
- [Tham khảo](#8-tham-khảo)

## 1. Tổng quan

Mục tiêu của lab là xây dựng chu trình thu thập nhật ký, phát hiện, phân tích và ứng phó. Bốn kịch bản được tài liệu gốc ghi nhận gồm FIM, SSH brute-force, dò quét mạng và nhận diện tệp nghi vấn bằng YARA. Dự án độc lập với n8n và AI.

## 2. Kiến trúc

![Mô hình lab gốc](docs/images/1.png)

*Hình 1. Mô hình triển khai thực tế được lưu trong báo cáo gốc.*

```mermaid
flowchart LR
    S[Suricata] -->|EVE JSON| A[Wazuh Agent]
    L[Linux auth logs] --> A
    F[FIM] --> A
    A --> M[Wazuh Manager]
    M -->|Filebeat| I[Wazuh Indexer]
    I --> D[Wazuh Dashboard]
    M -->|Active Response| A
    A --> Y[YARA scan]
    A --> R[Firewall response]
```

## 3. Công nghệ

| Thành phần | Vai trò |
|---|---|
| Wazuh 4.14 | Thu thập, giải mã, đối sánh rule và quản lý cảnh báo |
| Suricata | NIDS và nhật ký EVE JSON |
| YARA 4.5.5 | Quét tệp theo chữ ký |
| Linux / Kali | Môi trường thực nghiệm |
| Active Response | Phản hồi firewall và kích hoạt quét YARA |

SCA, Rootcheck và quản lý lỗ hổng là các khả năng của Wazuh; chưa có thực nghiệm riêng cho chúng trong repo này. Snort, Splunk và Shuffle là hướng tích hợp khác, không được trình bày như thành phần đã triển khai.

## 4. Triển khai

Xem [hướng dẫn triển khai](docs/deployment.md), [kiến trúc chi tiết](docs/architecture.md) và [cấu hình mẫu](configs/wazuh/README.md). Các ví dụ chỉ là từng phần, không phải bộ cài hoàn chỉnh. Kiểm thử cảnh báo trước khi bật phản hồi tự động.

## 5. Thực nghiệm

| Kịch bản | Nguồn phát hiện | Kết quả ghi nhận trong lab |
|---|---|---|
| File Integrity Monitoring | Wazuh syscheck | Cảnh báo thay đổi tệp |
| SSH brute-force | Authentication logs | Cảnh báo, chặn IP tạm thời |
| Network scanning | Suricata EVE JSON | Cảnh báo, chặn IP tạm thời |
| Malware detection | FIM + YARA | Cảnh báo khớp chữ ký |

### 5.1. File Integrity Monitoring

Lab gốc theo dõi thư mục `/root` bằng syscheck. Dashboard ghi nhận thời gian, endpoint, đường dẫn, loại sự kiện và rule. Khi triển khai lại, ưu tiên một thư mục thử nghiệm riêng và tránh lưu nội dung tệp nhạy cảm.

![FIM alert](docs/images/2.png)

*Hình 2. Cảnh báo thay đổi tính toàn vẹn tệp.*

### 5.2. SSH brute-force detection and response

Nhật ký xác thực được đưa về Wazuh để phát hiện đăng nhập thất bại liên tiếp. Báo cáo ghi nhận rule 5763 và phản hồi `firewall-drop` với timeout 180 giây. Cần xác minh rule và khả năng hoàn tác trên endpoint trước khi tái triển khai.

![SSH alert](docs/images/3.png)

*Hình 3. Cảnh báo SSH brute-force.*

![SSH response](docs/images/4.png)

*Hình 4. Nhật ký phản hồi.*

![Firewall verification](docs/images/5.png)

*Hình 5. Kiểm tra chặn IP trên endpoint.*

### 5.3. Network intrusion detection

Suricata chuyển sự kiện EVE JSON tới Wazuh; lab ghi nhận rule 86601, level 3, và phản hồi firewall 180 giây. Decoder và mapping IP nguồn cần được kiểm tra để tránh chặn nhầm máy quản trị.

![Suricata alert](docs/images/6.png)

*Hình 6. Cảnh báo dò quét mạng.*

![Network response](docs/images/7.png)

*Hình 7. Cảnh báo và nhật ký phản hồi.*

![Network firewall verification](docs/images/8.png)

*Hình 8. Kiểm tra firewall trên agent.*

### 5.4. YARA malware detection

Thay đổi tệp kích hoạt FIM, sau đó Wazuh gọi YARA và chuyển kết quả quét về manager. Lab gốc mô tả thử nghiệm mẫu Mirai; khi kiểm thử lại, nên dùng marker vô hại thay vì tải mã độc thật. Khớp chữ ký là bằng chứng cần điều tra, không tự động chứng minh máy đã bị xâm nhập.

![YARA alert](docs/images/9.png)

*Hình 9. Cảnh báo YARA.*

![YARA details](docs/images/10.png)

*Hình 10. Chi tiết sự kiện, đường dẫn và rule.*

Các hình và kết quả là bằng chứng do tác giả công bố, không phải kết quả kiểm thử độc lập mới. Xem [kế hoạch kiểm thử](docs/testing.md) để đo hiệu quả và xác minh rollback.

## 6. Cấu trúc repository

```text
SIEM-WAZUH/
├── configs/
│   ├── wazuh/
│   ├── suricata/
│   └── yara/
├── docs/
│   ├── images/             
│   ├── architecture.md
│   ├── deployment.md
│   └── testing.md
├── scripts/active-response/
├── .gitignore
├── SECURITY.md
└── README.md
```

## 7. Bảo mật và giới hạn

- Chỉ dùng trong môi trường được cấp phép; không phải hệ thống production-ready.
- Kiểm tra TLS, quyền truy cập, nguồn rule, allowlist và rollback trước khi triển khai.
- Chưa có số liệu Precision, Recall, MTTD, MTTR hoặc kiểm thử chịu tải.
- Script thực tế và cấu hình đầy đủ chưa được công bố; các file mẫu không được tuyên bố đã chạy thành công.
- Mã bên thứ ba phải giữ giấy phép gốc, đặc biệt script YARA của Wazuh có thông báo GPLv2. Chưa chọn giấy phép chung cho repo.

Xem [Security Policy](SECURITY.md).

## 8. Tham khảo

- [Wazuh documentation](https://documentation.wazuh.com/current/)
- [Suricata documentation](https://docs.suricata.io/)
- [YARA documentation](https://yara.readthedocs.io/)
- Gupta, R. (2024). *Security Monitoring with Wazuh*. Packt.
- [Nguyen Xuan Cuong – Suricata](https://nxcuong.ued.vn/vi/news/security/phat-hien-xam-nhap-mang-voi-suricata-97.html)
- [VNPT Cyber Immunity – Wazuh](https://sec.vnpt.vn/2023/08/wazuh-nen-tang-bao-mat-ma-nguon-mo/)

## Related project

[Multi-Agent SOAR Wazuh n8n](https://github.com/dan2022005/Multi-Agent-SOAR-Wazuh-n8n) — Security Automation, AI Agents và Incident Response.

---

> **Lưu ý:** Repository này được tạo ra với mục đích học tập và nghiên cứu.
