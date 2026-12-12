# AutoForge
## Automotive Customization, Rental and Community Platform

### A Web-Based System for Vehicle Customization, Rental Services, Driver Management, Community Blueprint Sharing, and Automotive Data Management

---

# Project Information

**Project Name:** AutoForge

**Project Type:** Database Management System (DBMS)

**Category:** Automotive Customization and Rental Platform

**Development Approach:** Web-Based Application

**Frontend Technologies:**
- HTML5
- CSS3
- JavaScript

**Backend Technologies:**
- PHP

**Database:**
- MySQL

**Database Connectivity:**
- MySQLi / PDO

---

# Project Overview

AutoForge is a web-based automotive platform that combines vehicle customization, rental services, driver management, community blueprint sharing, and automotive marketplace features into a single system.

Users can browse vehicles, customize them using compatible parts, save custom builds, share customization blueprints with the community, rent vehicles, hire drivers, place customization orders through automotive shops, and earn rewards when other users adopt their published vehicle configurations.

The platform serves as a centralized automotive ecosystem where users can explore vehicle modifications, interact with automotive service providers, and manage transportation requirements.

---

# Problem Statement

Vehicle customization enthusiasts often rely on multiple independent platforms to discover parts, plan modifications, rent vehicles, find drivers, and connect with automotive service providers. There is no unified platform that integrates customization, rental services, community engagement, and automotive data management.

AutoForge solves this problem by providing a centralized platform where users can:

- Discover vehicles and compatible parts.
- Create custom vehicle builds.
- Share modification blueprints.
- Rent vehicles.
- Hire drivers.
- Track trip records.
- Order customization services.
- Earn rewards through community participation.

---

# Objectives

## Primary Objectives

- Develop a centralized automotive platform.
- Support vehicle customization and modification planning.
- Allow users to rent vehicles and hire drivers.
- Facilitate automotive shop management.
- Implement community-based blueprint sharing.
- Demonstrate advanced database design concepts.

## Secondary Objectives

- Create an automotive enthusiast community.
- Support efficient customization workflows.
- Simplify rental and transportation management.
- Encourage user-generated content through reward systems.

---

# Scope of the Project

The project covers:

- Vehicle catalog management
- Vehicle customization
- Automotive parts database
- Community blueprint sharing
- Automotive shops
- Customization orders
- Delivery tracking
- Vehicle rental services
- Driver management
- Trip records
- Reward points system
- Analytics and reporting
- CSV Data Import

The project does not include:

- Online banking integration
- Real-world payment gateways
- Live GPS tracking
- Vehicle sales transactions

---

# Target Users

## Customers

Users who customize vehicles, rent vehicles, or hire drivers.

## Automotive Shops

Businesses that sell parts and offer customization services.

## Drivers

Professional drivers available for vehicle rental services.

## Administrators

Users responsible for maintaining platform data and system operations.

---

# Functional Requirements

## FR-01 User Registration and Authentication

Users shall be able to:

- Register accounts
- Login
- Logout
- Edit profiles
- Manage account settings

---

## FR-02 Vehicle Catalog Management

The system shall maintain:

- Manufacturers
- Vehicle models
- Specifications
- Fuel types
- EV variants

Examples:

- Toyota Supra
- BMW M4
- Tesla Model S

---

## FR-03 Parts Management

The system shall store:

- Engines
- Wheels
- Tires
- Headlights
- Body Kits
- Exhaust Systems
- Suspension Kits
- Braking Systems

Each part shall include:

- Price
- Compatibility
- Brand
- Availability

---

## FR-04 Custom Vehicle Configuration

Users shall be able to:

- Select base vehicles
- Add compatible parts
- Customize appearance
- Save configurations
- Modify configurations

---

## FR-05 Blueprint Sharing System

Users shall be able to:

- Publish vehicle builds
- Share customization blueprints
- Browse community builds
- Clone shared configurations

Each blueprint shall contain:

- Vehicle information
- Installed parts
- Estimated cost
- Creator information

---

## FR-06 Reward Point System

The system shall maintain:

- User reward points
- Blueprint purchases
- Reward transactions
- Discount eligibility

Features:

- Users earn points when others use their blueprints.
- Points can be redeemed for customization discounts.
- Reward history is stored.

---

## FR-07 Automotive Shop Management

The system shall maintain:

