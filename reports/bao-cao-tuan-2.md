# BÁO CÁO TUẦN 2 (NỘP LẠI)
**Đề tài:** Event Archive and Replay for Auditing
**Nhóm:** 24110167 (trưởng nhóm), 24110223
**Repository:** [LINK REPO]

## 1. Phần đã sửa theo nhận xét của Thầy
| Nhận xét | Đã xử lý | Commit (hash) |
|---|---|---|
| Chưa có Git | Đã đẩy template, script, sơ đồ, ảnh | [LINK COMMIT] |
| Thiếu giờ và phân công | Bổ sung ở mục 5 | [LINK COMMIT] |
| Archive 6/10 | Chạy lại, kết quả ở mục 3 | [LINK COMMIT] |
| Dòng "0" ở ảnh 05 | Giải thích ở mục 3, script đếm đã sửa | [LINK COMMIT] |
| Tags chưa đủ | 9/14 có Tags, 5 loại không hỗ trợ, xem README | [LINK COMMIT] |

## 2. Công việc
+ Stack event-audit-phase1: 14/14 tài nguyên CREATE_COMPLETE.
+ Lần chạy 18/12: gửi 10 sự kiện, 0 lỗi; S3 và Athena đủ 10 (5 orders, 5 payments); replay-134027 COMPLETED, Lambda nhận 6.

## 3. Archive 6/10 và dòng "0"
Nguyên nhân 6/10:
+ Sự kiện đến archive có độ trễ. Tài liệu AWS khuyên đợi 10 phút rồi mới replay; script cũ replay sau khoảng 3 phút. 4 sự kiện thiếu là của ORD-4 và ORD-5, tức nhóm gửi sau cùng.
+ EventCount của DescribeArchive có thể trễ tới 24 giờ, nên không dùng làm tiêu chí đạt.
+ Nguồn: https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-archive.html

Dòng "Replayed events received by consumer: 0" ở ảnh 05:
+ Lệnh đếm dùng filter-log-events với length(events) và --output text. AWS CLI in kết quả theo từng trang: trang 1 có 6, trang 2 có 0. Số 6 đè lên chữ "R" ở đầu dòng nên dễ đọc nhầm thành 0. Kết quả đúng là 6.
+ Script mới (scripts/replay.sh) dùng --output json, gộp mọi trang rồi đếm số event id khác nhau.

Kết quả chạy lại:
| Kiểm thử | Kết quả |
|---|---|
| Replay lại khung 18/12 13:37:44-13:37:50 UTC | [N]/10, [PASS/FAIL], ảnh 11 |
| Lần chạy mới, đợi 11 phút: Athena | [N]/10, ảnh 12 |
| Lần chạy mới: replay vào Lambda | [N]/10, [PASS/FAIL], ảnh 12 |

## 4. Minh chứng
+ evidence/02 đến 05: lần chạy 18/12.
+ evidence/11-replay-old-window.png: [CHỤP MỚI]
+ evidence/12-test-full.png: [CHỤP MỚI]

## 5. Phân công và số giờ
| Thành viên | Ngày | Công việc | Giờ | Commit |
|---|---|---|---|---|
| 24110167 | [NGÀY] | [VIỆC ĐÃ LÀM] | [GIỜ THẬT] | [LINK] |
| 24110223 | [NGÀY] | [VIỆC ĐÃ LÀM] | [GIỜ THẬT] | [LINK] |

## 6. Sử dụng AI
+ Claude (Anthropic): viết template, Lambda, script và triển khai ngày 18/12; tìm nguyên nhân 6/10, sửa script và soạn lại báo cáo này.
+ Nhóm tự làm và kiểm chứng: [GHI ĐÚNG VIỆC HAI BẠN ĐÃ LÀM]
