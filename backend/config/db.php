<?php
declare(strict_types=1);

// Shared setup for every backend feature script.
session_start();
header('Content-Type: application/json; charset=utf-8');

// Real credentials live in config/db.local.php (gitignored) so they never reach git.
function db_config(): array
{
    $config = [
        'host' => '127.0.0.1',
        'port' => 3306,
        'name' => 'autoforge_db',
        'user' => 'root',
        'pass' => '',
    ];
    $local = __DIR__ . '/db.local.php';
    if (is_file($local)) {
        $config = array_merge($config, require $local);
    }
    return $config;
}

function db(): PDO
{
    static $pdo;
    $config = db_config();
    // Environment overrides keep tests and non-default MySQL ports working.
    $dsn = getenv('AUTOFORGE_DSN') ?: sprintf(
        'mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4',
        $config['host'],
        $config['port'],
        $config['name'],
    );
    return $pdo ??= new PDO(
        $dsn,
        getenv('AUTOFORGE_USER') ?: $config['user'],
        getenv('AUTOFORGE_PASS') ?: $config['pass'],
        [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ],
    );
}
