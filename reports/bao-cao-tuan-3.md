# BÁO CÁO TIẾN ĐỘ TUẦN 3

**ĐỀ TÀI: Event Archive and Replay for Auditing**

+ **Thành viên:** 24110167 (Tích hợp và kiểm thử), 24110223 (Bảo mật, giám sát và IaC)
+ **GVHD:** Huỳnh Xuân Phụng
+ **GitHub:** https://github.com/huynhbinhhuynh41-ux/Event-Archive-and-Replay
+ **Minh chứng:** evidence/w3/

## 1. MỤC TIÊU VÀ KẾT QUẢ ĐẠT ĐƯỢC
Tuần 3 tích hợp luồng sự kiện chạy tự động, siết bảo mật cho kho dữ liệu kiểm toán, thiết lập giám sát và cảnh báo, và đưa toàn bộ vào CloudFormation.

### 1.1. Các kết quả đã thực hiện
+ Producer Lambda audit-order-producer tự gửi 1 đơn hàng và 1 thanh toán mỗi 5 phút vào audit-bus, thay cho gửi tay bằng CLI
+ Kiểm thử toàn trình bằng scripts/test.sh: gửi 10 sự kiện, Athena [N]/10, replay tới Lambda [N]/10
+ Bộ 4 truy vấn kiểm toán queries/audit.sql, gồm truy vấn tìm đơn hàng chưa thanh toán
+ Bucket chỉ nhận HTTPS, bật versioning, tự xóa kết quả Athena sau 7 ngày và phiên bản cũ sau 30 ngày
+ 3 CloudWatch Alarm (lỗi producer, lỗi consumer, Firehose giao trễ quá 5 phút) gửi email qua SNS
+ Dashboard audit-dashboard theo dõi số sự kiện, độ trễ giao S3, số lần chạy và lỗi Lambda, trạng thái alarm
+ infra/template.yaml tăng từ 14 lên 24 tài nguyên, 17 tài nguyên có Tags

### 1.2. Các nội dung tiếp tục hoàn thiện
+ Kiểm thử tổng thể và tính chi phí cuối vòng ở tuần 4


## 2. PHÂN CÔNG VÀ SỐ GIỜ LÀM VIỆC
### 2.1. Phân công
| Thành viên | Vai trò và nhiệm vụ chính | Số giờ |
|---|---|--------|
| 24110167 | Tích hợp và kiểm thử: producer, test toàn trình, archive/replay, truy vấn Athena | 9,5h   |
| 24110223 | Bảo mật, giám sát, IaC: bucket policy, versioning, alarm, SNS, dashboard, deploy template | 9,5h   |
| **Tổng cộng** | | 19h    |

### 2.2. Nhật ký công việc
| STT | Phụ trách | Nội dung | Giờ   |
|---|---|---|-------|
| 1 | 24110167 | Đọc và giải thích template, sơ đồ | 2h    |
| 2 | 24110167 | Replay lại khung 18/12, tìm nguyên nhân 6/10 | 2h    |
| 3 | 24110167 | Thêm producer theo lịch | 2h    |
| 4 | 24110167 | Chạy test.sh toàn trình | 2h    |
| 5 | 24110167 | Chạy 4 truy vấn kiểm toán | 1,5h  |
| 1 | 24110223 | Đọc và giải thích template, sơ đồ | 2h    |
| 2 | 24110223 | Bucket policy HTTPS, versioning, lifecycle | 2h    |
| 3 | 24110223 | Alarm, SNS, dashboard | 1,5h  |
| 4 | 24110223 | Deploy template, kiểm tra tag | 2h |
| 5 | 24110223 | Gây lỗi thật để thử alarm, nhận email | 2h |

## 3. CHI TIẾT CÔNG VIỆC TRÊN AWS
### 3.1. 24110167 - Tích hợp và kiểm thử
+ **Producer:** rule rate(5 minutes) trên default bus gọi Lambda; Lambda gửi sự kiện vào audit-bus qua biến BUS_NAME. Lịch mặc định DISABLED, chỉ bật khi làm việc để không sinh dữ liệu thừa.
+ **Kiểm thử toàn trình:** mỗi lần chạy có mã riêng trong orderId nên đếm đúng sự kiện của lần đó; đợi 11 phút trước khi replay.
+ **Truy vấn kiểm toán:** đếm theo ngày và loại, lịch sử một đơn hàng, sự kiện trong một khoảng thời gian, đơn chưa thanh toán. Mọi câu đều lọc theo dt.

