-- ========================================================
-- AutoForge - Automotive Customization & Rental Platform
-- Database Schema for MySQL (DBMS Project)
-- ========================================================

CREATE DATABASE IF NOT EXISTS autoforge_db;
USE autoforge_db;

-- 1. Users Table
CREATE TABLE IF NOT EXISTS Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    reward_points INT DEFAULT 0,
    role ENUM('customer', 'shop_owner', 'driver', 'admin') DEFAULT 'customer',
    join_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 2. Manufacturers Table
CREATE TABLE IF NOT EXISTS Manufacturers (
    manufacturer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    country VARCHAR(100) NOT NULL
);

-- 3. Vehicles Table
CREATE TABLE IF NOT EXISTS Vehicles (
    vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    manufacturer_id INT NOT NULL,
    model_name VARCHAR(100) NOT NULL,
    year INT DEFAULT 2024,
    base_price DECIMAL(10, 2) NOT NULL,
    fuel_type ENUM('Gasoline', 'Hybrid', 'EV', 'Diesel') NOT NULL,
    vehicle_type ENUM('Coupe', 'Sedan', 'SUV', 'Supercar', 'Hatchback') NOT NULL,
    base_hp INT NOT NULL,
    base_torque INT NOT NULL,
    top_speed INT NOT NULL,
    zero_to_sixty DECIMAL(3, 1) NOT NULL,
    image_url VARCHAR(255),
    FOREIGN KEY (manufacturer_id) REFERENCES Manufacturers(manufacturer_id) ON DELETE CASCADE
);

-- 4. Parts Table
CREATE TABLE IF NOT EXISTS Parts (
    part_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    category ENUM('Engine', 'Wheels', 'Tires', 'Headlights', 'Body Kit', 'Exhaust', 'Suspension', 'Brakes') NOT NULL,
    brand VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    hp_boost INT DEFAULT 0,
    torque_boost INT DEFAULT 0,
    handling_boost INT DEFAULT 0,
    weight_delta INT DEFAULT 0,
    compatibility_type VARCHAR(100) DEFAULT 'Universal',
    stock_quantity INT DEFAULT 50,
    image_url VARCHAR(255)
);

-- 5. Configurations Table
CREATE TABLE IF NOT EXISTS Configurations (
    configuration_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    build_name VARCHAR(100) DEFAULT 'Custom Build',
    paint_color VARCHAR(30) DEFAULT '#FF3E3E',
    finish_type ENUM('Glossy', 'Matte', 'Metallic', 'Carbon') DEFAULT 'Glossy',
    total_cost DECIMAL(10, 2) NOT NULL,
    created_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id) ON DELETE CASCADE
);

-- 6. Configuration Parts (Bridge Table)
CREATE TABLE IF NOT EXISTS ConfigurationParts (
    configuration_id INT NOT NULL,
    part_id INT NOT NULL,
    PRIMARY KEY (configuration_id, part_id),
    FOREIGN KEY (configuration_id) REFERENCES Configurations(configuration_id) ON DELETE CASCADE,
    FOREIGN KEY (part_id) REFERENCES Parts(part_id) ON DELETE CASCADE
);

-- 7. Blueprints Table
CREATE TABLE IF NOT EXISTS Blueprints (
    blueprint_id INT AUTO_INCREMENT PRIMARY KEY,
    configuration_id INT NOT NULL UNIQUE,
    creator_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    download_count INT DEFAULT 0,
    likes_count INT DEFAULT 0,
    points_reward INT DEFAULT 50,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (configuration_id) REFERENCES Configurations(configuration_id) ON DELETE CASCADE,
    FOREIGN KEY (creator_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- 8. Shops Table
CREATE TABLE IF NOT EXISTS Shops (
    shop_id INT AUTO_INCREMENT PRIMARY KEY,
    owner_name VARCHAR(100) NOT NULL,
    shop_name VARCHAR(150) NOT NULL,
    address TEXT NOT NULL,
    contact_phone VARCHAR(30),
    rating DECIMAL(2, 1) DEFAULT 4.5,
    services_offered TEXT
);

-- 9. Orders Table
CREATE TABLE IF NOT EXISTS Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    shop_id INT NOT NULL,
    configuration_id INT NULL,
    order_status ENUM('Pending', 'Approved', 'In Progress', 'Completed', 'Delivered') DEFAULT 'Pending',
    total_amount DECIMAL(10, 2) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (shop_id) REFERENCES Shops(shop_id) ON DELETE CASCADE,
    FOREIGN KEY (configuration_id) REFERENCES Configurations(configuration_id) ON DELETE SET NULL
);

-- 10. Deliveries Table
CREATE TABLE IF NOT EXISTS Deliveries (
    delivery_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    delivery_status ENUM('Processing', 'Dispatched', 'In Transit', 'Delivered') DEFAULT 'Processing',
    delivery_address TEXT NOT NULL,
    tracking_number VARCHAR(50),
    delivery_date DATETIME,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
);

-- 11. Rental Vehicles Table
CREATE TABLE IF NOT EXISTS RentalVehicles (
    rental_vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id INT NOT NULL,
    license_plate VARCHAR(20) NOT NULL UNIQUE,
    daily_rate DECIMAL(10, 2) NOT NULL,
    availability_status ENUM('Available', 'Rented', 'Maintenance') DEFAULT 'Available',
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id) ON DELETE CASCADE
);

