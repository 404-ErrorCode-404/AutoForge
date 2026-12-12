<?php
// FR-13 CSV Data Import
require __DIR__ . '/config/db.php';
me();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    json(db()->query('SELECT * FROM CSVImports ORDER BY upload_date DESC')->fetchAll());
}

only('POST');

// shortcut: any logged-in user can import, add an admin role check before submission.
$target = $_GET['target'] ?? $_POST['target'] ?? '';
$tables = [
    'vehicles' => ['table' => 'Vehicles', 'columns' => [
        'manufacturer_id', 'model_name', 'year', 'base_price', 'fuel_type', 'vehicle_type',
        'base_hp', 'base_torque', 'top_speed', 'zero_to_sixty', 'image_url',
    ]],
    'parts' => ['table' => 'Parts', 'columns' => [
        'name', 'category', 'brand', 'price', 'hp_boost', 'torque_boost', 'handling_boost',
        'weight_delta', 'compatibility_type', 'stock_quantity', 'image_url',
    ]],
    'shops' => ['table' => 'Shops', 'columns' => [
        'owner_name', 'shop_name', 'address', 'contact_phone', 'rating', 'services_offered',
    ]],
];
if (!isset($tables[$target])) {
    json(['error' => 'target must be vehicles, parts or shops'], 400);
}
if (empty($_FILES['file']['tmp_name'])) {
    json(['error' => 'CSV file required'], 400);
}

$handle = fopen($_FILES['file']['tmp_name'], 'r');
$header = array_map(fn($h) => strtolower(trim((string) $h)), fgetcsv($handle) ?: []);
$columns = array_values(array_intersect($tables[$target]['columns'], $header));
if (!$columns) {
    json(['error' => 'CSV header has no recognised columns'], 400);
}
$index = array_flip($header);
$marks = implode(',', array_fill(0, count($columns), '?'));

$db = db();
$db->beginTransaction();
$insert = $db->prepare("INSERT INTO {$tables[$target]['table']} (" . implode(',', $columns) . ") VALUES ($marks)");
$count = 0;
try {
    while (($row = fgetcsv($handle)) !== false) {
        if (count(array_filter($row, fn($v) => trim((string) $v) !== '')) === 0) {
            continue; // skip blank lines
        }
        $values = [];
        foreach ($columns as $column) {
            $values[] = $row[$index[$column]] ?? null;
        }
        $insert->execute($values);
        $count++;
    }
    $db->prepare('INSERT INTO CSVImports (file_name, target_table, records_imported) VALUES (?, ?, ?)')
       ->execute([$_FILES['file']['name'], $tables[$target]['table'], $count]);
    $db->commit();
} catch (Throwable $e) {
    $db->rollBack();
    throw $e;
}

json(['imported' => $count, 'target' => $tables[$target]['table']], 201);
