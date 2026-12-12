<?php
// FR-08 Customization Order Management
require __DIR__ . '/config/db.php';
$user = me();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $st = db()->prepare('SELECT o.*, s.shop_name, c.build_name
                         FROM Orders o
                         JOIN Shops s ON s.shop_id = o.shop_id
                         LEFT JOIN Configurations c ON c.configuration_id = o.configuration_id
                         WHERE o.user_id = ?
                         ORDER BY o.created_at DESC');
    $st->execute([$user['user_id']]);
    json($st->fetchAll());
}

only('POST');
$in = body();

if (($_GET['action'] ?? '') === 'status') {
    required($in, 'order_id', 'order_status');
    $allowed = ['Pending', 'Approved', 'In Progress', 'Completed', 'Delivered'];
    if (!in_array($in['order_status'], $allowed, true)) {
        json(['error' => 'Invalid status'], 400);
    }
    $st = db()->prepare('UPDATE Orders SET order_status = ? WHERE order_id = ? AND user_id = ?');
    $st->execute([$in['order_status'], $in['order_id'], $user['user_id']]);
    json(['ok' => true]);
}

required($in, 'shop_id', 'total_amount');
$st = db()->prepare('INSERT INTO Orders (user_id, shop_id, configuration_id, total_amount)
                     VALUES (?, ?, ?, ?)');
$st->execute([
    $user['user_id'],
    $in['shop_id'],
    $in['configuration_id'] ?: null,
    $in['total_amount'],
]);
json(['order_id' => (int) db()->lastInsertId()], 201);