-- 12. Drivers Table
CREATE TABLE IF NOT EXISTS Drivers (
    driver_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    license_number VARCHAR(50) NOT NULL UNIQUE,
    experience_years INT NOT NULL,
    rating DECIMAL(2, 1) DEFAULT 5.0,
    daily_fee DECIMAL(8, 2) DEFAULT 40.00,
    availability_status ENUM('Available', 'On Trip', 'Off Duty') DEFAULT 'Available',
    CONSTRAINT fk_drivers_user FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE SET NULL
);

-- 13. Rentals Table
CREATE TABLE IF NOT EXISTS Rentals (
    rental_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    rental_vehicle_id INT NOT NULL,
    driver_id INT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    total_cost DECIMAL(10, 2) NOT NULL,
    rental_status ENUM('Active', 'Completed', 'Cancelled') DEFAULT 'Active',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (rental_vehicle_id) REFERENCES RentalVehicles(rental_vehicle_id) ON DELETE CASCADE,
    FOREIGN KEY (driver_id) REFERENCES Drivers(driver_id) ON DELETE SET NULL
);

-- 14. Trips Table
CREATE TABLE IF NOT EXISTS Trips (
    trip_id INT AUTO_INCREMENT PRIMARY KEY,
    rental_id INT NOT NULL,
    start_location VARCHAR(150) NOT NULL,
    destination VARCHAR(150) NOT NULL,
    distance DECIMAL(6, 2) NOT NULL,
    trip_status ENUM('Scheduled', 'Ongoing', 'Completed') DEFAULT 'Scheduled',
    FOREIGN KEY (rental_id) REFERENCES Rentals(rental_id) ON DELETE CASCADE
);

-- 15. Reward Transactions Table
CREATE TABLE IF NOT EXISTS RewardTransactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    points_earned INT NOT NULL,
    transaction_type ENUM('Blueprint Adoption', 'Order Discount', 'Referral', 'Admin Bonus') NOT NULL,
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- 16. CSV Imports Table
CREATE TABLE IF NOT EXISTS CSVImports (
    import_id INT AUTO_INCREMENT PRIMARY KEY,
    file_name VARCHAR(150) NOT NULL,
    target_table VARCHAR(50) NOT NULL,
    upload_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    records_imported INT DEFAULT 0
);

-- ========================================================
-- ADVANCED DATABASE VIEWS
-- ========================================================

CREATE OR REPLACE VIEW PopularBlueprints AS
SELECT 
    b.blueprint_id,
    b.title,
    u.username AS creator_name,
    v.model_name AS vehicle_model,
    m.name AS manufacturer,
    c.total_cost,
    b.download_count,
    b.likes_count
FROM Blueprints b
JOIN Configurations c ON b.configuration_id = c.configuration_id
JOIN Users u ON b.creator_id = u.user_id
JOIN Vehicles v ON c.vehicle_id = v.vehicle_id
JOIN Manufacturers m ON v.manufacturer_id = m.manufacturer_id
ORDER BY b.download_count DESC;

CREATE OR REPLACE VIEW TopDrivers AS
SELECT 
    driver_id,
    name,
    license_number,
    experience_years,
    rating,
    daily_fee,
    availability_status
FROM Drivers
ORDER BY rating DESC, experience_years DESC;

CREATE OR REPLACE VIEW ActiveRentalVehicles AS
SELECT 
    rv.rental_vehicle_id,
    v.model_name,
    m.name AS manufacturer,
    rv.license_plate,
    rv.daily_rate,
    rv.availability_status
FROM RentalVehicles rv
JOIN Vehicles v ON rv.vehicle_id = v.vehicle_id
JOIN Manufacturers m ON v.manufacturer_id = m.manufacturer_id
WHERE rv.availability_status = 'Available';

CREATE OR REPLACE VIEW MostInstalledParts AS
SELECT 
    p.part_id,
    p.name,
    p.category,
    p.brand,
    p.price,
    COUNT(cp.part_id) AS total_installs
FROM Parts p
LEFT JOIN ConfigurationParts cp ON p.part_id = cp.part_id
GROUP BY p.part_id, p.name, p.category, p.brand, p.price
ORDER BY total_installs DESC;
