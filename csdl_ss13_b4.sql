USE RikkeiClinicDB;

DELIMITER //
-- TRIGGER 1: Kiểm soát khi thêm lịch mới
CREATE TRIGGER check_booking_insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM Appointments
        WHERE doctor_id = NEW.doctor_id 
          AND appointment_date = NEW.appointment_date
          AND status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //

-- TRIGGER 2: Kiểm soát khi dời lịch hoặc cập nhật
CREATE TRIGGER check_booking_update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Chỉ kiểm tra nếu bác sĩ hoặc thời gian bị thay đổi
    IF NEW.doctor_id <> OLD.doctor_id OR NEW.appointment_date <> OLD.appointment_date THEN
        IF EXISTS (
            SELECT 1 FROM Appointments
            WHERE doctor_id = NEW.doctor_id 
              AND appointment_date = NEW.appointment_date
              AND status <> 'Cancelled'
              AND appointment_id <> NEW.appointment_id
        ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
        END IF;
    END IF;
END //
DELIMITER ;

-- Thành công: Bác sĩ 102 chưa có lịch vào giờ này
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) 
VALUES (200, 3, 102, '2026-06-10 08:30:00', 'Pending');

-- Thất bại: Trùng với lịch của bác sĩ 101
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) 
VALUES (201, 2, 101, '2026-06-10 08:30:00', 'Pending');

select * from Appointments

