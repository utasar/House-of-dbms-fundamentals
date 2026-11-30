-- ============================================================================
-- CS 4700/6700 Database Management Systems - Check-in 3 SQL Script
-- Project: Raider Community Food Rescue & Perishable Supply Chain Database
-- Hub: Fairborn / Beavercreek / Wright State University
-- ============================================================================

DROP DATABASE IF EXISTS RaiderFoodRescue;
CREATE DATABASE RaiderFoodRescue;
USE RaiderFoodRescue;

-- ----------------------------------------------------------------------------
-- 1. CREATE TABLES (DDL)
-- ----------------------------------------------------------------------------

CREATE TABLE Donor (
    DonorID INT PRIMARY KEY AUTO_INCREMENT,
    DonorName VARCHAR(100) NOT NULL,
    PartnerType ENUM(
        'Nepali Restaurant',
        'Indian Restaurant',
        'South Asian Grocery',
        'Supermarket',
        'Local Bakery',
        'Local Farm',
        'Fast Casual'
    ) NOT NULL,
    ContactPhone VARCHAR(20),
    StreetAddress VARCHAR(150) NOT NULL
);

CREATE TABLE Category (
    CategoryID INT PRIMARY KEY AUTO_INCREMENT,
    CategoryName VARCHAR(60) UNIQUE NOT NULL,
    Description VARCHAR(200)
);

CREATE TABLE FoodItem (
    ItemID INT PRIMARY KEY AUTO_INCREMENT,
    CategoryID INT NOT NULL,
    ItemName VARCHAR(100) NOT NULL,
    DietaryTag VARCHAR(100),
    CONSTRAINT fk_item_category FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

CREATE TABLE InventoryBatch (
    BatchID INT PRIMARY KEY AUTO_INCREMENT,
    ItemID INT NOT NULL,
    DonorID INT NOT NULL,
    InitialQty INT NOT NULL,
    CurrentQty INT NOT NULL,
    WeightLbs DECIMAL(8, 2) NOT NULL,
    ExpirationDate DATE NOT NULL,
    IsDepleted BOOLEAN DEFAULT FALSE,
    CONSTRAINT fk_batch_item FOREIGN KEY (ItemID) REFERENCES FoodItem(ItemID),
    CONSTRAINT fk_batch_donor FOREIGN KEY (DonorID) REFERENCES Donor(DonorID)
);

CREATE TABLE Shelter (
    ShelterID INT PRIMARY KEY AUTO_INCREMENT,
    ShelterName VARCHAR(100) NOT NULL,
    DeliveryAddress VARCHAR(150) NOT NULL,
    StorageCapacity INT NOT NULL,
    DietaryFocus VARCHAR(100)
);

CREATE TABLE DistributionLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    BatchID INT NOT NULL,
    ShelterID INT NOT NULL,
    DistributionDate DATE NOT NULL,
    QtyDispatched INT NOT NULL,
    CONSTRAINT fk_log_batch FOREIGN KEY (BatchID) REFERENCES InventoryBatch(BatchID),
    CONSTRAINT fk_log_shelter FOREIGN KEY (ShelterID) REFERENCES Shelter(ShelterID)
);

-- ----------------------------------------------------------------------------
-- 2. SCHEMA MODIFICATION (ALTER TABLE)
-- ----------------------------------------------------------------------------

ALTER TABLE Shelter ADD COLUMN CoordinatorName VARCHAR(100) NOT NULL DEFAULT 'Volunteer Lead';

-- ----------------------------------------------------------------------------
-- 3. INSERT & UPDATE STATEMENTS (DML)
-- ----------------------------------------------------------------------------

