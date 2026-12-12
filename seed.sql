-- ========================================================
-- AutoForge seed data (generated)
-- Import order: schema.sql first, then this file.
--
-- WARNING: this script DELETES every row, then refills it.
-- Do not run it on data you want to keep.
--
-- Demo accounts (all use password123):
--   admin, rafi, nusrat, tanvir, farhan, shop_kenji, drive_sam, zara
--
-- Vehicle specs and prices are approximate 2024 figures sourced from:
--   Toyota 2024 GR Supra eBrochure and pressroom.toyota.com
--   BMW M4 press release (newsroom.bmwgroup.com) and KBB
--   Tesla Model S data (evspecifications.com, topspeed.com)
--   Porsche 911 Turbo S data (topspeed.com, KBB)
--   Chevrolet Z06 fast facts (media.gm.com)
--   Mercedes-Benz USA C63 S E Performance quick reference (media.mbusa.com)
--   Nissan 2024 GT-R press kit (usa.nissannews.com)
--   Honda Civic Type R specs (hondanews.com)
-- Other models use manufacturer-published 2024 figures to the same fields.
-- Part prices are typical retail estimates, not quotes.
-- ========================================================

USE autoforge_db;
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
DELETE FROM Users;
DELETE FROM Manufacturers;
DELETE FROM Vehicles;
DELETE FROM Parts;
DELETE FROM Configurations;
DELETE FROM ConfigurationParts;
DELETE FROM Blueprints;
DELETE FROM Shops;
DELETE FROM Orders;
DELETE FROM Deliveries;
DELETE FROM RentalVehicles;
DELETE FROM Drivers;
DELETE FROM Rentals;
DELETE FROM Trips;
DELETE FROM RewardTransactions;
DELETE FROM CSVImports;
SET FOREIGN_KEY_CHECKS = 1;

-- Manufacturers
INSERT INTO Manufacturers (manufacturer_id, name, country) VALUES
(1, 'Toyota', 'Japan'),
(2, 'BMW', 'Germany'),
(3, 'Tesla', 'USA'),
(4, 'Porsche', 'Germany'),
(5, 'Nissan', 'Japan'),
(6, 'Ford', 'USA'),
(7, 'Honda', 'Japan'),
(8, 'Mazda', 'Japan'),
(9, 'Audi', 'Germany'),
(10, 'Mercedes-Benz', 'Germany'),
(11, 'Chevrolet', 'USA'),
(12, 'Subaru', 'Japan'),
(13, 'Volkswagen', 'Germany'),
(14, 'Lamborghini', 'Italy'),
(15, 'Ferrari', 'Italy');

-- Vehicles
INSERT INTO Vehicles (vehicle_id, manufacturer_id, model_name, year, base_price, fuel_type, vehicle_type, base_hp, base_torque, top_speed, zero_to_sixty) VALUES
(1, 1, 'GR Supra 3.0', 2024, 55400, 'Gasoline', 'Coupe', 382, 368, 155, 3.9),
(2, 1, 'RAV4 Hybrid XSE', 2024, 38000, 'Hybrid', 'SUV', 219, 163, 112, 7.8),
(3, 2, 'M4 Competition xDrive', 2024, 79000, 'Gasoline', 'Coupe', 530, 479, 155, 3.5),
(4, 2, 'i4 M50', 2024, 69700, 'EV', 'Sedan', 536, 586, 140, 3.9),
(5, 2, '540d xDrive', 2024, 65000, 'Diesel', 'Sedan', 286, 479, 155, 5.4),
(6, 3, 'Model S Plaid', 2024, 89990, 'EV', 'Sedan', 1020, 1050, 200, 2),
(7, 3, 'Model 3 Long Range', 2024, 47740, 'EV', 'Sedan', 394, 377, 125, 4.2),
(8, 4, '911 Turbo S', 2024, 230400, 'Gasoline', 'Coupe', 640, 590, 205, 2.6),
(9, 4, 'Taycan Turbo S', 2024, 209000, 'EV', 'Sedan', 938, 811, 161, 2.4),
(10, 5, 'GT-R Nismo', 2024, 221090, 'Gasoline', 'Coupe', 600, 481, 205, 2.5),
(11, 6, 'Mustang Dark Horse', 2024, 64875, 'Gasoline', 'Coupe', 500, 418, 166, 4.1),
(12, 7, 'Civic Type R', 2024, 45895, 'Gasoline', 'Hatchback', 315, 310, 169, 4.9),
(13, 7, 'CR-V Hybrid', 2024, 34000, 'Hybrid', 'SUV', 204, 247, 118, 8.1),
(14, 8, 'MX-5 Miata RF', 2024, 32000, 'Gasoline', 'Coupe', 181, 151, 137, 5.7),
(15, 9, 'R8 V10 Performance', 2024, 225000, 'Gasoline', 'Supercar', 602, 413, 205, 3.1),
(16, 10, 'AMG C63 S E Performance', 2024, 83900, 'Hybrid', 'Sedan', 671, 752, 174, 3.3),
(17, 11, 'Corvette Z06', 2024, 112700, 'Gasoline', 'Supercar', 670, 460, 195, 2.6),
(18, 12, 'WRX', 2024, 33000, 'Gasoline', 'Sedan', 271, 258, 145, 5.4),
(19, 13, 'Golf GTI', 2024, 32000, 'Gasoline', 'Hatchback', 241, 273, 155, 5.4),
(20, 14, 'Huracan EVO', 2024, 210000, 'Gasoline', 'Supercar', 640, 443, 202, 2.9),
(21, 15, '296 GTB', 2024, 330000, 'Hybrid', 'Supercar', 819, 546, 205, 2.9);

