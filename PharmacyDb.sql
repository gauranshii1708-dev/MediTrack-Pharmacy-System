
-- ==================================================
-- MEDTRACK - PHARMACY MANAGEMENT SYSTEM
-- COMPLETE DATABASE PROJECT
-- ==================================================

-- IMPORTANT:
-- Fresh start chahiye aur purana data delete karna
-- acceptable hai, tabhi neeche ki 2 lines uncomment karo.
-- DROP DATABASE IF EXISTS PharmacyDB;
-- CREATE DATABASE PharmacyDB;

CREATE DATABASE PharmacyDB;
USE PharmacyDB;


-- ==================================================
-- 1. CREATE TABLES
-- ==================================================

CREATE TABLE IF NOT EXISTS Suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    address VARCHAR(200)
);

CREATE TABLE IF NOT EXISTS Medicines (
    medicine_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS Stock_Batches (
    batch_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    supplier_id INT NOT NULL,
    batch_no VARCHAR(50),
    quantity INT NOT NULL,
    purchase_date DATE,
    expiry_date DATE,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id),
    FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id)
);

CREATE TABLE IF NOT EXISTS Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    address VARCHAR(200)
);

CREATE TABLE IF NOT EXISTS Sales (
    sale_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    sale_date DATE,
    payment_method VARCHAR(30),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE IF NOT EXISTS Sale_Items (
    sale_item_id INT AUTO_INCREMENT PRIMARY KEY,
    sale_id INT NOT NULL,
    batch_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (sale_id) REFERENCES Sales(sale_id),
    FOREIGN KEY (batch_id) REFERENCES Stock_Batches(batch_id)
);


-- ==================================================
-- 2. INSERT SUPPLIERS
-- ==================================================

INSERT INTO Suppliers (supplier_name, phone, address) VALUES
('Apollo Distributors', '9876501001', 'Delhi'),
('MedPlus Suppliers', '9876501002', 'Noida'),
('HealthCare Pharma', '9876501003', 'Ghaziabad');


-- ==================================================
-- 3. INSERT 100 MEDICINES
-- 10 medicines in each of 10 categories
-- Demo data and sample prices
-- ==================================================

INSERT INTO Medicines (medicine_name, category, price) VALUES

-- Pain Relief
('Paracetamol 500mg', 'Pain Relief', 20.00),
('Dolo 650', 'Pain Relief', 30.00),
('Crocin 500', 'Pain Relief', 25.00),
('Ibuprofen 400mg', 'Pain Relief', 35.00),
('Diclofenac 50mg', 'Pain Relief', 40.00),
('Aspirin 75mg', 'Pain Relief', 15.00),
('Combiflam', 'Pain Relief', 35.00),
('Naproxen 250mg', 'Pain Relief', 45.00),
('Meftal Spas', 'Pain Relief', 50.00),
('Volini Gel', 'Pain Relief', 90.00),

-- Antibiotic
('Azithromycin 500mg', 'Antibiotic', 80.00),
('Amoxicillin 500mg', 'Antibiotic', 65.00),
('Cefixime 200mg', 'Antibiotic', 90.00),
('Ciprofloxacin 500mg', 'Antibiotic', 70.00),
('Doxycycline 100mg', 'Antibiotic', 55.00),
('Ofloxacin 200mg', 'Antibiotic', 60.00),
('Cefuroxime 250mg', 'Antibiotic', 100.00),
('Clarithromycin 500mg', 'Antibiotic', 120.00),
('Metronidazole 400mg', 'Antibiotic', 40.00),
('Amoxiclav 625mg', 'Antibiotic', 110.00),

-- Allergy
('Cetirizine 10mg', 'Allergy', 20.00),
('Levocetirizine 5mg', 'Allergy', 25.00),
('Fexofenadine 120mg', 'Allergy', 55.00),
('Loratadine 10mg', 'Allergy', 30.00),
('Montelukast 10mg', 'Allergy', 60.00),
('Allegra 120mg', 'Allergy', 65.00),
('Avil 25mg', 'Allergy', 15.00),
('Bilastine 20mg', 'Allergy', 70.00),
('Desloratadine 5mg', 'Allergy', 45.00),
('Hydroxyzine 10mg', 'Allergy', 35.00),

-- Gastric
('Pantoprazole 40mg', 'Gastric', 35.00),
('Omeprazole 20mg', 'Gastric', 30.00),
('Rabeprazole 20mg', 'Gastric', 40.00),
('Ranitidine 150mg', 'Gastric', 25.00),
('Digene Tablets', 'Gastric', 20.00),
('Gelusil Tablets', 'Gastric', 25.00),
('Esomeprazole 40mg', 'Gastric', 50.00),
('Domperidone 10mg', 'Gastric', 30.00),
('ENO Sachet', 'Gastric', 10.00),
('Sucralfate Suspension', 'Gastric', 85.00),

-- Supplements
('Vitamin C 500mg', 'Supplement', 40.00),
('Vitamin D3 60000IU', 'Supplement', 50.00),
('Calcium Tablets', 'Supplement', 60.00),
('Iron Tablets', 'Supplement', 45.00),
('Zinc Tablets', 'Supplement', 35.00),
('Multivitamin Tablets', 'Supplement', 90.00),
('Vitamin B Complex', 'Supplement', 55.00),
('Folic Acid 5mg', 'Supplement', 25.00),
('Omega 3 Capsules', 'Supplement', 150.00),
('Electral Powder', 'Supplement', 25.00),

-- Cough and Cold
('Benadryl Cough Syrup', 'Cough and Cold', 110.00),
('Ascoril Syrup', 'Cough and Cold', 95.00),
('Corex Syrup', 'Cough and Cold', 120.00),
('Vicks Cough Drops', 'Cough and Cold', 20.00),
('Cofsils Lozenges', 'Cough and Cold', 30.00),
('Nasivion Drops', 'Cough and Cold', 65.00),
('Sinarest Tablets', 'Cough and Cold', 40.00),
('Cheston Cold', 'Cough and Cold', 35.00),
('Strepsils', 'Cough and Cold', 45.00),
('Steam Inhaler', 'Cough and Cold', 250.00),

-- Diabetes
('Metformin 500mg', 'Diabetes', 30.00),
('Glimepiride 1mg', 'Diabetes', 40.00),
('Gliclazide 80mg', 'Diabetes', 55.00),
('Voglibose 0.3mg', 'Diabetes', 45.00),
('Teneligliptin 20mg', 'Diabetes', 70.00),
('Glipizide 5mg', 'Diabetes', 35.00),
('Sitagliptin 100mg', 'Diabetes', 100.00),
('Glucometer Strips', 'Diabetes', 300.00),
('Insulin Syringe', 'Diabetes', 50.00),
('Glucose Test Strips', 'Diabetes', 250.00),

-- Blood Pressure
('Amlodipine 5mg', 'Blood Pressure', 25.00),
('Telmisartan 40mg', 'Blood Pressure', 45.00),
('Losartan 50mg', 'Blood Pressure', 40.00),
('Atenolol 50mg', 'Blood Pressure', 30.00),
('Metoprolol 50mg', 'Blood Pressure', 35.00),
('Ramipril 5mg', 'Blood Pressure', 40.00),
('Olmesartan 20mg', 'Blood Pressure', 55.00),
('Nifedipine 10mg', 'Blood Pressure', 30.00),
('Bisoprolol 5mg', 'Blood Pressure', 50.00),
('Hydrochlorothiazide 25mg', 'Blood Pressure', 35.00),

-- Skin Care
('Candid Cream', 'Skin Care', 90.00),
('Betnovate Cream', 'Skin Care', 65.00),
('Boroline Cream', 'Skin Care', 45.00),
('Calamine Lotion', 'Skin Care', 80.00),
('Aloe Vera Gel', 'Skin Care', 100.00),
('Clotrimazole Cream', 'Skin Care', 55.00),
('Moisturizer Cream', 'Skin Care', 120.00),
('Sunscreen SPF 30', 'Skin Care', 180.00),
('Antiseptic Cream', 'Skin Care', 70.00),
('Neem Face Wash', 'Skin Care', 95.00),

-- Other
('ORS Sachet', 'Other', 20.00),
('Dettol Liquid', 'Other', 65.00),
('Cotton Roll', 'Other', 30.00),
('Bandage Roll', 'Other', 25.00),
('Surgical Gloves', 'Other', 40.00),
('Digital Thermometer', 'Other', 150.00),
('Medical Mask', 'Other', 10.00),
('Hand Sanitizer', 'Other', 50.00),
('First Aid Tape', 'Other', 35.00),
('Antiseptic Solution', 'Other', 75.00);


-- ==================================================
-- 4. INSERT 25 CUSTOMERS
-- ==================================================

INSERT INTO Customers (customer_name, phone, address) VALUES
('Rahul Sharma', '9876500001', 'Delhi'),
('Priya Verma', '9876500002', 'Noida'),
('Aman Gupta', '9876500003', 'Ghaziabad'),
('Neha Singh', '9876500004', 'Meerut'),
('Rohit Kumar', '9876500005', 'Gurugram'),
('Anjali Yadav', '9876500006', 'Delhi'),
('Vikas Tyagi', '9876500007', 'Noida'),
('Pooja Sharma', '9876500008', 'Ghaziabad'),
('Arjun Mehta', '9876500009', 'Meerut'),
('Sneha Gupta', '9876500010', 'Gurugram'),
('Karan Singh', '9876500011', 'Delhi'),
('Isha Verma', '9876500012', 'Noida'),
('Mohit Yadav', '9876500013', 'Ghaziabad'),
('Kavya Sharma', '9876500014', 'Meerut'),
('Aditya Kumar', '9876500015', 'Gurugram'),
('Simran Kaur', '9876500016', 'Delhi'),
('Nikhil Gupta', '9876500017', 'Noida'),
('Riya Singh', '9876500018', 'Ghaziabad'),
('Deepak Sharma', '9876500019', 'Meerut'),
('Muskan Verma', '9876500020', 'Gurugram'),
('Harsh Tyagi', '9876500021', 'Delhi'),
('Aarushi Gupta', '9876500022', 'Noida'),
('Manish Kumar', '9876500023', 'Ghaziabad'),
('Divya Yadav', '9876500024', 'Meerut'),
('Sahil Mehta', '9876500025', 'Gurugram');


-- ==================================================
-- 5. INSERT STOCK BATCHES
-- One batch for every medicine
-- ==================================================

INSERT INTO Stock_Batches
(medicine_id, supplier_id, batch_no, quantity,
 purchase_date, expiry_date)

SELECT
    medicine_id,
    MOD(medicine_id - 1, 3) + 1,
    CONCAT('BATCH-', LPAD(medicine_id, 3, '0')),
    100,
    CURDATE(),
    DATE_ADD(CURDATE(), INTERVAL 365 DAY)
FROM Medicines
ORDER BY medicine_id;


-- ==================================================
-- 6. CREATE STOCK VALIDATION TRIGGER
-- ==================================================

DELIMITER //

CREATE TRIGGER check_stock
BEFORE INSERT ON Sale_Items
FOR EACH ROW
BEGIN
    DECLARE available_stock INT;
    DECLARE medicine_expiry DATE;

    IF NEW.quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be greater than zero';
    END IF;

    SELECT quantity, expiry_date
    INTO available_stock, medicine_expiry
    FROM Stock_Batches
    WHERE batch_id = NEW.batch_id;

    IF available_stock < NEW.quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock available';
    END IF;

    IF medicine_expiry < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Medicine batch has expired';
    END IF;
END//


-- ==================================================
-- 7. CREATE AUTOMATIC STOCK UPDATE TRIGGER
-- ==================================================

CREATE TRIGGER update_stock
AFTER INSERT ON Sale_Items
FOR EACH ROW
BEGIN
    UPDATE Stock_Batches
    SET quantity = quantity - NEW.quantity
    WHERE batch_id = NEW.batch_id;
END//

DELIMITER ;


-- ==================================================
-- 8. INSERT SAMPLE SALES
-- ==================================================

INSERT INTO Sales (customer_id, sale_date, payment_method) VALUES
(1, CURDATE(), 'Cash'),
(2, CURDATE(), 'UPI'),
(3, CURDATE(), 'Card');


-- ==================================================
-- 9. INSERT SAMPLE SALE ITEMS
-- Trigger will automatically reduce stock
-- ==================================================

INSERT INTO Sale_Items
(sale_id, batch_id, quantity, unit_price) VALUES
(1, 1, 2, 30.00),
(1, 2, 1, 35.00),
(2, 3, 3, 32.00),
(2, 4, 2, 38.00),
(3, 5, 1, 45.00);


-- ==================================================
-- 10. FINAL DATABASE CHECK
-- ==================================================

SHOW TABLES;

SELECT COUNT(*) AS Total_Suppliers FROM Suppliers;
SELECT COUNT(*) AS Total_Medicines FROM Medicines;
SELECT COUNT(*) AS Total_Stock_Batches FROM Stock_Batches;
SELECT COUNT(*) AS Total_Customers FROM Customers;
SELECT COUNT(*) AS Total_Sales FROM Sales;
SELECT COUNT(*) AS Total_Sale_Items FROM Sale_Items;


-- ==================================================
-- 11. DISPLAY ALL TABLE DATA
-- ==================================================

SELECT * FROM Suppliers;
SELECT * FROM Medicines;
SELECT * FROM Stock_Batches;
SELECT * FROM Customers;
SELECT * FROM Sales;
SELECT * FROM Sale_Items;


-- ==================================================
-- 12. LOW STOCK REPORT
-- ==================================================

SELECT m.medicine_name, sb.quantity
FROM Medicines m
JOIN Stock_Batches sb
ON m.medicine_id = sb.medicine_id
WHERE sb.quantity < 50;


-- ==================================================
-- 13. EXPIRY REPORT
-- ==================================================

SELECT m.medicine_name, sb.batch_no, sb.expiry_date
FROM Medicines m
JOIN Stock_Batches sb
ON m.medicine_id = sb.medicine_id
WHERE sb.expiry_date BETWEEN CURDATE()
AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);


-- ==================================================
-- 14. CUSTOMER BILL REPORT
-- ==================================================

SELECT
    sa.sale_id,
    c.customer_name,
    m.medicine_name,
    si.quantity,
    si.unit_price,
    si.quantity * si.unit_price AS Total_Amount
FROM Sales sa
JOIN Customers c ON sa.customer_id = c.customer_id
JOIN Sale_Items si ON sa.sale_id = si.sale_id
JOIN Stock_Batches sb ON si.batch_id = sb.batch_id
JOIN Medicines m ON sb.medicine_id = m.medicine_id;


-- ==================================================
-- 15. TOTAL SALES REPORT
-- ==================================================

SELECT
    COUNT(DISTINCT sale_id) AS Total_Sales,
    SUM(quantity) AS Total_Medicines_Sold,
    SUM(quantity * unit_price) AS Total_Revenue
FROM Sale_Items;


-- ==================================================
-- PROJECT DATABASE SETUP COMPLETED
-- ==================================================
