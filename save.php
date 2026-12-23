<?php
header('Content-Type: application/json');
header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');

function fail(int $status, string $message): void {
  http_response_code($status);
  echo json_encode(['error' => $message], JSON_UNESCAPED_UNICODE);
  exit;
}

$paths = file_exists(__DIR__ . '/paths.local.php')
    ? require __DIR__ . '/paths.local.php'
    : require __DIR__ . '/paths.php';

$configFile = $paths['config'];
$targets = $paths['config_targets'] ?? [];
$urlKeys = ['ransomware', 'darkweb', 'reverseshell', 'adfailure', 'random'];

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
  if (!file_exists($configFile)) {
    echo '{}';
    exit;
  }
  $json = file_get_contents($configFile);
  if ($json === false) fail(500, 'Config file is not readable');
  echo $json;
  exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail(405, 'Method not allowed');

// CSRF protection: a cross-site page cannot send this content type without a CORS preflight
if (stripos($_SERVER['CONTENT_TYPE'] ?? '', 'application/json') !== 0) {
  fail(415, 'Content-Type must be application/json');
}

$input = file_get_contents('php://input', false, null, 0, 262145);
if (strlen($input) > 262144) fail(413, 'Config too large');

$data = json_decode($input, true);
if (!is_array($data) || !isset($data['global']) || !is_array($data['global'])) {
  fail(400, 'Invalid config');
}

// Scenarios insert config values into HTML, so no value may contain a tag
array_walk_recursive($data, function (&$value) {
  if (is_string($value)) $value = str_replace(['<', '>'], '', $value);
});

$urls = is_array($data['urls'] ?? null) ? array_intersect_key($data['urls'], array_flip($urlKeys)) : [];
if (!$urls && file_exists($configFile)) {
  $existing = json_decode(file_get_contents($configFile), true);
  $urls = $existing['urls'] ?? [];
}
if (!$urls) {
  $chars = 'abcdefghjkmnpqrstuvwxyz23456789';
  foreach ($urlKeys as $key) {
    do {
      $code = '';
      for ($i = 0; $i < 4; $i++) $code .= $chars[random_int(0, strlen($chars) - 1)];
    } while (in_array($code, $urls, true));
    $urls[$key] = $code;
  }
}
foreach ($urls as $code) {
  if (!is_string($code) || !preg_match('/^[A-Za-z0-9_-]{3,32}$/D', $code)) {
    fail(400, 'Code URL invalide : 3 à 32 caractères, lettres, chiffres, - et _ uniquement');
  }
}
if (count(array_unique($urls)) !== count($urls)) fail(400, 'Chaque scénario doit avoir un code URL différent');
$data['urls'] = $urls;

$json = json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
if ($json === false || file_put_contents($configFile, $json, LOCK_EX) === false) {
  fail(500, 'Config file is not writable');
}

foreach ($targets as $t) {
  if (is_dir(dirname($t)) && !copy($configFile, $t)) fail(500, 'Could not update ' . basename(dirname($t)));
}

echo json_encode(['status' => 'ok', 'saved' => date('Y-m-d H:i:s'), 'urls' => $urls]);