-- Parts
INSERT INTO Parts (part_id, name, category, brand, price, hp_boost, torque_boost, handling_boost, weight_delta, compatibility_type, stock_quantity) VALUES
(1, 'G35-900 Turbocharger', 'Engine', 'Garrett', 2400, 150, 120, 0, 8, 'Inline-6 Turbo', 12),
(2, 'Supercharger Kit', 'Engine', 'HKS', 5800, 180, 140, 0, 25, 'V8', 6),
(3, 'Cold Air Intake', 'Engine', 'K&N', 350, 12, 10, 0, -3, 'Universal', 40),
(4, 'Stage 2 Tune', 'Engine', 'COBB', 1150, 45, 60, 0, 0, 'Universal', 25),
(5, 'Intercooler Kit', 'Engine', 'Mishimoto', 950, 25, 20, 0, 6, 'Universal', 18),
(6, 'CH-R 19" Wheels', 'Wheels', 'BBS', 2800, 0, 0, 18, -18, '5x112', 10),
(7, 'TE37 19" Wheels', 'Wheels', 'Rays', 3200, 0, 0, 20, -16, '5x114.3', 8),
(8, 'LAS-R 20" Wheels', 'Wheels', 'Rotiform', 2400, 0, 0, 8, 4, 'Universal', 14),
(9, 'HF-5 21" Wheels', 'Wheels', 'Vossen', 3600, 0, 0, 10, 6, 'Universal', 9),
(10, 'Pilot Sport 4S', 'Tires', 'Michelin', 1400, 0, 0, 25, 0, 'Universal', 40),
(11, 'P Zero Trofeo R', 'Tires', 'Pirelli', 1900, 0, 0, 32, -2, 'Track', 22),
(12, 'ExtremeContact DWS06+', 'Tires', 'Continental', 1100, 0, 0, 15, 0, 'Universal', 35),
(13, 'Potenza RE-71RS', 'Tires', 'Bridgestone', 1500, 0, 0, 30, 0, 'Autocross', 20),
(14, 'LED Matrix Headlights', 'Headlights', 'Hella', 1600, 0, 0, 0, -4, 'Universal', 15),
(15, 'XB LED Headlights', 'Headlights', 'Morimoto', 1200, 0, 0, 0, -2, 'Universal', 20),
(16, 'Vector LED Headlights', 'Headlights', 'Oracle Lighting', 950, 0, 0, 0, -1, 'Universal', 18),
(17, 'Widebody Kit', 'Body Kit', 'Liberty Walk', 8500, 0, 0, 12, 40, 'Coupe', 4),
(18, 'Aero Kit', 'Body Kit', 'Rocket Bunny', 6900, 0, 0, 8, 32, 'Coupe', 5),
(19, 'Carbon Front Splitter', 'Body Kit', 'APR Performance', 650, 0, 0, 6, -3, 'Universal', 30),
(20, 'Carbon Fiber Hood', 'Body Kit', 'Seibon', 1300, 0, 0, 0, -9, 'Universal', 12),
(21, 'Evolution Line Exhaust', 'Exhaust', 'Akrapovic', 4200, 18, 15, 0, -12, 'Universal', 8),
(22, 'Hi-Power Exhaust', 'Exhaust', 'HKS', 1350, 12, 10, 0, -7, 'Universal', 20),
(23, 'ATAK Cat-Back', 'Exhaust', 'Borla', 1600, 15, 12, 0, -6, 'V8', 15),
(24, 'Sport Cat-Back', 'Exhaust', 'Milltek', 1900, 14, 11, 0, -8, 'Turbo', 12),
(25, 'V3 Coilovers', 'Suspension', 'KW', 3200, 0, 0, 28, -14, 'Universal', 10),
(26, 'Road & Track Coilovers', 'Suspension', 'Ohlins', 3800, 0, 0, 32, -12, 'Universal', 7),
(27, 'Sport Springs', 'Suspension', 'H&R', 450, 0, 0, 10, -6, 'Universal', 30),
(28, 'Pro-Kit Springs', 'Suspension', 'Eibach', 420, 0, 0, 8, -5, 'Universal', 30),
(29, 'GT Big Brake Kit', 'Brakes', 'Brembo', 4500, 0, 0, 22, -10, '19in+', 9),
(30, 'Radi-CAL Brake Kit', 'Brakes', 'AP Racing', 5200, 0, 0, 25, -12, '19in+', 6),
(31, 'Trophy Brake Kit', 'Brakes', 'StopTech', 3900, 0, 0, 18, -8, '18in+', 11),
(32, 'MX72 Brake Pads', 'Brakes', 'Endless', 480, 0, 0, 9, -1, 'Universal', 25);

