# Ghi chú triển khai

Tài liệu tham khảo từ lab Linux; sử dụng hệ điều hành được hỗ trợ và các phiên bản thành phần tương thích. Đây không phải script cài đặt đã kiểm thử.

## Wazuh

Tham khảo [hướng dẫn cài đặt](https://documentation.wazuh.com/current/installation-guide/index.html) để triển khai Indexer, Manager và Dashboard. Tài liệu lab sử dụng trình cài đặt 4.14. Đăng ký Wazuh Agent trên Linux, kiểm tra trạng thái kết nối và thu thập nhật ký xác thực (`/var/log/auth.log` nếu hệ thống sử dụng đường dẫn này).

## Suricata

Cấu hình interface giám sát, HOME_NET và đầu ra EVE JSON theo [tài liệu Suricata](https://docs.suricata.io/). Thêm [đoạn cấu hình localfile](../configs/wazuh/suricata-localfile.example.xml) vào cấu hình Agent hiện có (`/var/ossec/etc/ossec.conf`). Kiểm tra cú pháp và quyền truy cập trước khi khởi động lại dịch vụ.

## FIM và YARA

Sử dụng thư mục giám sát riêng thay vì toàn bộ thư mục home của root. Tham khảo [hướng dẫn tích hợp YARA của Wazuh](https://documentation.wazuh.com/current/proof-of-concept-guide/detect-malware-yara-integration.html) cho trình quét, custom rules, decoder và script phản hồi. Giữ thông báo bản quyền của mã nguồn bên thứ ba. Lưu luật trong thư mục do quản trị viên kiểm soát. [Luật mẫu](../configs/yara/benign-test.example.yar) chỉ phục vụ kiểm thử vô hại, không phát hiện mã độc thực tế.

## Kiểm tra

Xác nhận cảnh báo xác thực, FIM và Suricata xuất hiện trên Dashboard. Đối chiếu rule ID và địa chỉ nguồn với log gốc. Trước khi bật phản hồi firewall, kiểm tra danh sách địa chỉ được bảo vệ, vị trí thực thi và khả năng hoàn tác trong lab cách ly. Timeout 180 giây trong tài liệu không đồng nghĩa với việc hoàn tác đã được kiểm chứng.

Cập nhật bản vá, xác thực TLS bằng CA tin cậy và không công khai khóa đăng ký Agent hoặc gói dữ liệu cài đặt.
