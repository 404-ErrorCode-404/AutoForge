<?php
// FR-09 Delivery Management
require __DIR__ . '/config/db.php';
$user = me();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $sql = 'SELECT d.*, o.total_amount
            FROM Deliveries d
            JOIN Orders o ON o.order_id = d.order_id
            WHERE o.user_id = ?';
    $args = [$user['user_id']];
    if (!empty($_GET['order_id'])) {
        $sql .= ' AND d.order_id = ?';
        $args[] = $_GET['order_id'];
    }
    $sql .= ' ORDER BY d.delivery_id DESC';
    $st = db()->prepare($sql);
    $st->execute($args);
    json($st->fetchAll());
}

only('POST');
$in = body();
required($in, 'order_id', 'delivery_address');

$st = db()->prepare('SELECT order_id FROM Orders WHERE order_id = ? AND user_id = ?');
$st->execute([$in['order_id'], $user['user_id']]);
if (!$st->fetch()) {
    json(['error' => 'Order not found'], 404);
}

$st = db()->prepare('INSERT INTO Deliveries (order_id, delivery_address, tracking_number)
                     VALUES (?, ?, ?)');
$st->execute([
    $in['order_id'],
    $in['delivery_address'],
    $in['tracking_number'] ?? 'AF-' . strtoupper(bin2hex(random_bytes(3))),
]);
json(['delivery_id' => (int) db()->lastInsertId()], 201);