-- Users
INSERT INTO Users (user_id, username, email, password_hash, reward_points, role, join_date) VALUES
(1, 'admin', 'admin@autoforge.dev', '$2y$10$cCAFhGu42Dw27Sm5nPARZ.f5dYqmf3VDyHzezQV.wUb13IWTA6R2O', 500, 'admin', '2026-08-01 09:00:00'),
(2, 'rafi', 'rafi@autoforge.dev', '$2y$10$cCAFhGu42Dw27Sm5nPARZ.f5dYqmf3VDyHzezQV.wUb13IWTA6R2O', 150, 'customer', '2026-08-12 10:30:00'),
(3, 'nusrat', 'nusrat@autoforge.dev', '$2y$10$cCAFhGu42Dw27Sm5nPARZ.f5dYqmf3VDyHzezQV.wUb13IWTA6R2O', 50, 'customer', '2026-08-20 14:10:00'),
(4, 'tanvir', 'tanvir@autoforge.dev', '$2y$10$cCAFhGu42Dw27Sm5nPARZ.f5dYqmf3VDyHzezQV.wUb13IWTA6R2O', 150, 'customer', '2026-08-25 18:45:00'),
(5, 'farhan', 'farhan@autoforge.dev', '$2y$10$cCAFhGu42Dw27Sm5nPARZ.f5dYqmf3VDyHzezQV.wUb13IWTA6R2O', 75, 'customer', '2026-09-02 08:20:00'),
(6, 'shop_kenji', 'kenji@forgeworks.dev', '$2y$10$cCAFhGu42Dw27Sm5nPARZ.f5dYqmf3VDyHzezQV.wUb13IWTA6R2O', 0, 'shop_owner', '2026-09-05 09:00:00'),
(7, 'drive_sam', 'sam@drivers.dev', '$2y$10$cCAFhGu42Dw27Sm5nPARZ.f5dYqmf3VDyHzezQV.wUb13IWTA6R2O', 0, 'driver', '2026-09-10 11:30:00'),
(8, 'zara', 'zara@autoforge.dev', '$2y$10$cCAFhGu42Dw27Sm5nPARZ.f5dYqmf3VDyHzezQV.wUb13IWTA6R2O', 0, 'customer', '2026-09-12 16:00:00');

