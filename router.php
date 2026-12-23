<?php
header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-store, no-cache, must-revalidate');
header('X-Robots-Tag: noindex, nofollow, nosnippet, noarchive');
header('X-Content-Type-Options: nosniff');

function notFound(): void {
  http_response_code(404);
  echo '<!DOCTYPE html><html><head><title>404</title></head><body><h1>404 Not Found</h1></body></html>';
  exit;
}

$paths = file_exists(__DIR__ . '/paths.local.php')
    ? require __DIR__ . '/paths.local.php'
    : require __DIR__ . '/paths.php';

$scenarios = $paths['scenarios'];
$cfg = file_exists($paths['config']) ? json_decode(file_get_contents($paths['config']), true) : [];
$urls = $cfg['urls'] ?? [];
$uri = trim((string) parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH), '/');

// Only browsers that opened a valid scenario URL get the config, and never the URL codes
if ($uri === 'config.json') {
  if (!in_array($_COOKIE['ccg'] ?? null, $urls, true)) notFound();
  unset($cfg['urls']);
  header('Content-Type: application/json');
  echo json_encode($cfg, JSON_UNESCAPED_UNICODE);
  exit;
}

$key = array_search($uri, $urls, true);
if ($uri === '' || $key === false) notFound();
if ($key === 'random') $key = array_rand($scenarios);

$file = $scenarios[$key] ?? null;
if (!$file || !file_exists($file)) notFound();

setcookie('ccg', $uri, [
  'path'     => '/',
  'httponly' => true,
  'samesite' => 'Lax',
  'secure'   => !empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off'
]);
readfile($file);
