CREATE TABLE Price_Changes_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    change_type VARCHAR(20),
    difference_amount DECIMAL(10,2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

DROP TRIGGER IF EXISTS trg_LogMedicinePriceChange;

DELIMITER //

CREATE TRIGGER trg_LogMedicinePriceChange
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';
    END IF;

    IF OLD.price <> NEW.price THEN

        IF NEW.price > OLD.price THEN

            INSERT INTO Price_Changes_Log(
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference_amount
            )
            VALUES(
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'TANG GIA',
                NEW.price - OLD.price
            );

        ELSE

            INSERT INTO Price_Changes_Log(
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference_amount
            )
            VALUES(
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'GIAM GIA',
                OLD.price - NEW.price
            );

        END IF;

    END IF;

END //

DELIMITER ;

UPDATE Medicines
SET price = price + 10000
WHERE medicine_id = 1;

UPDATE Medicines
SET price = price - 5000
WHERE medicine_id = 1;

UPDATE Medicines
SET stock_quantity = stock_quantity + 20
WHERE medicine_id = 1;

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;