- Shop information
- Shop owners
- Services offered
- Part availability
- Customer reviews

---

## FR-08 Customization Order Management

Users shall be able to:

- Place modification orders
- Request installations
- Track order status

Statuses:

- Pending
- Approved
- In Progress
- Completed
- Delivered

---

## FR-09 Delivery Management

The system shall maintain:

- Delivery details
- Shipping addresses
- Tracking status
- Delivery history

---

## FR-10 Vehicle Rental Services

The system shall maintain:

- Rental vehicles
- Vehicle availability
- Rental pricing
- Rental duration
- Rental history

Users shall be able to:

- Search vehicles
- Book rentals
- Extend rentals
- Cancel bookings

---

## FR-11 Driver Management

The system shall store:

- Driver profiles
- License information
- Experience
- Ratings
- Availability

Users shall be able to:

- Hire drivers
- View driver ratings
- Schedule drivers

---

## FR-12 Trip Management

The system shall maintain:

- Trip details
- Rental records
- Driver assignments
- Vehicle usage history
- Start and end dates

---

## FR-13 CSV Data Import

Administrators shall be able to upload CSV files containing:

- Vehicle information
- Parts information
- Shop information

The system shall:

- Read CSV files
- Validate data
- Generate SQL statements
- Insert data automatically

---

## FR-14 Search and Filtering

Users shall search by:

- Manufacturer
- Vehicle model
- Part type
- Shop
- Driver
- Fuel type
- Rental availability

---

## FR-15 Reports and Analytics

Generate reports for:

- Most popular vehicles
- Most installed parts
- Top-rated drivers
- Most active shops
- Rental statistics
- Blueprint popularity
- Reward point activity

---

# Database Design

## Users

- user_id (PK)
- username
- email
- password_hash
- reward_points
- join_date

---

## Manufacturers

- manufacturer_id (PK)
- name
- country

---

## Vehicles

- vehicle_id (PK)
- manufacturer_id (FK)
- model_name
- fuel_type
- vehicle_type

---

## Parts

- part_id (PK)
- name
- category
- brand
- price

---

## Configurations

- configuration_id (PK)
- user_id (FK)
- vehicle_id (FK)
- created_date

---

## ConfigurationParts

- configuration_id (FK)
- part_id (FK)

---

## Blueprints

- blueprint_id (PK)
- configuration_id (FK)
- creator_id (FK)
- download_count

---

## Shops

- shop_id (PK)
- owner_name
- shop_name
- address

---

## Orders

- order_id (PK)
- user_id (FK)
- shop_id (FK)
- order_status
- total_amount

---

## Deliveries

- delivery_id (PK)
- order_id (FK)
- delivery_status
- delivery_date

---

## RentalVehicles

- rental_vehicle_id (PK)
- vehicle_id (FK)
- daily_rate
- availability_status

---

## Drivers

- driver_id (PK)
- name
- license_number
- experience_years
- rating

---

## Rentals

- rental_id (PK)
- user_id (FK)
- rental_vehicle_id (FK)
- driver_id (FK)
- start_date
- end_date

---

## Trips

- trip_id (PK)
- rental_id (FK)
- start_location
- destination
- distance

---

## RewardTransactions

- transaction_id (PK)
- user_id (FK)
- points_earned
- transaction_type
- transaction_date

---

## CSVImports

- import_id (PK)
- file_name
- upload_date
- records_imported

---

# Advanced Database Features

## Views

- PopularBlueprints
- TopDrivers
- ActiveRentalVehicles
- MostInstalledParts

## Stored Procedures

- CreateConfiguration()
- RentVehicle()
- AssignDriver()
- ProcessBlueprintReward()
- ImportCSVData()

## Triggers

- Reward Point Update Trigger
- Order Status Logging Trigger
- Rental History Trigger
- CSV Import Audit Trigger

---

# System Architecture

Client Browser
↓
HTML + CSS + JavaScript
↓
PHP Backend
↓
MySQLi / PDO
↓
MySQL Database

---

# Expected Outcomes

The system will:

- Provide a complete automotive customization platform.
- Support community-driven blueprint sharing.
- Encourage user engagement through rewards.
- Manage rental vehicles and drivers.
- Maintain customization orders and deliveries.
- Demonstrate advanced relational database concepts.
- Showcase SQL queries, triggers, stored procedures, views, and normalization techniques.

