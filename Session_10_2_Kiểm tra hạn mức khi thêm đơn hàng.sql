-- Bảng Customers
CREATE TABLE Customers (
    customer_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    credit_limit NUMERIC NOT NULL -- Hạn mức mua hàng
);
-- Bảng Orders
CREATE TABLE Orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES Customers(customer_id),
    order_amount NUMERIC NOT NULL -- Giá tiền của đơn hàng
);
INSERT INTO Customers(name, credit_limit) VALUES ('Nguyen Van A', 500);
INSERT INTO Customers(name, credit_limit) VALUES ('Tran Thi B', 1000);
INSERT INTO Customers(name, credit_limit) VALUES ('Le Van C', 200);

-- Viết Function check_credit_limit() để kiểm tra tổng giá trị đơn hàng của khách hàng trước khi
-- insert đơn mới. Nếu vượt hạn mức, raise exception
CREATE OR REPLACE FUNCTION check_credit_limit()
RETURNS TRIGGER AS $$
    DECLARE
        total_amount NUMERIC(10,2);
        v_limit NUMERIC(10,2);
    BEGIN
        SELECT credit_limit INTO v_limit
        FROM Customers
        WHERE customer_id = NEW.customer_id;

        SELECT COALESCE(SUM(order_amount),0) INTO total_amount
        FROM Orders
        WHERE customer_id = NEW.customer_id;
        total_amount := total_amount + NEW.order_amount;
        IF total_amount > v_limit THEN
            RAISE EXCEPTION 'Vượt hạn mức, limit = %, total = %', v_limit, total_amount;
        END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Tạo Trigger trg_check_credit gắn với bảng orders để gọi Function trước khi insert
CREATE OR REPLACE TRIGGER trg_check_credit
    BEFORE INSERT ON Orders
    FOR EACH ROW
    EXECUTE FUNCTION check_credit_limit();

SELECT * FROM Customers;
SELECT * FROM Orders;

INSERT INTO Orders(customer_id, order_amount)
VALUES ('2', '200');
INSERT INTO Orders(customer_id, order_amount)
VALUES ('2', '1200');
INSERT INTO Orders(customer_id, order_amount)
VALUES ('3', '300');