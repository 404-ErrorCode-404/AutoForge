<?php
// FR-05 Blueprint Sharing System
require __DIR__ . '/config/db.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    if (!empty($_GET['id'])) {
        $st = db()->prepare('SELECT * FROM PopularBlueprints WHERE blueprint_id = ?');
        $st->execute([$_GET['id']]);
        $blueprint = $st->fetch() ?: json(['error' => 'Blueprint not found'], 404);

        $st = db()->prepare('SELECT p.* FROM Parts p
                             JOIN ConfigurationParts cp ON cp.part_id = p.part_id
                             JOIN Blueprints b ON b.configuration_id = cp.configuration_id
                             WHERE b.blueprint_id = ?');
        $st->execute([$_GET['id']]);
        $blueprint['parts'] = $st->fetchAll();
        json($blueprint);
    }
    json(db()->query('SELECT * FROM PopularBlueprints')->fetchAll());
}

only('POST');
$user = me();
$in = body();

switch ($_GET['action'] ?? 'publish') {
    case 'publish':
        required($in, 'configuration_id', 'title');
        $st = db()->prepare('SELECT configuration_id FROM Configurations WHERE configuration_id = ? AND user_id = ?');
        $st->execute([$in['configuration_id'], $user['user_id']]);
        if (!$st->fetch()) {
            json(['error' => 'You can only publish your own build'], 403);
        }
        $st = db()->prepare('INSERT INTO Blueprints (configuration_id, creator_id, title, description, points_reward)
                             VALUES (?, ?, ?, ?, ?)');
        $st->execute([
            $in['configuration_id'],
            $user['user_id'],
            $in['title'],
            $in['description'] ?? '',
            $in['points_reward'] ?? 50,
        ]);
        json(['blueprint_id' => (int) db()->lastInsertId()], 201);

    case 'adopt':
        required($in, 'blueprint_id');
        $db = db();
        $db->beginTransaction();

        $st = $db->prepare('SELECT * FROM Blueprints WHERE blueprint_id = ? FOR UPDATE');
        $st->execute([$in['blueprint_id']]);
        $blueprint = $st->fetch();
        if (!$blueprint) {
            $db->rollBack();
            json(['error' => 'Blueprint not found'], 404);
        }

        $st = $db->prepare('SELECT * FROM Configurations WHERE configuration_id = ?');
        $st->execute([$blueprint['configuration_id']]);
        $source = $st->fetch();

        $st = $db->prepare('INSERT INTO Configurations
            (user_id, vehicle_id, build_name, paint_color, finish_type, total_cost)
            VALUES (?, ?, ?, ?, ?, ?)');
        $st->execute([
            $user['user_id'],
            $source['vehicle_id'],
            "{$source['build_name']} (blueprint #{$blueprint['blueprint_id']})",
            $source['paint_color'],
            $source['finish_type'],
            $source['total_cost'],
        ]);
        $newId = (int) $db->lastInsertId();

        $db->prepare('INSERT INTO ConfigurationParts (configuration_id, part_id)
                      SELECT ?, part_id FROM ConfigurationParts WHERE configuration_id = ?')
           ->execute([$newId, $source['configuration_id']]);

        $db->prepare('UPDATE Blueprints SET download_count = download_count + 1 WHERE blueprint_id = ?')
           ->execute([$blueprint['blueprint_id']]);

        if ((int) $blueprint['creator_id'] !== (int) $user['user_id']) {
            $db->prepare('UPDATE Users SET reward_points = reward_points + ? WHERE user_id = ?')
               ->execute([$blueprint['points_reward'], $blueprint['creator_id']]);
            $db->prepare('INSERT INTO RewardTransactions (user_id, points_earned, transaction_type) VALUES (?, ?, ?)')
               ->execute([$blueprint['creator_id'], $blueprint['points_reward'], 'Blueprint Adoption']);
        }

        $db->commit();
        json(['configuration_id' => $newId, 'points_awarded' => (int) $blueprint['points_reward']], 201);
}

json(['error' => 'Unknown action'], 400);
