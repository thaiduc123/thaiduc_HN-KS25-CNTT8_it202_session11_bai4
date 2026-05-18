USE RikkeiClinicDB;
/*
đầu vào tham số in: p_patient_id, p_phone
đầu ra tham số out: p_total_due, p_message

1: dùng IF / ELSE
kiểm tra dữ liệu đầu vào theo trường hợp:
	nếu có ID, tìm theo ID
	nếu không có ID, tìm theo phone
	nếu ko có cả 2, báo lỗi
ưu điểm: dễ sửa lỗi, logic rõ ràng, dễ kiểm soát, nhưng khó thực thi    
    
2: dùng WHERE 
viết lệnh truy vấn: WHERE patient_id = p_patient_id OR phone = p_phone
ưu điểm: dễ viết, linh hoạt, nhưng dễ nhầm logic

chọn IF / ELSE
*/
delimiter //
-- tạo procedure
create procedure GetPatientDebt(
    p_patient_id INT,
    p_phone VARCHAR(15),
    p_total_due DECIMAL(18,2),
    p_message text
)
-- logic
begin
	-- kiểm tra: ID và Phone NULL
    if p_patient_id is null AND p_phone is null THEN
        set p_total_due = 0;
        set p_message = 'ko co id va phone';
    else 
		-- Nếu có ID: tìm theo patient_id
        if p_patient_id IS NOT NULL THEN
            select total_due
            into p_total_due
            from Patient_Invoices
            where patient_id = p_patient_id;
        -- không có ID thì tìm theo phone
        else
            select pa.total_due into p_total_due
            from Patient_Invoices pa
            inner join Patients p on pa.patient_id = p.patient_id
            where p.phone = p_phone;
        END IF;
        -- Không tìm thấy
        if p_total_due IS NULL THEN
            set p_total_due = 0;
            set p_message = 'ko co benh nhan';
        else
            set p_message = 'hien thi benh nhan';
        end if;
    end if;
end //
delimiter ;
CALL GetPatientDebt(1,NULL,@total_due,@message);
SELECT @total_due, @message;
CALL GetPatientDebt(NULL,'0901111222',@total_due,@message);
SELECT @total_due, @message;
CALL GetPatientDebt(NULL,NULL,@total_due,@message);
SELECT @total_due, @message;
CALL GetPatientDebt(999,NULL,@total_due,@message);
SELECT @total_due, @message;