INSERT INTO Donor (DonorName, PartnerType, ContactPhone, StreetAddress) VALUES
('Himalayan Grill', 'Nepali Restaurant', '937-912-5020', '2750 N Fairfield Rd, Beavercreek'),
('Desi Diner', 'Indian Restaurant', '937-320-1122', '3265 Seajay Dr, Beavercreek'),
('Jeet India', 'Indian Restaurant', '937-431-8881', '2750 N Fairfield Rd, Beavercreek'),
('Patel Brothers Spice Bazaar', 'South Asian Grocery', NULL, '2801 Miamisburg Centerville Rd, Dayton'),
('Everest Nepali & Bhutanese Grocery', 'South Asian Grocery', '937-278-4410', '4412 N Main St, Dayton'),
('Meijer Fairborn', 'Supermarket', '937-427-6100', '3822 Colonel Glenn Hwy, Fairborn'),
('Walmart Supercenter', 'Supermarket', '937-426-7007', '3360 Pentagon Blvd, Beavercreek'),
('Chipotle Mexican Grill WSU', 'Fast Casual', '937-429-2211', '2765 N Fairfield Rd, Beavercreek'),
('Ele Cake Co. Bistro & Bakery', 'Local Bakery', '937-384-2253', '810 E Dixie Dr, West Carrollton'),
('Youngs Jersey Dairy', 'Local Farm', '937-325-0629', '6880 Springfield Xenia Rd, Yellow Springs');

INSERT INTO Category (CategoryName, Description) VALUES
('Nepali & Himalayan Meals', 'Steamed momos, chow mein, and Himalayan lentil soups'),
('Indian Curries & Breads', 'Paneer curries, dal tadka, samosas, and fresh naan'),
('South Asian Bulk Staples', 'Basmati rice, masoor dal, atta flour, paneer, and fresh vegetables'),
('Fresh Produce & Farm Dairy', 'Organic apples, leafy greens, whole milk, and cheddar cheese'),
('Artisan Bakery & Breads', 'Fresh sandwich loaves, dinner rolls, and pastries');

INSERT INTO FoodItem (CategoryID, ItemName, DietaryTag) VALUES
(1, 'Vegetable Momo Trays (Steamed)', 'Vegetarian'),
(2, 'Paneer Tikka Masala & Basmati Rice Trays', 'Vegetarian, Gluten-Free'),
(2, 'Dal Tadka & Garlic Naan Catering Packs', 'Vegetarian'),
(3, 'Red Lentils (Masoor Dal) & Fresh Okra', 'Vegan, Gluten-Free'),
(3, '20lb Royal Basmati Rice & Chakki Atta Flour', 'Vegan'),
(3, 'Fresh Paneer Blocks & Ginger-Garlic Packs', 'Vegetarian, Gluten-Free'),
(4, 'Organic Fuji Apples & Farm Whole Milk', 'Vegetarian, Gluten-Free'),
(5, 'Whole Wheat Loaves & Dinner Rolls', 'Vegan');

INSERT INTO InventoryBatch (ItemID, DonorID, InitialQty, CurrentQty, WeightLbs, ExpirationDate, IsDepleted) VALUES
(1, 1, 40, 25, 65.00, '2026-11-27', FALSE),
(2, 2, 35, 15, 95.00, '2026-11-26', FALSE),
(3, 3, 30, 10, 80.00, '2026-11-27', FALSE),
(4, 4, 100, 80, 220.00, '2026-12-12', FALSE),
(5, 5, 45, 30, 600.00, '2027-02-15', FALSE),
(6, 5, 60, 45, 90.00, '2026-12-04', FALSE),
(7, 6, 120, 0, 340.00, '2026-11-28', TRUE),
(8, 9, 60, 40, 85.00, '2026-11-28', FALSE),
(7, 10, 50, 30, 160.00, '2026-11-30', FALSE);

INSERT INTO Shelter (ShelterName, DeliveryAddress, StorageCapacity, DietaryFocus, CoordinatorName) VALUES
('Raider Food Pantry (Wright State Univ.)', '3640 Colonel Glenn Hwy, Fairborn', 450, 'Halal, Vegetarian, South Asian Student Friendly', 'Bikash Thapa'),
('Fairborn FISH Food Pantry', '480 W Xenia Dr, Fairborn', 650, 'Family Groceries & Allergen-Friendly', 'Sarah Miller'),
('Dayton Gospel Mission', '64 Apple St, Dayton', 800, 'Hot Prepared Meals & Bulk Staples', 'Marcus Johnson');

INSERT INTO DistributionLog (BatchID, ShelterID, DistributionDate, QtyDispatched) VALUES
(1, 1, '2026-11-24', 15),
(2, 1, '2026-11-24', 20),
(3, 3, '2026-11-25', 20),
(5, 1, '2026-11-25', 15),
(7, 2, '2026-11-23', 120),
(8, 2, '2026-11-25', 20);