---

# Future Enhancements

- Mobile Application
- Vehicle Visualization System
- AI-Based Part Recommendations
- Route Optimization
- GPS Vehicle Tracking
- Predictive Maintenance Suggestions

---

# Conclusion

AutoForge is a comprehensive automotive ecosystem that combines vehicle customization, blueprint sharing, automotive shop management, rental services, driver management, and community engagement within a single platform. By utilizing PHP, MySQL, and direct SQL queries, the project demonstrates advanced DBMS concepts including normalization, relationships, stored procedures, triggers, views, constraints, transaction management, and analytical reporting, making it highly suitable for an undergraduate Database Management Systems course project.

---

# Repository Structure

```
CarBuilder/
├── schema.sql              Database schema, views, and seed structure
├── readme.md
├── frontend/               Complete UI (HTML + CSS + JavaScript)
│   ├── index.html          Landing page with featured rentals, blueprints, shops
│   ├── login.html          Register, sign in, edit profile
│   ├── vehicles.html       Vehicle catalog + add vehicles/manufacturers
│   ├── parts.html          Parts catalog + add parts
│   ├── build.html          Configure a vehicle, save builds, publish blueprints
│   ├── blueprints.html     Browse community builds and adopt them
│   ├── shops.html          Shop directory + register a shop
│   ├── orders.html         Place orders, update status, create deliveries
│   ├── rentals.html        Book rentals, add fleet vehicles, log trips
│   ├── drivers.html        Driver directory + register a driver
│   ├── dashboard.html      Reward points and analytics reports
│   ├── admin.html          CSV import and import log
│   ├── css/style.css
│   └── js/api.js           Shared fetch helpers, navigation, table rendering
└── backend/                One PHP script per feature
    ├── config/db.php       PDO connection and shared JSON helpers
    ├── auth.php            FR-01 Registration and authentication
    ├── vehicles.php        FR-02 Vehicles and manufacturers
    ├── parts.php           FR-03 Parts
    ├── configurations.php  FR-04 Custom builds
    ├── blueprints.php      FR-05 Publish and adopt blueprints
    ├── rewards.php         FR-06 Reward points and redemption
    ├── shops.php           FR-07 Shops
    ├── orders.php          FR-08 Customization orders
    ├── deliveries.php      FR-09 Deliveries
    ├── rentals.php         FR-10 Rental bookings and fleet
    ├── drivers.php         FR-11 Drivers
    ├── trips.php           FR-12 Trip records
    ├── csv_import.php      FR-13 CSV import and import log
    └── reports.php         FR-15 Analytics (FR-14 search is built into each list endpoint)
```

# Running Locally

1. Create the database:

   ```bash
   mysql -u root -p < schema.sql
   ```

2. Set your MySQL credentials in `backend/config/db.php` (defaults: host `127.0.0.1`,
   database `autoforge_db`, user `root`, empty password). Optional environment
   overrides: `AUTOFORGE_DSN`, `AUTOFORGE_USER`, `AUTOFORGE_PASS`.

3. Serve the `CarBuilder` folder as the document root:

   ```bash
   php -S localhost:8000
   ```

   Open <http://localhost:8000/frontend/>. With XAMPP, place the folder in `htdocs`
   and open `http://localhost/CarBuilder/frontend/`.

4. Register an account, add a manufacturer and vehicle, then try a build.

# API Convention

Each backend script answers JSON. `GET` returns lists (filter with query parameters
such as `?q=`, `?category=`, `?fuel_type=`), `POST` creates records using a JSON body.
Features with extra actions use `?action=`, for example `auth.php?action=login`,
`blueprints.php?action=adopt`, `orders.php?action=status`, `rentals.php?action=cancel`.
Sessions carry the logged-in user, so requests must be same-origin from the frontend.

# CSV Import

Upload a CSV whose first row is a header. Recognised columns:

- **Vehicles:** manufacturer_id, model_name, year, base_price, fuel_type, vehicle_type, base_hp, base_torque, top_speed, zero_to_sixty, image_url
- **Parts:** name, category, brand, price, hp_boost, torque_boost, handling_boost, weight_delta, compatibility_type, stock_quantity, image_url
- **Shops:** owner_name, shop_name, address, contact_phone, rating, services_offered