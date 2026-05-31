-- PHẦN 1: TẠO CSDL VÀ BẢNG

CREATE DATABASE LiveStreamDB;
USE LiveStreamDB;

-- Bảng Creator
CREATE TABLE Creator (
    creator_id VARCHAR(10) PRIMARY KEY,
    creator_name NVARCHAR(50),
    creator_email VARCHAR(50) UNIQUE,
    creator_phone VARCHAR(15),
    creator_platform NVARCHAR(30)
);

-- Bảng Studio
CREATE TABLE Studio (
    studio_id VARCHAR(10) PRIMARY KEY,
    studio_name NVARCHAR(50),
    studio_location NVARCHAR(50),
    hourly_price DECIMAL(10,2),
    studio_status NVARCHAR(20)
);

-- Bảng LiveSession
CREATE TABLE LiveSession (
    session_id INT PRIMARY KEY,
    creator_id VARCHAR(10),
    studio_id VARCHAR(10),
    session_date DATE,
    duration_hours INT,
    FOREIGN KEY (creator_id) REFERENCES Creator(creator_id),
    FOREIGN KEY (studio_id) REFERENCES Studio(studio_id)
);

-- Bảng Payment
CREATE TABLE Payment (
    payment_id INT PRIMARY KEY,
    session_id INT,
    payment_method NVARCHAR(20),
    payment_amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (session_id) REFERENCES LiveSession(session_id)
);

-- 2. CHÈN DỮ LIỆU
INSERT INTO Creator VALUES
('CR01','NguyenVanA','a@live.com','0901111111','Tiktok'),
('CR02','TranThiB','b@live.com','0902222222','Youtube'),
('CR03','LeMinhC','c@live.com','0903333333','Facebook'),
('CR04','PhamThiD','d@live.com','0904444444','Tiktok'),
('CR05','VuHoangE','e@live.com','0905555555','Shopeelive');

INSERT INTO Studio VALUES
('ST01','StudioA','HaNoi',20.00,'Available'),
('ST02','StudioB','HCM',25.00,'Available'),
('ST03','StudioC','Danang',30.00,'Booked'),
('ST04','StudioD','HaNoi',22.00,'Available'),
('ST05','StudioE','CanTho',18.00,'Maintenance');

INSERT INTO LiveSession VALUES
(1,'CR01','ST01','2025-05-01',3),
(2,'CR02','ST02','2025-05-02',4),
(3,'CR03','ST03','2025-05-03',2),
(4,'CR01','ST04','2025-05-04',5),
(5,'CR05','ST02','2025-05-05',1);

INSERT INTO Payment VALUES
(1,1,'Cash',60.00,'2025-05-01'),
(2,2,'CreditCard',100.00,'2025-05-02'),
(3,3,'BankTransfer',60.00,'2025-05-03'),
(4,4,'CreditCard',110.00,'2025-05-04'),
(5,5,'Cash',25.00,'2025-05-05');

-- 3. UPDATE CREATOR CR03
UPDATE Creator
SET creator_platform = 'YouTube'
WHERE creator_id = 'CR03';

-- 4. UPDATE STUDIO ST05
UPDATE Studio
SET studio_status = 'Available',
    hourly_price = hourly_price * 0.9
WHERE studio_id = 'ST05';

-- 5. DELETE PAYMENT CASH < 2025-05-03
DELETE FROM Payment
WHERE payment_method = 'Cash'
  AND payment_date < '2025-05-03';

-- PHẦN 2: TRUY VẤN CƠ BẢN

-- 6. Studio Available và giá > 20
SELECT * FROM Studio
WHERE studio_status = 'Available' AND hourly_price > 20;

-- 7. Creator TikTok
SELECT creator_name, creator_phone
FROM Creator
WHERE creator_platform = 'Tiktok';

-- 8. Studio sắp xếp giảm dần theo giá
SELECT studio_id, studio_name, hourly_price
FROM Studio
ORDER BY hourly_price DESC;

-- 9. 3 payment đầu tiên CreditCard
SELECT * FROM Payment
WHERE payment_method = 'CreditCard'
ORDER BY payment_id
LIMIT 3;

-- 10. Creator bỏ qua 2 bản ghi đầu, lấy 2 tiếp theo
SELECT creator_id, creator_name
FROM Creator
ORDER BY creator_id
LIMIT 2 OFFSET 2;

-- PHẦN 3: TRUY VẤN NÂNG CAO

-- 1. Danh sách livestream + payment
SELECT L.session_id, C.creator_name, S.studio_name, 
       L.duration_hours, P.payment_amount
FROM LiveSession L
JOIN Creator C ON L.creator_id = C.creator_id
JOIN Studio S ON L.studio_id = S.studio_id
JOIN Payment P ON L.session_id = P.session_id;

-- 2. Studio và số lần được sử dụng
SELECT S.studio_id, S.studio_name, COUNT(L.session_id) AS so_lan_su_dung
FROM Studio S
LEFT JOIN LiveSession L ON S.studio_id = L.studio_id
GROUP BY S.studio_id, S.studio_name;

-- 3. Tổng doanh thu theo payment_method
SELECT payment_method, SUM(payment_amount) AS tong_doanh_thu
FROM Payment
GROUP BY payment_method;

-- 4. Số session mỗi creator (>=2)
SELECT C.creator_id, C.creator_name, COUNT(L.session_id) AS so_session
FROM Creator C
JOIN LiveSession L ON C.creator_id = L.creator_id
GROUP BY C.creator_id, C.creator_name
HAVING COUNT(L.session_id) >= 2;

-- 5. Studio có giá cao hơn mức trung bình
SELECT *
FROM Studio
WHERE hourly_price > (SELECT AVG(hourly_price) FROM Studio);

-- 6. Creator đã livestream tại StudioB
SELECT DISTINCT C.creator_name, C.creator_email
FROM Creator C
JOIN LiveSession L ON C.creator_id = L.creator_id
JOIN Studio S ON L.studio_id = S.studio_id
WHERE S.studio_name = 'StudioB';

-- 7. Báo cáo tổng hợp
SELECT L.session_id, C.creator_name, S.studio_name,
       P.payment_method, P.payment_amount
FROM LiveSession L
JOIN Creator C ON L.creator_id = C.creator_id
JOIN Studio S ON L.studio_id = S.studio_id
JOIN Payment P ON L.session_id = P.session_id;
