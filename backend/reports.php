<?php
// FR-15 Reports and Analytics
require __DIR__ . '/config/db.php';
only('GET');

json([
    'popular_vehicles' => db()->query('
        SELECT v.vehicle_id, v.model_name, m.name AS manufacturer, COUNT(c.configuration_id) AS builds
        FROM Vehicles v
        JOIN Manufacturers m ON m.manufacturer_id = v.manufacturer_id
        LEFT JOIN Configurations c ON c.vehicle_id = v.vehicle_id
        GROUP BY v.vehicle_id, v.model_name, m.name
        ORDER BY builds DESC, v.model_name
        LIMIT 10')->fetchAll(),

    'most_installed_parts' => db()->query(
        'SELECT * FROM MostInstalledParts LIMIT 10')->fetchAll(),

    'top_drivers' => db()->query(
        'SELECT * FROM TopDrivers LIMIT 10')->fetchAll(),

    'active_shops' => db()->query('
        SELECT s.shop_id, s.shop_name, s.rating,
               COUNT(o.order_id) AS orders,
               COALESCE(SUM(o.total_amount), 0) AS revenue
        FROM Shops s
        LEFT JOIN Orders o ON o.shop_id = s.shop_id
        GROUP BY s.shop_id, s.shop_name, s.rating
        ORDER BY revenue DESC
        LIMIT 10')->fetchAll(),

    'rental_stats' => db()->query('
        SELECT rental_status, COUNT(*) AS rentals, COALESCE(SUM(total_cost), 0) AS revenue
        FROM Rentals
        GROUP BY rental_status')->fetchAll(),

    'blueprint_popularity' => db()->query(
        'SELECT * FROM PopularBlueprints LIMIT 10')->fetchAll(),

    'reward_activity' => db()->query('
        SELECT transaction_type, COUNT(*) AS transactions, SUM(points_earned) AS points
        FROM RewardTransactions
        GROUP BY transaction_type')->fetchAll(),
]);
