# SIEM-WAZUH

![Wazuh](https://img.shields.io/badge/SIEM-Wazuh-00A9E5?style=for-the-badge)
![Suricata](https://img.shields.io/badge/NIDS-Suricata-EF7623?style=for-the-badge)
![YARA](https://img.shields.io/badge/YARA-Quet_tep-8B0000?style=for-the-badge)
![Linux](https://img.shields.io/badge/He_dieu_hanh-Linux-555555?style=for-the-badge&logo=linux&logoColor=white)

Mô hình giám sát an ninh tập trung trên Linux sử dụng Wazuh, Suricata và YARA. Dự án thực hành thu thập nhật ký, phát hiện sự kiện bất thường và kiểm tra phản hồi chủ động (Active Response) trong môi trường lab.

## Kiến trúc hệ thống

![Mô hình lab](docs/images/1.png)

```mermaid
flowchart LR
    S[Suricata EVE JSON] --> A[Wazuh Agent]
    L[Nhật ký xác thực Linux] --> A
    F[Giám sát tính toàn vẹn tệp] --> A
    A --> M[Wazuh Manager]
    M -->|Filebeat| I[Wazuh Indexer]
    I --> D[Wazuh Dashboard]
    M -->|Active Response| A
    A --> Y[Quét YARA]
    A --> R[Chặn IP bằng tường lửa]
```

## Môi trường triển khai

- Wazuh Central Components và máy Linux cài Wazuh Agent.
- Suricata giám sát lưu lượng mạng, YARA quét tệp theo chữ ký.
- Tài liệu lab sử dụng trình cài đặt Wazuh 4.14 và YARA 4.5.5.

Xem [hướng dẫn triển khai](docs/deployment.md) để biết các đường dẫn cấu hình và tài liệu cài đặt.

## Kết quả thực nghiệm

| Kịch bản | Nguồn phát hiện | Kết quả ghi nhận |
| --- | --- | --- |
| Thay đổi tệp | Wazuh FIM | Cảnh báo thay đổi tệp |
| SSH Brute Force | Nhật ký xác thực | Cảnh báo và phản hồi firewall |
| Dò quét mạng | Suricata | Cảnh báo mạng và phản hồi firewall |
| Tệp nghi vấn | FIM + YARA | Cảnh báo khớp chữ ký |

### 1. Giám sát tính toàn vẹn tệp (FIM)

Wazuh ghi nhận thay đổi tệp, đường dẫn và thông tin sự kiện trên Dashboard.

![Cảnh báo FIM](docs/images/2.png)

### 2. SSH Brute Force

Trong kịch bản thử nghiệm, Wazuh ghi nhận các lần xác thực SSH thất bại và cảnh báo theo luật `5763`. Cấu hình phản hồi trong lab sử dụng `firewall-drop` với thời hạn 180 giây.

![Cảnh báo SSH](docs/images/3.png)

<details>
<summary>Nhật ký và kết quả kiểm tra firewall</summary>

![Nhật ký phản hồi](docs/images/4.png)

![Kiểm tra firewall](docs/images/5.png)

</details>

### 3. Phát hiện xâm nhập mạng

Wazuh Agent thu thập sự kiện EVE JSON của Suricata. Kịch bản dò quét trong tài liệu sử dụng luật `86601` và cấu hình phản hồi firewall 180 giây.

![Cảnh báo Suricata](docs/images/6.png)

<details>
<summary>Kết quả phản hồi</summary>

![Phản hồi mạng](docs/images/7.png)

![Kiểm tra firewall](docs/images/8.png)

</details>

### 4. Tích hợp YARA

Sự kiện thay đổi tệp kích hoạt quét YARA qua Active Response. Kết quả khớp luật được gửi về Wazuh để điều tra.

![Cảnh báo YARA](docs/images/9.png)

<details>
<summary>Chi tiết sự kiện</summary>

![Sự kiện YARA](docs/images/10.png)

</details>

## Cấu trúc thư mục

```text
SIEM-WAZUH/
├── configs/
│   ├── wazuh/
│   │   ├── endpoint-monitoring.example.xml
│   │   └── suricata-localfile.example.xml
│   └── yara/
│       └── benign-test.example.yar
├── docs/
│   ├── images/
│   └── deployment.md
├── README.md
└── SECURITY.md
```

## Cấu hình tham khảo

- [endpoint-monitoring.example.xml](configs/wazuh/endpoint-monitoring.example.xml): thu thập nhật ký xác thực và giám sát thư mục thử.
- [suricata-localfile.example.xml](configs/wazuh/suricata-localfile.example.xml): thu thập nhật ký EVE JSON.
- [benign-test.example.yar](configs/yara/benign-test.example.yar): luật kiểm thử vô hại cho luồng quét tệp.

Đây là cấu hình mẫu, không phải bản xuất đầy đủ từ lab. Cần kiểm tra trước khi sử dụng. Kho mã chưa chứa toàn bộ script và cấu hình thực tế.

## Giới hạn

Kết quả được ghi nhận trong môi trường lab. Chưa đo có hệ thống độ chính xác phát hiện, thông lượng và khả năng hoàn tác phản hồi. Việc khớp luật YARA không tự nó chứng minh máy đã bị xâm nhập. Xem [lưu ý bảo mật](SECURITY.md) trước khi bật phản hồi tự động.

## Dự án liên quan

- [Logs Analysis with SIEM Wazuh](https://github.com/dan2022005/Logs-Analysis-with-SIEM-Wazuh) — phân tích và điều tra cảnh báo.
- [Multi-Agent SOAR Wazuh n8n](https://github.com/dan2022005/Multi-Agent-SOAR-Wazuh-n8n) — tự động hóa ứng phó sự cố.
