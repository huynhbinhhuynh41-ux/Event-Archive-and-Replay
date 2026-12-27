# BÁO CÁO CÔNG VIỆC TUẦN 2 (NỘP LẠI)

**ĐỀ TÀI: Event Archive and Replay for Auditing**

+ **Thành viên:** 24110167 (trưởng nhóm), 24110223
+ **GVHD:** Huỳnh Xuân Phụng
+ **GitHub:** https://github.com/huynhbinhhuynh41-ux/Event-Archive-and-Replay
+ **Commit:** [3380b0b](https://github.com/huynhbinhhuynh41-ux/Event-Archive-and-Replay/commit/3380b0bd03590738373ff4880246c16ed517072f)

## 1. MỤC TIÊU VÀ KẾT QUẢ
Tuần 2 triển khai luồng chính trên AWS và kiểm thử từng thành phần: EventBridge, Firehose, S3, Athena, archive, replay và Lambda.

### 1.1. Đã sửa theo nhận xét của Thầy

| Nhận xét | Đã xử lý |
|---|---|
| Không có link repo, commit | Đã đẩy template, test.sh, sơ đồ và 5 ảnh |
| Để trống giờ và phân công | Bổ sung ở mục 2 |
| Archive chỉ đạt 6/10 | Tìm nguyên nhân, sửa script, chạy lại ở mục 4 |
| Dòng "0" ở ảnh 05 chưa rõ lệnh đếm | Giải thích ở mục 4.2, viết lại lệnh đếm trong scripts/replay.sh |
| Tags mới có 5/14 | 9/14 có Tags; 5 loại còn lại CloudFormation không hỗ trợ |

## 2. PHÂN CÔNG VÀ WORKLOG

| STT | Phụ trách | Ngày | Công việc | Kết quả | Giờ |
|---|---|---|---|---|---|
| 1 | 24110167 | [NGÀY] | [VIỆC ĐÃ LÀM THẬT] | [KẾT QUẢ] | [GIỜ] |
| 2 | 24110223 | [NGÀY] | [VIỆC ĐÃ LÀM THẬT] | [KẾT QUẢ] | [GIỜ] |

**Tổng:** 24110167 [..] giờ, 24110223 [..] giờ.

## 3. CÔNG VIỆC TRÊN AWS

+ **Stack:** event-audit-phase1 tạo đủ 14/14 tài nguyên CREATE_COMPLETE (ảnh 02).
+ **Firehose - S3:** ghi theo thư mục ngày, buffer 60 giây, thêm ký tự xuống dòng (AppendDelimiterToRecord) để mỗi sự kiện nằm trên một dòng cho Athena đọc.
+ **Athena:** bảng audit_db.events dùng partition projection theo dt.
+ **Hai rule:** một rule chỉ nhận sự kiện gốc, một rule chỉ nhận sự kiện có replay-name.
+ **Lambda audit-replay-consumer:** nhận sự kiện phát lại và ghi log.

## 4. KẾT QUẢ KIỂM THỬ
### 4.1. Lần chạy 18/12/2026

| Bước | Kết quả | Ảnh |
|---|---|---|
| Gửi 10 sự kiện vào audit-bus | 0 lỗi | 03 |
| Firehose ghi S3 | 1 object, 2,5 KiB | 03 |
| Athena đếm | shop.orders 5, shop.payments 5 | 03 |
| Replay replay-134027, khung 13:37:44-13:37:50 UTC | COMPLETED | 04 |
| Lambda nhận | 6/10 | 04 |

### 4.2. Nguyên nhân và cách sửa
**Archive 6/10**

+ Sự kiện đến archive có độ trễ; AWS khuyên đợi 10 phút rồi mới replay. Script cũ replay sau khoảng 3 phút. 4 sự kiện thiếu thuộc ORD-4 và ORD-5, là nhóm gửi sau cùng.
+ EventCount của DescribeArchive có thể trễ tới 24 giờ, nên nhóm lấy số sự kiện Lambda nhận được làm tiêu chí đạt.
+ Cách sửa: test.sh đợi 11 phút trước khi replay.
+ Nguồn: https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-archive.html

**Dòng "Replayed events received by consumer: 0" ở ảnh 05**

+ Lệnh đếm lấy length(events) của filter-log-events với --output text. AWS CLI in một số cho mỗi trang kết quả: trang đầu 6, trang sau 0. Số 6 nằm đè đầu dòng chữ nên dễ đọc nhầm thành 0.
+ Cách sửa: replay.sh lấy --output json, gộp mọi trang và đếm số event id khác nhau.

### 4.3. Lần chạy lại

| Kiểm thử | Kết quả | Ảnh |
|---|---|---|
| Replay lại khung 18/12 13:37:44-13:37:50 UTC | [N]/10 | 11 |
| Chạy mới test.sh: Athena | [N]/10 | 12 |
| Chạy mới test.sh: replay tới Lambda | [N]/10 | 12 |

## 5. KHÓ KHĂN VÀ CÁCH XỬ LÝ

+ **Replay thiếu sự kiện:** xem mục 4.2.
+ **Đếm log sai cách đọc:** thay lệnh đếm và ghi rõ trong script.
+ [Khó khăn thật khác của nhóm, nếu có]

## 6. DANH MỤC MINH CHỨNG (evidence/)

| Ảnh | Nội dung |
|---|---|
| 02-stack-resources.jpg | 14 tài nguyên CREATE_COMPLETE |
| 03-publish-s3-athena.jpg | Gửi sự kiện, S3, Athena |
| 04-replay-consumer.jpg | Replay và log Lambda |
| 05-archive-tags.jpg | Archive và Tagging API |
| 11-replay-old-window.png | [CHỤP MỚI] Replay lại khung 18/12 |
| 12-test-full.png | [CHỤP MỚI] Kết quả test.sh mới |

## 7. SỬ DỤNG AI

+ **AI hỗ trợ (Claude, Anthropic):** viết template, Lambda, script và triển khai ngày 18/12; tìm nguyên nhân 6/10, sửa script, soạn báo cáo này.
+ **Nhóm tự thực hiện và kiểm chứng:** [GHI ĐÚNG VIỆC HAI BẠN ĐÃ LÀM]

## 8. KẾ HOẠCH TUẦN 3
Producer chạy theo lịch, bảo mật S3, CloudWatch Alarm, SNS, Dashboard, đưa toàn bộ vào CloudFormation.
