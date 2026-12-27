# Event Archive and Replay for Auditing

Lưu mọi sự kiện nghiệp vụ trên Amazon EventBridge để kiểm toán và phát lại (replay) cho dịch vụ mới.
Nhóm: 24110167 (trưởng nhóm), 24110223. Môi trường: AWS Academy Learner Lab, us-east-1, chỉ dùng LabRole.

![Kiến trúc](docs/architecture.png)

## Luồng xử lý
1. Producer gửi sự kiện vào bus `audit-bus`.
2. Archive `audit-archive` giữ sự kiện 90 ngày.
3. Rule `audit-all-events-to-firehose` chuyển sự kiện gốc qua Firehose vào S3, truy vấn bằng Athena (`audit_db.events`).
4. Replay phát lại một khoảng thời gian; rule `audit-replayed-events-to-consumer` chỉ nhận sự kiện có `replay-name` và gọi Lambda `audit-replay-consumer`.

## Thư mục
| Thư mục | Nội dung |
|---|---|
| `infra/` | `template.yaml` (CloudFormation, 14 tài nguyên) |
| `scripts/` | `deploy.sh`, `check-tags.sh`, `test.sh`, `replay.sh` |
| `docs/` | Sơ đồ kiến trúc |
| `evidence/` | Ảnh minh chứng |
| `reports/` | Báo cáo tuần |

## Chạy trên CloudShell (us-east-1)
```bash
bash scripts/deploy.sh       # tạo hoặc cập nhật stack
bash scripts/check-tags.sh   # liệt kê tài nguyên có tag
bash scripts/test.sh         # kiểm thử toàn trình, khoảng 13 phút
bash scripts/replay.sh START END SO_SU_KIEN   # phát lại một khoảng thời gian (UTC)
```

## Tag
9/14 tài nguyên có `Tags` (Project, Owner). 5 loại còn lại không có thuộc tính `Tags` trong CloudFormation:
- Archive: ghi Project/Owner trong `Description`.
- Glue Database, Glue Table: ghi Project/Owner trong `Parameters`.
- Log Stream, Lambda Permission: không có chỗ ghi metadata.

Tagging API trả về 10 dòng vì tính thêm chính CloudFormation stack.

## Sử dụng AI
Claude (Anthropic) hỗ trợ viết template, script và triển khai bản đầu ngày 18/12/2026, sau đó sửa tag và script theo nhận xét của GVHD. Chi tiết nằm trong từng báo cáo tuần.
