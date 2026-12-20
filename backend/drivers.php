<?php
// FR-11 Driver Management
require __DIR__ . '/config/db.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    if (!empty($_GET['mine'])) {
        $user = me();
        $st = db()->prepare('SELECT * FROM Drivers WHERE user_id = ?');
        $st->execute([$user['user_id']]);
        json($st->fetch() ?: null);
    }
    // Admin-added drivers have no account link; self-registered ones show only while in the driver role.
    $sql = "SELECT d.driver_id, d.user_id, d.name, d.license_number, d.experience_years,
                   d.rating, d.daily_fee, d.availability_status, u.username
            FROM Drivers d
            LEFT JOIN Users u ON u.user_id = d.user_id
            WHERE d.user_id IS NULL OR u.role = 'driver'
            ORDER BY d.rating DESC, d.experience_years DESC, d.name";
    json(db()->query($sql)->fetchAll());
}

only('POST');
$in = body();

function license_taken(string $license, ?int $exceptDriverId = null): bool
{
    $st = db()->prepare('SELECT driver_id FROM Drivers WHERE license_number = ?');
    $st->execute([$license]);
    $id = $st->fetchColumn();
    return $id !== false && (int) $id !== $exceptDriverId;
}

switch ($_GET['action'] ?? 'add') {
    case 'add':
        $user = me();
        if ($user['role'] !== 'admin') {
            json(['error' => 'Only an admin can add drivers'], 403);
        }
        required($in, 'name', 'license_number');
        if (license_taken($in['license_number'])) {
            json(['error' => 'License number already registered'], 409);
        }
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

    case 'register':
        $user = me();
        if ($user['role'] === 'admin') {
            json(['error' => 'Admin accounts manage drivers and cannot register as one'], 400);
        }
        required($in, 'name', 'license_number');
        $db = db();
        $st = $db->prepare('SELECT driver_id FROM Drivers WHERE user_id = ?');
        $st->execute([$user['user_id']]);
        $found = $st->fetchColumn();
        $driverId = $found === false ? null : (int) $found;
        if (license_taken($in['license_number'], $driverId)) {
            json(['error' => 'License number already registered'], 409);
        }
        $values = [
            $in['name'],
            $in['license_number'],
            $in['experience_years'] ?? 0,
            $in['daily_fee'] ?? 40.00,
        ];
        $db->beginTransaction();
        if ($driverId !== null) {
            // Returning driver: keep the same profile and driver_id.
            $db->prepare("UPDATE Drivers SET name = ?, license_number = ?, experience_years = ?, daily_fee = ?, availability_status = 'Available' WHERE driver_id = ?")
               ->execute([...$values, $driverId]);
        } else {
            $db->prepare("INSERT INTO Drivers (user_id, name, license_number, experience_years, daily_fee, availability_status) VALUES (?, ?, ?, ?, ?, 'Available')")
               ->execute([$user['user_id'], ...$values]);
            $driverId = (int) $db->lastInsertId();
        }
        $db->prepare("UPDATE Users SET role = 'driver' WHERE user_id = ?")->execute([$user['user_id']]);
        $db->commit();
        json(['driver_id' => $driverId, 'role' => 'driver'], 201);

    case 'deactivate':
        $user = me();
        $st = db()->prepare("UPDATE Users SET role = 'customer' WHERE user_id = ? AND role = 'driver'");
        $st->execute([$user['user_id']]);
        if ($st->rowCount() === 0) {
            json(['error' => 'You are not registered as a driver'], 400);
        }
        // Keep the driver row so switching back reuses the same profile.
        db()->prepare("UPDATE Drivers SET availability_status = 'Off Duty' WHERE user_id = ?")->execute([$user['user_id']]);
        json(['role' => 'customer']);
}

json(['error' => 'Unknown action'], 400);