-- Configurations
INSERT INTO Configurations (configuration_id, user_id, vehicle_id, build_name, paint_color, finish_type, total_cost, created_date) VALUES
(1, 2, 1, 'Track-Ready Supra', '#FF3E3E', 'Metallic', 71500, '2026-09-05 10:15:00'),
(2, 2, 3, 'M4 Sprint Build', '#1E90FF', 'Matte', 95650, '2026-09-28 15:40:00'),
(3, 3, 6, 'Plaid Daily', '#111111', 'Glossy', 95170, '2026-09-16 12:05:00'),
(4, 4, 11, 'Dark Horse 800', '#2F4F4F', 'Matte', 79675, '2026-09-30 17:25:00'),
(5, 5, 14, 'Miata ClubSport', '#FFD700', 'Glossy', 38850, '2026-10-08 09:50:00'),
(6, 8, 12, 'Type R Street Build', '#FFFFFF', 'Carbon', 56495, '2026-10-12 13:15:00'),
(7, 1, 8, 'Turbo S Reference', '#C0C0C0', 'Metallic', 246500, '2026-08-02 10:00:00'),
(8, 4, 17, 'Z06 Aero Package', '#FFA500', 'Carbon', 120050, '2026-11-01 11:10:00'),
(9, 3, 2, 'RAV4 Weekend', '#228B22', 'Glossy', 41020, '2026-09-25 08:30:00'),
(10, 2, 10, 'Godzilla Build', '#4B0082', 'Metallic', 239990, '2026-11-20 19:05:00');

-- ConfigurationParts
INSERT INTO ConfigurationParts (configuration_id, part_id) VALUES
(1, 21),
(1, 25),
(1, 6),
(1, 10),
(1, 29),
(2, 24),
(2, 26),
(2, 7),
(2, 11),
(2, 30),
(2, 19),
(3, 9),
(3, 12),
(3, 32),
(4, 2),
(4, 23),
(4, 25),
(4, 6),
(4, 10),
(5, 3),
(5, 22),
(5, 27),
(5, 7),
(5, 13),
(6, 5),
(6, 4),
(6, 24),
(6, 26),
(6, 6),
(7, 21),
(7, 29),
(7, 6),
(7, 10),
(7, 25),
(8, 19),
(8, 20),
(8, 23),
(8, 26),
(9, 28),
(9, 10),
(9, 15),
(10, 1),
(10, 21),
(10, 25),
(10, 7),
(10, 10),
(10, 29);

-- Blueprints
INSERT INTO Blueprints (blueprint_id, configuration_id, creator_id, title, description, download_count, likes_count, points_reward, created_at) VALUES
(1, 1, 2, 'Track-Ready Supra', 'KW V3, BBS wheels and Brembo stopping power for weekend track days.', 42, 18, 50, '2026-09-06 09:10:00'),
(2, 2, 2, 'M4 Sprint Build', 'Full bolt-on M4 with Ohlins suspension and AP Racing brakes.', 31, 22, 75, '2026-09-30 08:00:00'),
(3, 3, 3, 'Plaid Daily', 'Lightweight 21-inch wheel and brake package for the Model S Plaid.', 27, 14, 50, '2026-09-18 10:20:00'),
(4, 4, 4, 'Dark Horse 800', 'Supercharged Dark Horse with Borla exhaust and coilovers.', 19, 9, 50, '2026-10-01 12:45:00'),
(5, 5, 5, 'Miata ClubSport', 'Budget autocross build: intake, exhaust, springs and sticky tires.', 12, 11, 40, '2026-10-10 16:30:00'),
(6, 8, 4, 'Z06 Aero Package', 'Splitter, hood and Ohlins setup for the C8 Z06.', 8, 6, 50, '2026-11-02 09:00:00');