### 3.2. 24110223 - Bảo mật, giám sát và IaC
+ **Bucket policy DenyInsecureTransport:** từ chối mọi yêu cầu không dùng HTTPS; scripts/check-security.sh gọi thử bằng HTTP và nhận AccessDenied.
+ **Versioning:** ghi đè hoặc xóa nhầm vẫn còn bản cũ trong 30 ngày.
+ **Alarm:** audit-producer-errors, audit-consumer-errors (từ 1 lỗi trong 1 phút), audit-firehose-delivery-delay (DataFreshness trên 300 giây).
+ **Thử alarm:** scripts/test-alarm.sh gọi producer với fail=true để tạo lỗi thật, alarm chuyển ALARM và SNS gửi email.
+ **IaC:** mọi thay đổi nằm trong infra/template.yaml, cập nhật bằng scripts/deploy.sh.

## 4. KIẾN TRÚC, KHÓ KHĂN VÀ CÁCH XỬ LÝ
### 4.1. Luồng vận hành (docs/architecture-w3.png)
+ Lịch 5 phút - Lambda producer - audit-bus - archive và Firehose - S3 - Athena.
+ Replay - rule có replay-name - Lambda consumer.
+ Metric của Lambda và Firehose - CloudWatch Alarm - SNS - Email.

### 4.2. Khó khăn và cách xử lý
+ **Replay thiếu sự kiện (6/10):** archive có độ trễ, đợi 11 phút trước khi replay. Kết quả sau khi sửa: [N]/10.

### 4.3. Chi phí và dọn tài nguyên
+ Sau mỗi buổi: tắt lịch producer, bấm End Lab.
+ Giữ lại stack để tuần 4 kiểm thử tổng thể; hệ thống không có EC2, RDS hay NAT Gateway nên không có máy chủ chạy liên tục.
+ Chi phí Learner Lab hiện tại: [SỐ TIỀN] (ảnh 09)

## 5. SỬ DỤNG AI
+ **AI hỗ trợ (Claude, Anthropic):** viết code producer, script, truy vấn SQL, phần bảo mật và giám sát trong template, sơ đồ, khung báo cáo.
+ **Nhóm tự thực hiện và kiểm chứng:** [GHI ĐÚNG: triển khai trên CloudShell, chạy kiểm thử, xác nhận email SNS, chụp ảnh, phần đã tự sửa...]

## 6. KẾ HOẠCH TUẦN 4
+ Kiểm thử tổng thể toàn hệ thống
+ Tối ưu và báo cáo chi phí cuối vòng
+ Xóa stack và dữ liệu sau khi demo
+ Báo cáo cuối và video demo tối đa 10 phút

## 7. DANH MỤC MINH CHỨNG (evidence/w3/)
| Ảnh | Nội dung | Người làm |
|---|---|---|
| 01-deploy.png | Stack 24 tài nguyên | 24110223 |
| 02-tags.png | Kết quả check-tags.sh | 24110223 |
| 03-security.png | HTTPS được, HTTP bị từ chối | 24110223 |
| 04-alarm.png | Alarm chuyển sang ALARM | 24110223 |
| 05-email.png | Email cảnh báo từ SNS | 24110223 |
| 06-dashboard.png | audit-dashboard có dữ liệu | 24110223 |
| 07-producer.png | Log producer chạy theo lịch | 24110167 |
| 08-athena.png | 4 truy vấn kiểm toán | 24110167 |
| 09-cost.png | Chi phí Learner Lab | 24110167 |

Ảnh test toàn trình dùng chung với tuần 2: evidence/12-test-full.png

## 8. LIÊN KẾT GITHUB
+ Nhóm em cũng đã sửa tuần 1 & 2 theo nhận xét của thầy trong link github rồi ạ.
https://github.com/huynhbinhhuynh41-ux/Event-Archive-and-Replay.git

## 9. TỔNG KẾT
[2-3 câu theo kết quả thật sau khi chạy]
