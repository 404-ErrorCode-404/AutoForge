<?php
// FR-07 Automotive Shop Management
require __DIR__ . '/config/db.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $sql = 'SELECT * FROM Shops WHERE 1';
    $args = [];
    if (!empty($_GET['q'])) {
        $sql .= ' AND (shop_name LIKE ? OR owner_name LIKE ? OR address LIKE ?)';
        $args = array_fill(0, 3, "%{$_GET['q']}%");
    }
    $sql .= ' ORDER BY rating DESC, shop_name';
    $st = db()->prepare($sql);
    $st->execute($args);
    json($st->fetchAll());
}

only('POST');
$in = body();
required($in, 'owner_name', 'shop_name', 'address');
$st = db()->prepare('INSERT INTO Shops (owner_name, shop_name, address, contact_phone, rating, services_offered)
                     VALUES (?, ?, ?, ?, ?, ?)');
$st->execute([
    $in['owner_name'],
    $in['shop_name'],
    $in['address'],
    $in['contact_phone'] ?? null,
    $in['rating'] ?? 4.5,
    $in['services_offered'] ?? null,
]);
json(['shop_id' => (int) db()->lastInsertId()], 201);
