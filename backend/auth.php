<?php
// FR-01 User Registration and Authentication
require __DIR__ . '/config/db.php';

$action = $_GET['action'] ?? 'me';

if ($action === 'me') {
    $user = me();
    json($user);
}

only('POST');
$in = body();

switch ($action) {
    case 'register':
        required($in, 'username', 'email', 'password');
        $st = db()->prepare('INSERT INTO Users (username, email, password_hash) VALUES (?, ?, ?)');
        $st->execute([$in['username'], $in['email'], password_hash($in['password'], PASSWORD_DEFAULT)]);
        $_SESSION['user_id'] = (int) db()->lastInsertId();
        json(['user_id' => $_SESSION['user_id']], 201);

    case 'login':
        required($in, 'username', 'password');
        $st = db()->prepare('SELECT user_id, password_hash FROM Users WHERE username = ? OR email = ?');
        $st->execute([$in['username'], $in['username']]);
        $user = $st->fetch();
        if (!$user || !password_verify($in['password'], $user['password_hash'])) {
            json(['error' => 'Wrong username or password'], 401);
        }
        $_SESSION['user_id'] = (int) $user['user_id'];
        json(['user_id' => $user['user_id']]);

    case 'logout':
        session_destroy();
        json(['ok' => true]);

    case 'update':
        $user = me();
        $st = db()->prepare('UPDATE Users SET username = ?, email = ? WHERE user_id = ?');
        $st->execute([
            $in['username'] ?? $user['username'],
            $in['email'] ?? $user['email'],
            $user['user_id'],
        ]);
        json(['ok' => true]);
}

json(['error' => 'Unknown action'], 400);