-- Shops
INSERT INTO Shops (shop_id, owner_name, shop_name, address, contact_phone, rating, services_offered) VALUES
(1, 'Kenji Rahman', 'ForgeWorks Customs', 'Gulshan 2, Dhaka 1212', '+8801711000001', 4.8, 'Engine tuning, exhaust fitment, dyno'),
(2, 'Nusrat Jahan', 'Torque Lab', 'Dhanmondi 27, Dhaka 1209', '+8801711000002', 4.6, 'Suspension, brakes, alignment'),
(3, 'Tanvir Ahmed', 'Apex Auto Studio', 'Banani, Dhaka 1213', '+8801711000003', 4.7, 'Paint, body kits, wraps'),
(4, 'Farhan Chowdhury', 'Carbon District', 'Uttara Sector 7, Dhaka 1230', '+8801711000004', 4.4, 'Carbon parts, wheels, tires'),
(5, 'Zara Khan', 'Redline Performance', 'Agrabad, Chattogram 4100', '+8801711000005', 4.5, 'ECU remap, turbo kits'),
(6, 'Sam Wu', 'Midnight Garage', 'Zindabazar, Sylhet 3100', '+8801711000006', 4.3, 'Detailing, lighting, audio');

-- Orders
INSERT INTO Orders (order_id, user_id, shop_id, configuration_id, order_status, total_amount, created_at) VALUES
(1, 2, 1, 1, 'Approved', 71500, '2026-09-07 09:00:00'),
(2, 2, 5, 10, 'Pending', 239990, '2026-12-01 10:00:00'),
(3, 3, 4, 3, 'Completed', 95170, '2026-09-20 09:00:00'),
(4, 4, 1, 4, 'In Progress', 79675, '2026-10-02 07:30:00'),
(5, 5, 2, 5, 'Delivered', 38850, '2026-10-12 10:00:00'),
(6, 8, 3, 6, 'Approved', 56495, '2026-10-15 13:00:00'),
(7, 1, 6, 7, 'Delivered', 246500, '2026-08-05 09:00:00'),
(8, 4, 5, 8, 'Pending', 120050, '2026-11-05 16:00:00'),
(9, 3, 3, 9, 'Completed', 41020, '2026-10-01 08:00:00'),
(10, 2, 2, NULL, 'Completed', 3500, '2026-09-08 11:00:00');

-- Deliveries
INSERT INTO Deliveries (delivery_id, order_id, delivery_status, delivery_address, tracking_number, delivery_date) VALUES
(1, 3, 'Delivered', 'House 14, Road 7, Dhanmondi, Dhaka', 'AF-8F3A21', '2026-09-25 15:00:00'),
(2, 5, 'Delivered', 'Flat 4B, Mirpur DOHS, Dhaka', 'AF-9C41B2', '2026-10-18 12:30:00'),
(3, 7, 'Delivered', 'Plot 9, Gulshan 1, Dhaka', 'AF-7A22C9', '2026-08-10 10:00:00'),
(4, 9, 'Delivered', 'Sector 11, Uttara, Dhaka', 'AF-5D90E1', '2026-10-06 09:45:00'),
(5, 4, 'Dispatched', 'Road 11, Banani, Dhaka', 'AF-3B77F4', NULL),
(6, 6, 'Processing', 'Block C, Bashundhara R/A, Dhaka', NULL, NULL);

-- RentalVehicles
INSERT INTO RentalVehicles (rental_vehicle_id, vehicle_id, license_plate, daily_rate, availability_status) VALUES
(1, 1, 'DHAKA METRO-GA-0421', 250, 'Available'),
(2, 3, 'DHAKA METRO-GA-0887', 300, 'Available'),
(3, 6, 'DHAKA METRO-GA-2210', 350, 'Rented'),
(4, 11, 'DHAKA METRO-GA-1150', 220, 'Available'),
(5, 14, 'DHAKA METRO-GA-0344', 120, 'Available'),
(6, 12, 'DHAKA METRO-GA-0733', 150, 'Maintenance'),
(7, 8, 'DHAKA METRO-GA-0091', 500, 'Rented'),
(8, 2, 'DHAKA METRO-GA-1902', 90, 'Available'),
(9, 17, 'DHAKA METRO-GA-0066', 450, 'Available'),
(10, 18, 'CHATTOGRAM-GA-5002', 130, 'Available');

