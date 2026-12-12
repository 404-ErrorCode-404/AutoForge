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

function json(mixed $data, int $status = 200): never
{
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

set_exception_handler(fn(Throwable $e) => json(['error' => $e->getMessage()], 500));

function body(): array
{
    return json_decode(file_get_contents('php://input'), true) ?: [];
}

function only(string $method): void
{
    if ($_SERVER['REQUEST_METHOD'] !== $method) {
        json(['error' => 'Method not allowed'], 405);
    }
}

function me(): array
{
    if (empty($_SESSION['user_id'])) {
        json(['error' => 'Login required'], 401);
    }
    $st = db()->prepare('SELECT user_id, username, email, reward_points, role FROM Users WHERE user_id = ?');
    $st->execute([$_SESSION['user_id']]);
    return $st->fetch() ?: json(['error' => 'Login required'], 401);
}

function required(array $in, string ...$keys): void
{
    foreach ($keys as $key) {
        if (!isset($in[$key]) || $in[$key] === '') {
            json(['error' => "$key is required"], 400);
        }
    }
}
