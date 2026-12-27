-- Truy vấn kiểm toán trên audit_db.events. Chạy: bash scripts/audit.sh
-- Luôn lọc theo dt để Athena chỉ quét những ngày cần xem.

-- 1. Số sự kiện theo ngày và loại
SELECT dt, source, detail_type, count(*) AS so_su_kien
FROM audit_db.events
WHERE dt >= '2026-12-18'
GROUP BY dt, source, detail_type
ORDER BY dt, source;

-- 2. Lịch sử của một đơn hàng (thay ORD-1 bằng mã cần tra)
SELECT time, source, detail_type, detail
FROM audit_db.events
WHERE dt >= '2026-12-18'
  AND json_extract_scalar(detail, '$.orderId') = 'ORD-1'
ORDER BY time;

-- 3. Số sự kiện trong một khoảng thời gian, để đối chiếu với kết quả replay
SELECT count(*) AS so_su_kien
FROM audit_db.events
WHERE dt = '2026-12-18'
  AND from_iso8601_timestamp(time)
      BETWEEN from_iso8601_timestamp('2026-12-18T13:37:44Z')
          AND from_iso8601_timestamp('2026-12-18T13:37:50Z');

-- 4. Đơn hàng chưa có thanh toán (phát hiện bất thường)
WITH orders AS (
  SELECT json_extract_scalar(detail, '$.orderId') AS order_id, time
  FROM audit_db.events
  WHERE dt >= '2026-12-18' AND detail_type = 'OrderCreated'),
payments AS (
  SELECT DISTINCT json_extract_scalar(detail, '$.orderId') AS order_id
  FROM audit_db.events
  WHERE dt >= '2026-12-18' AND detail_type = 'PaymentCaptured')
SELECT o.order_id, o.time
FROM orders o LEFT JOIN payments p ON o.order_id = p.order_id
WHERE p.order_id IS NULL
ORDER BY o.time;
