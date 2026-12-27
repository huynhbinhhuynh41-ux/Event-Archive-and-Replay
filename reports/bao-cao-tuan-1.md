# BÁO CÁO TUẦN 1 (NỘP LẠI)
**Đề tài:** Event Archive and Replay for Auditing
**Nhóm:** 24110167 (trưởng nhóm), 24110223
**Repository:** [LINK REPO]

## 1. Phần đã sửa theo nhận xét của Thầy
| Nhận xét | Đã xử lý | Commit |
|---|---|---|
| Chưa có Git | Repo công khai, commit riêng theo phần việc | [LINK COMMIT] |
| Số tag không khớp (10 và 5/14) | template.yaml khai Tags cho 9/14 tài nguyên, xem mục 3 | [LINK COMMIT] |
| Thiếu giờ và phân công | Bổ sung ở mục 5 | [LINK COMMIT] |
| Thiếu ảnh tài nguyên | Bổ sung ảnh stack, bus, archive, bucket | [LINK COMMIT] |

## 2. Công việc và thiết kế
Dịch vụ đã tìm hiểu:
| Dịch vụ | Vai trò trong đề tài |
|---|---|
| EventBridge (bus, archive, replay) | Nhận sự kiện, lưu 90 ngày, phát lại theo khoảng thời gian |
| Data Firehose | Gom sự kiện và ghi vào S3, dùng LabRole |
| S3 | Lưu sự kiện dạng JSON lines theo ngày |
| Glue Data Catalog, Athena | Khai báo bảng và truy vấn SQL để kiểm toán |
| Lambda | Dịch vụ mới nhận sự kiện phát lại |
| CloudWatch Logs | Log của Lambda và Firehose |

+ Kiến trúc: Producer - EventBridge audit-bus - (1) archive 90 ngày, (2) rule - Firehose - S3 - Athena. Replay - rule có replay-name - Lambda consumer.
+ Ràng buộc: us-east-1, chỉ dùng LabRole, không tạo IAM user/role.
+ Không tạo VPC, EC2, EBS: các dịch vụ trên đều serverless và không cần đặt trong VPC, nên không chạm giới hạn instance, vCPU, EBS của đề.

| Quyết định | Lý do |
|---|---|
| EventBridge Archive | Có sẵn lưu trữ và replay theo khoảng thời gian, không phải tự viết |
| Firehose ghi S3 song song | Archive không truy vấn được bằng SQL; bản S3 dùng để kiểm toán bằng Athena |
| Hai rule lọc theo replay-name | Sự kiện phát lại không bị ghi trùng vào S3 |
| Partition theo ngày | Athena chỉ quét ngày cần xem, giảm chi phí |

Ba trụ cột Well-Architected:
+ Security: S3 chặn public access, mã hóa SSE-S3, chỉ dùng LabRole.
+ Reliability: sự kiện được giữ ở archive và S3, có thể phát lại khi consumer lỗi.
+ Cost Optimization: serverless, trả theo mức dùng; log giữ 7 ngày.

## 3. Tag
+ 9/14 tài nguyên có Tags: bucket, bus, Firehose, 2 rule, 2 log group, Lambda, Athena workgroup.
+ 5/14 không có thuộc tính Tags trong CloudFormation: archive, log stream, Lambda permission, Glue database, Glue table. Archive ghi Project/Owner trong Description; Glue database và table ghi trong Parameters.
+ Con số 10 ở báo cáo trước là số dòng Tagging API trả về: 9 tài nguyên cộng 1 CloudFormation stack. Lúc đó 4 tài nguyên nhận tag từ stack chứ chưa khai trong template.

## 4. Minh chứng
| Ảnh | Chứng minh |
|---|---|
| evidence/01-account-identity.jpg | Tài khoản 266328100287, 18/12/2026 13:33 UTC |
| evidence/02-stack-resources.jpg | 14/14 tài nguyên CREATE_COMPLETE |
| evidence/06-stack.png | [CHỤP MỚI] Stack trên console |
| evidence/07-bus.png | [CHỤP MỚI] Bus audit-bus |
| evidence/08-archive.png | [CHỤP MỚI] Archive audit-archive, 90 ngày |
| evidence/09-bucket.png | [CHỤP MỚI] Bucket, Block Public Access bật |
| evidence/10-tags.png | [CHỤP MỚI] Kết quả check-tags.sh |

## 5. Phân công và số giờ
| Thành viên | Ngày | Công việc | Giờ | Commit |
|---|---|---|---|---|
| 24110167 | [NGÀY] | [VIỆC ĐÃ LÀM] | [GIỜ THẬT] | [LINK] |
| 24110223 | [NGÀY] | [VIỆC ĐÃ LÀM] | [GIỜ THẬT] | [LINK] |

## 6. Sử dụng AI
+ Claude (Anthropic): thiết kế, sơ đồ, template và triển khai bản đầu ngày 18/12; sửa phần tag và soạn lại báo cáo này theo nhận xét của Thầy.
+ Nhóm tự làm và kiểm chứng: [GHI ĐÚNG VIỆC HAI BẠN ĐÃ LÀM]
