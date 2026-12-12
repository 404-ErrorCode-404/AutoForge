<?php
// FR-12 Trip Management
require __DIR__ . '/config/db.php';
$user = me();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $st = db()->prepare('SELECT t.*, r.start_date, r.end_date, v.model_name
                         FROM Trips t
                         JOIN Rentals r ON r.rental_id = t.rental_id
                         JOIN RentalVehicles rv ON rv.rental_vehicle_id = r.rental_vehicle_id
                         JOIN Vehicles v ON v.vehicle_id = rv.vehicle_id
                         WHERE r.user_id = ?
                         ORDER BY t.trip_id DESC');
    $st->execute([$user['user_id']]);
    json($st->fetchAll());
}

only('POST');
$in = body();
required($in, 'rental_id', 'start_location', 'destination', 'distance');

$st = db()->prepare('SELECT rental_id FROM Rentals WHERE rental_id = ? AND user_id = ?');
$st->execute([$in['rental_id'], $user['user_id']]);
if (!$st->fetch()) {
    json(['error' => 'Rental not found'], 404);
}

$st = db()->prepare('INSERT INTO Trips (rental_id, start_location, destination, distance, trip_status)
                     VALUES (?, ?, ?, ?, ?)');
$st->execute([
    $in['rental_id'],
    $in['start_location'],
    $in['destination'],
    $in['distance'],
    $in['trip_status'] ?? 'Scheduled',
]);
json(['trip_id' => (int) db()->lastInsertId()], 201);
