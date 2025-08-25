CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    city VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- INSERT INTO customers (first_name, last_name, email, phone, city)
-- VALUES
-- ('John', 'Doe', 'john.doe1@example.com', '9876543210', 'Delhi'),
-- ('Jane', 'Smith', 'jane.smith2@example.com', '9876543211', 'Mumbai'),
-- ('Michael', 'Brown', 'michael.brown3@example.com', '9876543212', 'Bengaluru'),
-- ('Emily', 'Davis', 'emily.davis4@example.com', '9876543213', 'Chennai'),
-- ('David', 'Wilson', 'david.wilson5@example.com', '9876543214', 'Hyderabad'),
-- ('Sarah', 'Taylor', 'sarah.taylor6@example.com', '9876543215', 'Pune'),
-- ('Daniel', 'Thomas', 'daniel.thomas7@example.com', '9876543216', 'Kolkata'),
-- ('Olivia', 'White', 'olivia.white8@example.com', '9876543217', 'Jaipur'),
-- ('James', 'Martin', 'james.martin9@example.com', '9876543218', 'Lucknow'),
-- ('Sophia', 'Clark', 'sophia.clark10@example.com', '9876543219', 'Ahmedabad');

INSERT INTO customers (first_name, last_name, email, phone, city)
SELECT 
  CONCAT('First', n) AS first_name,
  CONCAT('Last', n) AS last_name,
  CONCAT('user', n, '@example.com') AS email,
  CONCAT('9876543', LPAD(n, 3, '0')) AS phone,
  ELT(FLOOR(1 + (RAND() * 6)), 'Delhi', 'Mumbai', 'Bengaluru', 'Chennai', 'Hyderabad', 'Pune') AS city
FROM (
  SELECT @row := @row + 1 AS n
  FROM (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) a,
       (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) b,
       (SELECT @row := 0) c
) numbers
LIMIT 100;
-- This will insert 100 sample records into the customers table
