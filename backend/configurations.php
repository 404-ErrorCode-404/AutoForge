<?php
// FR-04 Custom Vehicle Configuration
require __DIR__ . '/config/db.php';
$user = me();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    if (!empty($_GET['id'])) {
        $st = db()->prepare('SELECT c.*, v.model_name, v.base_price, m.name AS manufacturer
                             FROM Configurations c
                             JOIN Vehicles v ON v.vehicle_id = c.vehicle_id
                             JOIN Manufacturers m ON m.manufacturer_id = v.manufacturer_id
                             WHERE c.configuration_id = ? AND c.user_id = ?');
        $st->execute([$_GET['id'], $user['user_id']]);
        $config = $st->fetch() ?: json(['error' => 'Configuration not found'], 404);

        $st = db()->prepare('SELECT p.* FROM Parts p
                             JOIN ConfigurationParts cp ON cp.part_id = p.part_id
                             WHERE cp.configuration_id = ?');
        $st->execute([$_GET['id']]);
        $config['parts'] = $st->fetchAll();
        json($config);
    }

    $st = db()->prepare('SELECT c.configuration_id, c.build_name, c.total_cost, c.created_date,
                                v.model_name, m.name AS manufacturer,
                                (SELECT COUNT(*) FROM ConfigurationParts cp
                                 WHERE cp.configuration_id = c.configuration_id) AS part_count
                         FROM Configurations c
                         JOIN Vehicles v ON v.vehicle_id = c.vehicle_id
                         JOIN Manufacturers m ON m.manufacturer_id = v.manufacturer_id
                         WHERE c.user_id = ?
                         ORDER BY c.created_date DESC');
    $st->execute([$user['user_id']]);
    json($st->fetchAll());
}

only('POST');
$in = body();
required($in, 'vehicle_id', 'build_name');

$st = db()->prepare('SELECT base_price FROM Vehicles WHERE vehicle_id = ?');
$st->execute([$in['vehicle_id']]);
$vehicle = $st->fetch() ?: json(['error' => 'Unknown vehicle'], 404);

$ids = array_values(array_unique(array_map('intval', (array) ($in['part_ids'] ?? []))));
$parts = [];
if ($ids) {
    $marks = implode(',', array_fill(0, count($ids), '?'));
    $st = db()->prepare("SELECT part_id, price FROM Parts WHERE part_id IN ($marks)");
    $st->execute($ids);
    $parts = $st->fetchAll();
}

$cost = (float) $vehicle['base_price'];
foreach ($parts as $part) {
    $cost += (float) $part['price'];
}

$db = db();
$db->beginTransaction();
$st = $db->prepare('INSERT INTO Configurations
    (user_id, vehicle_id, build_name, paint_color, finish_type, total_cost)
    VALUES (?, ?, ?, ?, ?, ?)');
$st->execute([
    $user['user_id'],
    $in['vehicle_id'],
    $in['build_name'],
    $in['paint_color'] ?? '#FF3E3E',
    $in['finish_type'] ?? 'Glossy',
    $cost,
]);
$configurationId = (int) $db->lastInsertId();

$st = $db->prepare('INSERT INTO ConfigurationParts (configuration_id, part_id) VALUES (?, ?)');
foreach ($parts as $part) {
    $st->execute([$configurationId, $part['part_id']]);
}
$db->commit();

json(['configuration_id' => $configurationId, 'total_cost' => $cost], 201);
