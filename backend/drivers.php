<?php
// FR-11 Driver Management
require __DIR__ . '/config/db.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    json(db()->query('SELECT * FROM TopDrivers')->fetchAll());
}

only('POST');
$in = body();
required($in, 'name', 'license_number');

$st = db()->prepare('INSERT INTO Drivers (name, license_number, experience_years, rating, daily_fee, availability_status)
                     VALUES (?, ?, ?, ?, ?, ?)');
$st->execute([
    $in['name'],
    $in['license_number'],
    $in['experience_years'] ?? 0,
    $in['rating'] ?? 5.0,
    $in['daily_fee'] ?? 40.00,
    $in['availability_status'] ?? 'Available',
]);
json(['driver_id' => (int) db()->lastInsertId()], 201);
