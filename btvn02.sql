USE RikkeiClinicDB;

DELIMITER //
CREATE PROCEDURE AddInventory(IN p_item_id INT, IN p_quantity INT)
BEGIN
	UPDATE Inventory
    SET stock_quantity = stock_quantity + p_quantity
    WHERE item_id = p_item_id;
END //
DELIMITER ;

CALL AddInventory(10, -2000);

-- Procedure không kiểm tra p_quantity trước khi cộng vào kho, cho phép truyền số âm hoặc số 0 làm stock_quantity xuống âm — tức là mất hàng ảo trong kho, gây sai lệch nghiêm trọng dữ liệu tồn kho.

DROP PROCEDURE IF EXISTS AddInventory;

DELIMITER //
CREATE PROCEDURE AddInventory(IN p_item_id INT, IN p_quantity INT)
BEGIN
    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Số lượng nhập kho phải lớn hơn 0.';

    ELSEIF NOT EXISTS (
        SELECT 1 FROM Inventory WHERE item_id = p_item_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Mã vật tư không tồn tại trong hệ thống.';

    ELSE
        UPDATE Inventory
        SET stock_quantity = stock_quantity + p_quantity
        WHERE item_id = p_item_id;
    END IF;
END //
DELIMITER ;