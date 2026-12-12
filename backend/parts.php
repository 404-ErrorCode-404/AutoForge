<?php
// FR-03 Parts Management
require __DIR__ . '/config/db.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $sql = 'SELECT * FROM Parts WHERE 1';
    $args = [];
    if (!empty($_GET['q'])) {
        $sql .= ' AND (name LIKE ? OR brand LIKE ?)';
        $args[] = "%{$_GET['q']}%";
        $args[] = "%{$_GET['q']}%";
    }
    if (!empty($_GET['category'])) {
        $sql .= ' AND category = ?';
        $args[] = $_GET['category'];
    }
    $sql .= ' ORDER BY category, price';
    $st = db()->prepare($sql);
    $st->execute($args);
    json($st->fetchAll());
}

only('POST');
$in = body();
required($in, 'name', 'category', 'brand', 'price');
$st = db()->prepare('INSERT INTO Parts
    (name, category, brand, price, hp_boost, torque_boost, handling_boost, weight_delta, compatibility_type, stock_quantity, image_url)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)');
$st->execute([
    $in['name'],
    $in['category'],
    $in['brand'],
    $in['price'],
    $in['hp_boost'] ?? 0,
    $in['torque_boost'] ?? 0,
    $in['handling_boost'] ?? 0,
    $in['weight_delta'] ?? 0,
    $in['compatibility_type'] ?? 'Universal',
    $in['stock_quantity'] ?? 50,
    $in['image_url'] ?? null,
]);
json(['part_id' => (int) db()->lastInsertId()], 201);
