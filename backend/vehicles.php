<?php
// FR-02 Vehicle Catalog Management (vehicles + manufacturers)
require __DIR__ . '/config/db.php';

if (($_GET['resource'] ?? '') === 'manufacturers') {
    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        json(db()->query('SELECT * FROM Manufacturers ORDER BY name')->fetchAll());
    }
    only('POST');
    $in = body();
    required($in, 'name', 'country');
    $st = db()->prepare('INSERT INTO Manufacturers (name, country) VALUES (?, ?)');
    $st->execute([$in['name'], $in['country']]);
    json(['manufacturer_id' => (int) db()->lastInsertId()], 201);
}

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $sql = 'SELECT v.*, m.name AS manufacturer
            FROM Vehicles v JOIN Manufacturers m ON m.manufacturer_id = v.manufacturer_id
            WHERE 1';
    $args = [];
    if (!empty($_GET['q'])) {
        $sql .= ' AND v.model_name LIKE ?';
        $args[] = "%{$_GET['q']}%";
    }
    if (!empty($_GET['fuel_type'])) {
        $sql .= ' AND v.fuel_type = ?';
        $args[] = $_GET['fuel_type'];
    }
    $sql .= ' ORDER BY m.name, v.model_name';
    $st = db()->prepare($sql);
    $st->execute($args);
    json($st->fetchAll());
}

only('POST');
$in = body();
required($in, 'manufacturer_id', 'model_name', 'base_price', 'fuel_type', 'vehicle_type');
$st = db()->prepare('INSERT INTO Vehicles
    (manufacturer_id, model_name, year, base_price, fuel_type, vehicle_type, base_hp, base_torque, top_speed, zero_to_sixty, image_url)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)');
$st->execute([
    $in['manufacturer_id'],
    $in['model_name'],
    $in['year'] ?? 2024,
    $in['base_price'],
    $in['fuel_type'],
    $in['vehicle_type'],
    $in['base_hp'] ?? 0,
    $in['base_torque'] ?? 0,
    $in['top_speed'] ?? 0,
    $in['zero_to_sixty'] ?? 0,
    $in['image_url'] ?? null,
]);
json(['vehicle_id' => (int) db()->lastInsertId()], 201);
