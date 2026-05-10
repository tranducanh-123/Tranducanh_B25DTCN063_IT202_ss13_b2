USE Session_13;

DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
	-- Lôi logic: Dùng NEW thay vì OLD khiến toàn bộ hệ thống bị "tê liệt"
	IF NEW.status = 'Completed' THEN 
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Lỗi : Không được phép thao tác trên lịch khám này !';
	END IF;
END //

DELIMITER ;

-- Phần A : Phân tích
-- Viết một câu lệnh UPDATE thử chuyển lịch khám có mã appointment_id = 104 từ trạng thái 
-- 'Pending' sang 'Completed' để quan sát lỗi do Trigger gây ra.
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- Giải thích ngắn gọn
/* Phải dùng OLD vì cần kiểm tra trạng thái trước khi UPDATE 
Nếu lịch khám đã là 'Completed' từ lúc đầu thì mới cấm chỉnh sửa 
Còn nếu dùng NEW thì sẽ chặn luôn cả thao tác cập nhật
*/

-- Phần B : Sửa chữa mã nguồn
-- Viết lệnh DROP để xóa Trigger cũ.
DROP TRIGGER IF EXISTS PreventStatusRevert;

-- Viết lệnh CREATE tạo lại Trigger PreventStatusRevert mới.
--  Viết lại Trigger PreventStatusRevert để chặn UPDATE.
DELIMITER //

CREATE TRIGGER PreventStatusRevert

BEFORE UPDATE ON Appointments

FOR EACH ROW

BEGIN 
	 IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Lỗi: Không được phép chỉnh sửa lịch khám đã hoàn thành!';
    END IF;
END //

DELIMITER ;

-- Test 
INSERT INTO Appointments (appointment_id,patient_id,doctor_id,appointment_date,status)
VALUES	(107, 1, 101, '2026-07-20 09:00:00', 'Pending'),
		(108, 2, 102, '2026-07-21 10:00:00', 'Completed');
        
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 107;