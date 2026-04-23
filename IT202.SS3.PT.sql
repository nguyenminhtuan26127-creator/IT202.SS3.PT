USE demo_db;

-- 1. Cầu trúc bảng đơn hàng hiện tại
CREATE TABLE ORDERS (
	OrderID INT PRIMARY KEY AUTO_INCREMENT,
	CustomerName VARCHAR(100),
	OrderDate DATETIME,
	TotalAmount DECIMAL(18, 2),
	Status VARCHAR(20), -- 'Completed', 'Canceled', 'Pending'
	-- Giải pháp Soft Delete thường yêu cầu thêm cột này:
	-- Trong MySQL, TINYINT (1) thường được dùng thay cho BIT
	IsDeleted TINYINT(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Dữ liệu thực tế: Hỗn hợp đơn hàng thành công và đon hàng bị hủy
INSERT INTO ORDERS (CustomerName, OrderDate, TotalAmount, Status) VALUES
('Nguyên Văn A', '2023-01-10', 500000, 'Completed' ),
( 'Khách hàng vang lai', '2023-02-15', 1200000, 'Canceled' ), -- "Rác" cần xử lý
('Trần Thị B', '2023-05-20', 300000, 'Canceled' ), -- "Rác" cần xử lý
('Lê Văn C', '2024-01-05', 850000, 'Completed' );

SET SQL_SAFE_UPDATES = 0;
UPDATE ORDERS
SET IsDeleted = 1
WHERE Status = 'Canceled';


-- 3. Vẫn đề truy vần chậm:
-- Mỗi khi tìm đơn hàng "Sống", hệ thống vn phải quét qua đóng đơn "Hủy"
SELECT *
FROM ORDERS
WHERE Status = 'Completed'
  AND IsDeleted = 0;

/*
Phân tích vaf đề xuất:
	Giải pháp 1: Hard Delete (Xóa thật)
		DELETE FROM ORDERS
		WHERE Status = 'Canceled';
	Giải pháp 2: Soft Delete (Xóa mềm)
	Không xóa, chỉ đánh dấu:
		UPDATE ORDERS
		SET IsDeleted = 1
		WHERE Status = 'Canceled';
*/

/*
So sánh và lựa chọn: 
	Hard Delete (xóa thật)
		Ưu điểm:
			Giải phóng dung lượng nhanh, bảng nhẹ hơn nên truy vấn nhanh hơn.
		Nhược điểm:
			Mất dữ liệu vĩnh viễn, không thể khôi phục.
			Không đáp ứng yêu cầu kiểm toán vì không còn lịch sử đơn hàng.
			Rủi ro cao nếu xóa nhầm.
	Soft Delete (xóa mềm)
		Ưu điểm:
			Giữ lại toàn bộ lịch sử dữ liệu → phù hợp kiểm toán.
			Có thể khôi phục lại dữ liệu khi cần.
			An toàn hơn trong hệ thống thực tế.
		Nhược điểm:
			Không giảm dung lượng ổ cứng.
			Query phải thêm điều kiện IsDeleted = 0 nên nếu không tối ưu (index) có thể chậm hơn.
	=> Soft Delete là lựa chọn đúng, vì kế toán vẫn cần dữ liệu để đối soát.
*/

-- Thiết kế & Triển khai: (ngay phía trên)