-- Drivers
INSERT INTO Drivers (driver_id, name, license_number, experience_years, rating, daily_fee, availability_status) VALUES
(1, 'Sabbir Ahmed', 'DL-DHA-1001', 8, 4.9, 55, 'Available'),
(2, 'Mehedi Hasan', 'DL-DHA-1002', 5, 4.6, 45, 'Available'),
(3, 'Rumana Islam', 'DL-DHA-1003', 12, 4.8, 65, 'On Trip'),
(4, 'Jahid Hossain', 'DL-DHA-1004', 3, 4.3, 35, 'Off Duty'),
(5, 'Tania Akter', 'DL-DHA-1005', 6, 4.7, 50, 'Available'),
(6, 'Arif Mahmud', 'DL-DHA-1006', 10, 4.5, 60, 'On Trip'),
(7, 'Sadia Rahman', 'DL-DHA-1007', 2, 4.1, 30, 'Available'),
(8, 'Imran Khan', 'DL-DHA-1008', 15, 5, 80, 'Available');

-- Rentals
INSERT INTO Rentals (rental_id, user_id, rental_vehicle_id, driver_id, start_date, end_date, total_cost, rental_status, created_at) VALUES
(1, 2, 3, 3, '2026-12-10', '2026-12-14', 1660, 'Active', '2026-12-08 09:00:00'),
(2, 3, 7, 6, '2026-12-11', '2026-12-13', 1120, 'Active', '2026-12-10 14:00:00'),
(3, 4, 1, NULL, '2026-10-10', '2026-10-13', 750, 'Completed', '2026-10-08 10:00:00'),
(4, 8, 5, 2, '2026-09-20', '2026-09-22', 330, 'Completed', '2026-09-18 11:00:00'),
(5, 1, 2, 8, '2026-08-01', '2026-08-03', 760, 'Completed', '2026-07-29 15:00:00'),
(6, 5, 4, NULL, '2026-10-25', '2026-10-26', 220, 'Cancelled', '2026-10-22 09:30:00'),
(7, 2, 8, NULL, '2026-10-15', '2026-10-18', 270, 'Completed', '2026-10-13 08:00:00'),
(8, 3, 9, 1, '2026-11-20', '2026-11-22', 1010, 'Cancelled', '2026-11-18 12:00:00');

-- Trips
INSERT INTO Trips (trip_id, rental_id, start_location, destination, distance, trip_status) VALUES
(1, 1, 'Dhaka', 'Sylhet', 240, 'Completed'),
(2, 1, 'Sylhet', 'Dhaka', 240, 'Ongoing'),
(3, 2, 'Dhaka', 'Cox''s Bazar', 410, 'Ongoing'),
(4, 3, 'Dhaka', 'Chattogram', 265, 'Completed'),
(5, 4, 'Dhaka', 'Narayanganj', 22, 'Completed'),
(6, 5, 'Dhaka', 'Bandarban', 330, 'Completed'),
(7, 7, 'Dhaka', 'Khulna', 250, 'Completed'),
(8, 2, 'Dhaka', 'Kuakata', 380, 'Scheduled');

-- RewardTransactions
INSERT INTO RewardTransactions (transaction_id, user_id, points_earned, transaction_type, transaction_date) VALUES
(1, 1, 500, 'Admin Bonus', '2026-08-01 09:05:00'),
(2, 2, 150, 'Blueprint Adoption', '2026-09-07 10:00:00'),
(3, 2, 75, 'Blueprint Adoption', '2026-09-30 09:30:00'),
(4, 2, -100, 'Order Discount', '2026-10-02 14:00:00'),
(5, 2, 25, 'Referral', '2026-10-20 11:00:00'),
(6, 3, 50, 'Blueprint Adoption', '2026-09-18 12:00:00'),
(7, 4, 100, 'Blueprint Adoption', '2026-10-02 08:00:00'),
(8, 4, 50, 'Referral', '2026-10-05 09:00:00'),
(9, 5, 75, 'Blueprint Adoption', '2026-10-10 18:00:00'),
(10, 8, 50, 'Blueprint Adoption', '2026-10-12 15:00:00'),
(11, 8, -50, 'Order Discount', '2026-10-30 10:00:00');

-- CSVImports
INSERT INTO CSVImports (import_id, file_name, target_table, upload_date, records_imported) VALUES
(1, 'parts_q4_batch.csv', 'Parts', '2026-11-02 10:00:00', 12),
(2, 'vehicles_import_nov.csv', 'Vehicles', '2026-11-15 14:30:00', 6),
(3, 'shops_import_dec.csv', 'Shops', '2026-12-01 09:15:00', 2);
