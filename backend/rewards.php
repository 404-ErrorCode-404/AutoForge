<?php
// FR-06 Reward Point System
require __DIR__ . '/config/db.php';
$user = me();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $st = db()->prepare('SELECT * FROM RewardTransactions WHERE user_id = ? ORDER BY transaction_date DESC');
    $st->execute([$user['user_id']]);
    json(['balance' => (int) $user['reward_points'], 'history' => $st->fetchAll()]);
}

only('POST');
$in = body();
required($in, 'points');

$points = (int) $in['points'];
$balance = (int) $user['reward_points'];
if ($points <= 0 || $points > $balance) {
    json(['error' => "You can redeem between 1 and $balance points"], 400);
}

// 100 points = $1 discount.
$discount = $points / 100;

$db = db();
$db->beginTransaction();
$db->prepare('UPDATE Users SET reward_points = reward_points - ? WHERE user_id = ?')
   ->execute([$points, $user['user_id']]);
$db->prepare('INSERT INTO RewardTransactions (user_id, points_earned, transaction_type) VALUES (?, ?, ?)')
   ->execute([$user['user_id'], -$points, 'Order Discount']);
$db->commit();

json(['redeemed' => $points, 'discount' => $discount, 'balance' => $balance - $points]);
