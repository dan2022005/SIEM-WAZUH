# Hướng dẫn triển khai

Đây là hướng dẫn tái triển khai dựa trên lab gốc (Wazuh 4.14, YARA 4.5.5), không phải bộ cài đã kiểm thử. Dùng OS được nhà cung cấp hỗ trợ và tài liệu đúng phiên bản.

## 1. Wazuh central components

Theo [Wazuh installation guide](https://documentation.wazuh.com/current/installation-guide/index.html), cấu hình tên node và địa chỉ của Indexer, Manager và Dashboard; tạo chứng chỉ, cài Indexer, khởi tạo cluster rồi cài Manager và Dashboard. Lab gốc dùng installation assistant 4.14. Không công bố tệp mật khẩu hoặc tar chứa chứng chỉ. Xác minh TLS bằng CA tin cậy, không dùng bỏ qua kiểm tra chứng chỉ làm mặc định.

## 2. Agent

Cài gói `wazuh-agent` theo hướng dẫn chính thức, chỉ định manager, đăng ký và kiểm tra agent online. Kiểm tra phiên bản tương thích; duy trì lịch cập nhật bảo mật. Thu thập nhật ký xác thực thích hợp với hệ điều hành (lab gốc dùng `/var/log/auth.log`).

## 3. Suricata

Cài Suricata, cấu hình HOME_NET và giao diện giám sát đúng mạng lab, bật EVE JSON. Thêm fragment [suricata-localfile.example.xml](../configs/wazuh/suricata-localfile.example.xml) vào cấu hình agent hiện hữu. Kiểm tra quyền đọc log tối thiểu, xác thực cấu hình rồi khởi động lại dịch vụ. Xác minh alert nguồn và trường IP trước khi bật phản hồi.

## 4. FIM và YARA

Cài YARA từ nguồn tin cậy. Dùng thư mục theo dõi riêng, lưu rule ở vị trí chỉ quản trị viên được ghi. Lab gốc có rule 100300/100301 cho thay đổi tệp, 108000/108001 cho sự kiện YARA; đối chiếu ID và decoder với phiên bản thực tế. Script gốc mang thông báo GPLv2; xem [tích hợp YARA chính thức](https://documentation.wazuh.com/current/proof-of-concept-guide/detect-malware-yara-integration.html). Không tải mẫu malware thật để kiểm thử thường quy. Có thể dùng [rule marker vô hại](../configs/yara/benign-test.example.yar).

## 5. Active Response

Lab báo cáo dùng firewall-drop cho 5763 và 86601, thời hạn 180 giây. Xác minh nguồn alert, vị trí thực thi, IP được bảo vệ, trạng thái firewall và hoàn tác. Không chép decoder hoặc rule chưa xác thực vào production. Thử trong mạng cô lập và bật cảnh báo trước khi tự động chặn.

## 6. Xác minh

Kiểm tra agent online, event xuất hiện trên Dashboard, rule khớp đúng, phản hồi thực thi tại endpoint dự kiến và rollback thành công. Xem [testing.md](testing.md). Các bước trên chưa được chạy độc lập trên lab của tác giả.

## Thay đổi so với tài liệu gốc

Thay hướng dẫn bỏ qua TLS và tắt cập nhật bằng khuyến nghị an toàn; sửa tên gói agent; không sao chép script bên thứ ba hoặc lệnh tải malware. Cấu hình đầy đủ cần xuất từ máy lab sau khi loại bỏ thông tin nhạy cảm.
