USE `rikkeiclinicdb`;

DELIMITER //
CREATE PROCEDURE ProcessUpdateMoney(
	IN `p_patient_id` 	INT,
    IN `p_Product_id`	INT,
    IN `p_Quantity`		INT,
    OUT`p_Message`		VARCHAR(255)
)
BEGIN
	DECLARE `p_Stock` 	INT;
    DECLARE `p_Price`	DECIMAL(18, 2);
    DECLARE `p_Balance`	DECIMAL(18, 2);
    DECLARE `p_Status`	VARCHAR(100);
    DECLARE `p_Total_Cost`	DECIMAL(18, 2);
    
START TRANSACTION;
	SELECT `price`, `stock`
    INTO `p_Price`,`p_Stock`
    FROM `products`
    WHERE `product_id` = `p_Product_id`;
    
    SELECT `balance`, `status`
    INTO `p_Balance`, `p_Status`
    FROM `wallets`
    WHERE `patient_id` = `p_patient_id`;
    
	IF `p_Stock` IS NULL THEN
		SET `p_Message` = 'Thất bại, Sản phẩm không tồn tại';
		ROLLBACK;
	ELSEIF `p_Balance` IS NULL THEN 
		SET `p_Message` = 'Thất bại, Bệnh nhân mất ví';
		ROLLBACK;
	ELSEIF `p_Stock` < `p_Quantity` THEN
		SET `p_Message` = 'Thất bại, Kho không đủ sản phẩm';
		ROLLBACK;
	ELSEIF `p_Status` = 'Inactive'  THEN 
		SET `p_Message` = 'Thất bại, Ví mất nguồn';
		ROLLBACK;
	ELSE
		SET `p_Total_Cost` = `p_Price` * `p_Quantity`;
        IF `p_Balance` < `p_Total_Cost` THEN
			SET `p_Message` = 'Thất bại, Ví BẠN KHÔNG ĐỦ TIỀN';
			ROLLBACK;
		ELSE
			UPDATE `products`
            SET `stock` = `stock` - `p_Quantity`
            WHERE `product_id` = `p_Product_id`;
            
            UPDATE `wallets`
            SET `balance` = `balance` - `p_Total_Cost`
            WHERE `patient_id` = `p_patient_id`;
            
            SET `p_Message` = 'Thành công: Làm được xử lý đơn hàng';
            
            COMMIT;
		END IF;
	END IF;
END //
DELIMITER ;

CALL ProcessUpdateMoney(3, 2, 1, @Msg);
SELECT @Msg;