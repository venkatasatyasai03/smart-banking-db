create database bank;
use bank;
-- person information table
create table accounts (
acc_no int auto_increment primary key,
name varchar(20) not null,
sex char(4),
balance decimal(10,2) default(0.00),
credit_score int,
atm_usage_count int default 0,
created_at timestamp default current_timestamp );


-- details about transaction

create table transactions (
 trans_id int auto_increment primary key,
 acc_no int,
 trans_type enum('deposit','withdraw') not null,
 amount decimal(10,2) not null,
 mode enum('online','atm') default 'online',
 trans_date timestamp default current_timestamp,
 FOREIGN KEY (acc_no) REFERENCES accounts(acc_no) );
 
 -- details of customers 
  insert into accounts (name,balance,sex) values
  ('satya',1000,'m'),
  ('karthikaya',1500,'m'),
  ('chaitanya',2000,'m'),
  ('sai','2500','m'),
  ('sandya',1500,'f');
  
  
DELIMITER $$

CREATE TRIGGER update_credit_score
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    DECLARE charge DECIMAL(10,2) DEFAULT 0;

    -- Deposit Logic
    IF NEW.trans_type = 'DEPOSIT' THEN
        UPDATE accounts
        SET 
            balance = balance + NEW.amount,
            credit_score = IFNULL(credit_score, 600) + (NEW.amount / 1000)
        WHERE acc_no = NEW.acc_no;

    -- Withdraw Logic
    ELSEIF NEW.trans_type = 'WITHDRAW' THEN
        UPDATE accounts
        SET 
            balance = balance - NEW.amount,
            credit_score = IFNULL(credit_score, 600) - (NEW.amount / 2000)
        WHERE acc_no = NEW.acc_no;

        -- ATM Usage Logic
        IF NEW.mode = 'ATM' THEN
            UPDATE accounts
            SET atm_usage_count = atm_usage_count + 1
            WHERE acc_no = NEW.acc_no;

            IF (SELECT atm_usage_count FROM accounts WHERE acc_no = NEW.acc_no) > 3 THEN
                SET charge = 10.00;
                UPDATE accounts
                SET balance = balance - charge
                WHERE acc_no = NEW.acc_no;

                INSERT INTO transactions (acc_no, trans_type, amount, mode)
                VALUES (NEW.acc_no, 'WITHDRAW', charge, 'ATM');
            END IF;
        END IF;
    END IF;
END$$

DELIMITER ;


--  Create Event to Reset ATM Usage Monthly
SET GLOBAL event_scheduler = ON;

CREATE EVENT reset_atm_usage_monthly
ON SCHEDULE EVERY 1 MONTH
DO
  UPDATE accounts SET atm_usage_count = 0;
  
  INSERT INTO transactions (acc_no, trans_type, amount, mode) VALUES (1, 'DEPOSIT', 500, 'ONLINE');
  
  -- Withdraw ₹100 x 4 from ATM (to test charges)
INSERT INTO transactions (acc_no, trans_type, amount, mode) VALUES (1, 'WITHDRAW', 100, 'ATM');
INSERT INTO transactions (acc_no, trans_type, amount, mode) VALUES (1, 'WITHDRAW', 100, 'ATM');
INSERT INTO transactions (acc_no, trans_type, amount, mode) VALUES (1, 'WITHDRAW', 100, 'ATM');
INSERT INTO transactions (acc_no, trans_type, amount, mode) VALUES (1, 'WITHDRAW', 100, 'ATM');

-- Withdraw ₹500 Online (no charge)
INSERT INTO transactions (acc_no, trans_type, amount, mode) VALUES (1, 'WITHDRAW', 500, 'ONLINE');

-- View Final Account Details
SELECT acc_no, name, balance, credit_score, atm_usage_count FROM accounts ORDER BY credit_score DESC;

SELECT * FROM transactions ORDER BY trans_date DESC;
select * from accounts;

  
 
 
 
 
 
 
 