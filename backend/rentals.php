<?php
// FR-10 Vehicle Rental Services
require __DIR__ . '/config/db.php';

// Public home page shows the rental fleet, so this view is readable without signing in.
if ($_SERVER['REQUEST_METHOD'] === 'GET' && ($_GET['resource'] ?? '') === 'vehicles') {
    json(db()->query('SELECT * FROM ActiveRentalVehicles')->fetchAll());
}

$user = me();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $st = db()->prepare('SELECT r.*, v.model_name, m.name AS manufacturer, rv.license_plate, d.name AS driver_name
                         FROM Rentals r
                         JOIN RentalVehicles rv ON rv.rental_vehicle_id = r.rental_vehicle_id
                         JOIN Vehicles v ON v.vehicle_id = rv.vehicle_id
                         JOIN Manufacturers m ON m.manufacturer_id = v.manufacturer_id
                         LEFT JOIN Drivers d ON d.driver_id = r.driver_id
                         WHERE r.user_id = ?
                         ORDER BY r.created_at DESC');
    $st->execute([$user['user_id']]);
    json($st->fetchAll());
}

only('POST');
$in = body();

if (($_GET['action'] ?? '') === 'vehicle') {
    required($in, 'vehicle_id', 'license_plate', 'daily_rate');
    $st = db()->prepare('INSERT INTO RentalVehicles (vehicle_id, license_plate, daily_rate) VALUES (?, ?, ?)');
    $st->execute([$in['vehicle_id'], $in['license_plate'], $in['daily_rate']]);
    json(['rental_vehicle_id' => (int) db()->lastInsertId()], 201);
}

if (($_GET['action'] ?? '') === 'cancel') {
    required($in, 'rental_id');
    $db = db();
    $db->beginTransaction();
    $st = $db->prepare('SELECT * FROM Rentals WHERE rental_id = ? AND user_id = ? FOR UPDATE');
    $st->execute([$in['rental_id'], $user['user_id']]);
    $rental = $st->fetch();
    if (!$rental || $rental['rental_status'] !== 'Active') {
        $db->rollBack();
        json(['error' => 'Active rental not found'], 404);
    }
    $db->prepare("UPDATE Rentals SET rental_status = 'Cancelled' WHERE rental_id = ?")
       ->execute([$rental['rental_id']]);
    $db->prepare("UPDATE RentalVehicles SET availability_status = 'Available' WHERE rental_vehicle_id = ?")
       ->execute([$rental['rental_vehicle_id']]);
    if ($rental['driver_id']) {
        $db->prepare("UPDATE Drivers SET availability_status = 'Available' WHERE driver_id = ?")
           ->execute([$rental['driver_id']]);
    }
    $db->commit();
    json(['ok' => true]);
}

required($in, 'rental_vehicle_id', 'start_date', 'end_date');

$st = db()->prepare('SELECT daily_rate FROM RentalVehicles
                     WHERE rental_vehicle_id = ? AND availability_status = \'Available\'');
$st->execute([$in['rental_vehicle_id']]);
$vehicle = $st->fetch() ?: json(['error' => 'Vehicle is not available'], 400);

$driverFee = 0.0;
if (!empty($in['driver_id'])) {
    $st = db()->prepare("SELECT daily_fee FROM Drivers WHERE driver_id = ? AND availability_status = 'Available'");
    $st->execute([$in['driver_id']]);
    $driver = $st->fetch() ?: json(['error' => 'Driver is not available'], 400);
    $driverFee = (float) $driver['daily_fee'];
}

$days = max(1, (int) ceil((strtotime($in['end_date']) - strtotime($in['start_date'])) / 86400));
$total = $days * ((float) $vehicle['daily_rate'] + $driverFee);

$db = db();
$db->beginTransaction();
$st = $db->prepare('INSERT INTO Rentals (user_id, rental_vehicle_id, driver_id, start_date, end_date, total_cost)
                    VALUES (?, ?, ?, ?, ?, ?)');
$st->execute([
    $user['user_id'],
    $in['rental_vehicle_id'],
    $in['driver_id'] ?: null,
    $in['start_date'],
    $in['end_date'],
    $total,
]);
$rentalId = (int) $db->lastInsertId();

$db->prepare("UPDATE RentalVehicles SET availability_status = 'Rented' WHERE rental_vehicle_id = ?")
   ->execute([$in['rental_vehicle_id']]);
if (!empty($in['driver_id'])) {
    $db->prepare("UPDATE Drivers SET availability_status = 'On Trip' WHERE driver_id = ?")
       ->execute([$in['driver_id']]);
}
$db->commit();

json(['rental_id' => $rentalId, 'days' => $days, 'total_cost' => $total], 201);
