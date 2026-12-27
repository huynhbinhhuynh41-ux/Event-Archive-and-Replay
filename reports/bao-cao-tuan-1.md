# BÁO CÁO CÔNG VIỆC TUẦN 1 (NỘP LẠI)

**ĐỀ TÀI: Event Archive and Replay for Auditing**

+ **Môn học:** Cloud Computing - Đợt 2 - HK1 2026-2027
+ **GVHD:** Huỳnh Xuân Phụng
+ **Thành viên:** 24110167 (trưởng nhóm), 24110223
+ **GitHub:** https://github.com/huynhbinhhuynh41-ux/Event-Archive-and-Replay
+ **Commit:** [3380b0b](https://github.com/huynhbinhhuynh41-ux/Event-Archive-and-Replay/commit/3380b0bd03590738373ff4880246c16ed517072f)
+ **Tài khoản GitHub của từng người:** 24110167 - [TÀI KHOẢN]; 24110223 - [TÀI KHOẢN]

## 1. MỤC TIÊU VÀ KẾT QUẢ
Đề tài xây dựng hệ thống lưu mọi sự kiện nghiệp vụ để kiểm toán và phát lại cho dịch vụ mới. Tuần 1 gồm tìm hiểu dịch vụ, thiết kế kiến trúc, dựng nền tảng và gắn tag. Nhóm đăng ký đề tài trễ nên phần này thực hiện ngày 18/12/2026.

### 1.1. Đã sửa theo nhận xét của Thầy

| Nhận xét | Đã xử lý |
|---|---|
| Không có minh chứng GitHub | Tạo repo công khai, có template, sơ đồ, script, ảnh |
| Số tag không khớp bằng chứng | template.yaml khai Tags cho 9/14 tài nguyên, giải thích ở mục 5.3 |
| Để trống giờ và phân công | Bổ sung ở mục 2 |
| Thiếu ảnh stack, bus, archive, bucket | Bổ sung ở mục 6 |

## 2. PHÂN CÔNG VÀ WORKLOG

| STT | Phụ trách | Ngày | Công việc | Giờ |
|---|---|---|---|---|
| 1 | 24110167 | [NGÀY] | [VIỆC ĐÃ LÀM THẬT] | [GIỜ] |
| 2 | 24110223 | [NGÀY] | [VIỆC ĐÃ LÀM THẬT] | [GIỜ] |

**Tổng:** 24110167 [..] giờ, 24110223 [..] giờ.

## 3. TÌM HIỂU DỊCH VỤ

| Dịch vụ | Vai trò trong đề tài |
|---|---|
| Amazon EventBridge | Bus riêng audit-bus nhận sự kiện; archive lưu lại; replay phát lại theo khoảng thời gian |
| Amazon Data Firehose | Gom sự kiện và ghi vào S3 bằng LabRole, không cần tự viết code ghi file |
| Amazon S3 | Lưu sự kiện dạng JSON lines, chia thư mục theo ngày |
| AWS Glue Data Catalog, Amazon Athena | Khai báo bảng và truy vấn SQL trên dữ liệu S3 để kiểm toán |
| AWS Lambda | Đóng vai dịch vụ mới nhận sự kiện phát lại |
| Amazon CloudWatch Logs | Lưu log của Lambda và Firehose |
| AWS CloudFormation | Khai báo toàn bộ hạ tầng trong một template |

## 4. THIẾT KẾ KIẾN TRÚC
Sơ đồ: docs/architecture.png

### 4.1. Luồng hoạt động
1. Producer gửi sự kiện (OrderCreated, PaymentCaptured) vào audit-bus.
2. Archive audit-archive lưu sự kiện trong 90 ngày.
3. Rule audit-all-events-to-firehose chuyển sự kiện gốc qua Firehose vào S3; Athena truy vấn bảng audit_db.events.
4. Khi cần, StartReplay phát lại một khoảng thời gian; rule audit-replayed-events-to-consumer chuyển sự kiện phát lại tới Lambda audit-replay-consumer.

### 4.2. Quyết định thiết kế

| Quyết định | Lý do |
|---|---|
| Dùng cả archive và S3 | Archive phát lại được nhưng không truy vấn bằng SQL; S3 truy vấn được bằng Athena |
| Hai rule lọc theo replay-name | Sự kiện phát lại không bị ghi trùng vào S3 |
| Chia S3 theo ngày, dùng partition projection | Athena chỉ quét ngày cần xem và không cần chạy crawler |
| Bus riêng thay vì default bus | Tách sự kiện nghiệp vụ khỏi sự kiện của các dịch vụ AWS |
| Không tạo VPC, EC2, EBS | Các dịch vụ đều serverless, không cần đặt trong VPC, không chạm giới hạn của Learner Lab |

### 4.3. Ba trụ cột Well-Architected

+ **Security:** S3 chặn public access và mã hóa SSE-S3; chỉ dùng LabRole.
+ **Reliability:** sự kiện nằm ở cả archive và S3; consumer lỗi thì có thể phát lại.
+ **Cost Optimization:** trả theo mức dùng, log giữ 7 ngày, Athena chỉ quét theo ngày.

## 5. DỰNG NỀN TẢNG
### 5.1. Môi trường

+ AWS Academy Learner Lab, tài khoản 266328100287, Region us-east-1.
+ Mọi dịch vụ dùng LabRole có sẵn, không tạo IAM user/role.

### 5.2. Tài nguyên
Stack event-audit-phase1 tạo 14 tài nguyên từ infra/template.yaml, trong đó phần nền tảng gồm bucket audit-events-266328100287-us-east-1, bus audit-bus và archive audit-archive.

### 5.3. Tag Project và Owner

+ 9/14 tài nguyên khai Tags trong template: bucket, bus, Firehose, 2 rule, 2 log group, Lambda, Athena workgroup.
+ 5/14 không có thuộc tính Tags trong CloudFormation: archive, log stream, Lambda permission, Glue database, Glue table. Nhóm ghi Project/Owner vào Description của archive và Parameters của Glue database, Glue table.
+ Số 10 ở báo cáo trước là số dòng Tagging API trả về: 9 tài nguyên cộng 1 CloudFormation stack. Khi đó template mới khai Tags cho 5 tài nguyên, 4 tài nguyên còn lại nhận tag từ stack.

## 6. DANH MỤC MINH CHỨNG (evidence/)

| Ảnh | Nội dung |
|---|---|
| 01-account-identity.jpg | Tài khoản 266328100287, 18/12/2026 13:33 UTC |
| 02-stack-resources.jpg | 14/14 tài nguyên CREATE_COMPLETE |
| 06-stack.png | [CHỤP MỚI] Stack event-audit-phase1 trên console |
| 07-bus.png | [CHỤP MỚI] Bus audit-bus |
| 08-archive.png | [CHỤP MỚI] Archive audit-archive, lưu 90 ngày |
| 09-bucket.png | [CHỤP MỚI] Bucket với Block Public Access bật |
| 10-tags.png | [CHỤP MỚI] Kết quả scripts/check-tags.sh |

## 7. KHÓ KHĂN VÀ CÁCH XỬ LÝ

+ **Đăng ký trễ:** việc tuần 1 dồn vào ngày 18/12; nhóm dùng CloudFormation để dựng nhanh và lặp lại được.
+ **Số tag không khớp:** đối chiếu template với Tagging API, tách rõ tag khai trong template và tag nhận từ stack.

## 8. SỬ DỤNG AI

+ **AI hỗ trợ (Claude, Anthropic):** thiết kế, sơ đồ, viết template và triển khai bản đầu ngày 18/12; sửa phần tag; soạn báo cáo này theo nhận xét của Thầy.
+ **Nhóm tự thực hiện và kiểm chứng:** [GHI ĐÚNG VIỆC HAI BẠN ĐÃ LÀM]

## 9. KẾ HOẠCH TUẦN 2
Triển khai chức năng chính và kiểm thử từng thành phần.
