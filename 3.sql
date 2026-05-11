USE RikkeiClinicDB;

/*
	Tạo ra 1 thủ tục, trong đó truyền vào 3 tham số. Mã bệnh nhân, mã thuốc và số lượng lấy
    Đầu ra cần thông báo thất bại và hoàn về thời điểm chưa thay đổi khi xảy ra lỗi nhập qua số lượng thuốc trong kho.
    Thông báo thành công khi tất cả các hoạt động đã được xảy ra thành công.
*/

DELIMITER //
CREATE PROCEDURE take_medicine( in id_patient INT, in id_medicine INT, in quantity INT)
BEGIN
	declare stock_medicine int ;
    declare price_medicine decimal(10,2);
	
    select stock, price
    into stock_medicine, price_medicine
    from Medicines
    where medicine_id = id_medicine;
    
    start transaction;
    if stock_medicine < quantity then
        signal sqlstate '45000'
			set message_text = 'Lỗi: Số lượng tồn kho không đủ';
	else
		update Medicines set stock = stock - quantity where medicine_id = id_medicine;
		update Patient_Invoices set total_due = total_due + quantity*price_medicine where medicine_id = id_medicine;
		commit;
        select 'Đã cấp phát thành công';
	end if;
END //
DELIMITER ;

CALL take_medicine(1,1,10);

CALL take_medicine(1,2,10);