UPDATE InventoryBatch SET IsDepleted = TRUE WHERE CurrentQty = 0;

-- ----------------------------------------------------------------------------
-- 4. ANALYTICAL QUERIES (FILTER, JOIN, LEFT JOIN, RIGHT JOIN, GROUP BY)
-- ----------------------------------------------------------------------------

-- Filtering queries (DISTINCT, LIKE, IS NULL, IN, BETWEEN)
SELECT DISTINCT PartnerType FROM Donor;
SELECT DonorID, DonorName, PartnerType, StreetAddress FROM Donor WHERE StreetAddress LIKE '%Beavercreek%';
SELECT DonorID, DonorName, PartnerType FROM Donor WHERE ContactPhone IS NULL;
SELECT DonorID, DonorName, PartnerType FROM Donor WHERE PartnerType IN ('Nepali Restaurant', 'Indian Restaurant', 'South Asian Grocery');
SELECT BatchID, ItemID, DonorID, CurrentQty, WeightLbs, ExpirationDate FROM InventoryBatch WHERE WeightLbs BETWEEN 80 AND 250;

-- Multi-table INNER JOIN: Active batches ordered by earliest expiration (FIFO)
SELECT b.BatchID, f.ItemName, d.DonorName, b.CurrentQty, b.ExpirationDate
FROM InventoryBatch b
JOIN FoodItem f ON b.ItemID = f.ItemID
JOIN Donor d ON b.DonorID = d.DonorID
WHERE b.IsDepleted = FALSE
ORDER BY b.ExpirationDate ASC;

-- Multi-table INNER JOIN: Full dispatch log across all 5 linked tables
SELECT l.LogID AS DispatchID, s.ShelterName AS RecipientPantry, f.ItemName, d.DonorName AS SourceStore, l.QtyDispatched, l.DistributionDate
FROM DistributionLog l
JOIN Shelter s ON l.ShelterID = s.ShelterID
JOIN InventoryBatch b ON l.BatchID = b.BatchID
JOIN FoodItem f ON b.ItemID = f.ItemID
JOIN Donor d ON b.DonorID = d.DonorID
ORDER BY l.DistributionDate DESC;

-- LEFT JOIN: Donors including those with zero logged batches
SELECT d.DonorName, d.PartnerType, b.BatchID, b.WeightLbs
FROM Donor d
LEFT JOIN InventoryBatch b ON d.DonorID = b.DonorID;

-- RIGHT JOIN: Shelters and their distribution logs
SELECT l.LogID, s.ShelterName
FROM DistributionLog l
RIGHT JOIN Shelter s ON l.ShelterID = s.ShelterID;

-- Aggregate & GROUP BY: Total batches and rescued weight per donor
SELECT d.DonorName, d.PartnerType, COUNT(b.BatchID) AS TotalBatches, COALESCE(SUM(b.WeightLbs), 0) AS TotalWeightRescued
FROM Donor d
LEFT JOIN InventoryBatch b ON d.DonorID = b.DonorID
GROUP BY d.DonorName, d.PartnerType
ORDER BY TotalWeightRescued DESC;

-- ----------------------------------------------------------------------------
-- 5. USER ACCESS CONTROL (GRANT & REVOKE)
-- ----------------------------------------------------------------------------

CREATE USER IF NOT EXISTS 'raider_admin'@'localhost' IDENTIFIED BY 'wsu2026';
CREATE USER IF NOT EXISTS 'pantry_volunteer'@'localhost' IDENTIFIED BY 'fairborn2026';

GRANT SELECT, INSERT, UPDATE, DELETE ON RaiderFoodRescue.* TO 'raider_admin'@'localhost';
GRANT SELECT, INSERT ON RaiderFoodRescue.DistributionLog TO 'pantry_volunteer'@'localhost';

REVOKE DELETE ON RaiderFoodRescue.* FROM 'raider_admin'@'localhost';

SHOW GRANTS FOR 'raider_admin'@'localhost';
SHOW GRANTS FOR 'pantry_volunteer'@'localhost';