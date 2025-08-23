<?php

header('Content-Type: application/json');

function verifyDiscordSignature($signature, $timestamp, $body, $publicKey) {
    $message = $timestamp . $body;

    try {
        $binarySignature = hex2bin($signature);
        $binaryPublicKey = hex2bin($publicKey);

        return sodium_crypto_sign_verify_detached($binarySignature, $message, $binaryPublicKey);
    } catch (Exception $e) {
        return false;
    }
}

$publicKey = getenv('DISCORD_PUBLIC_KEY');
if (!$publicKey) {
    http_response_code(500);
    echo json_encode(['error' => 'Missing DISCORD_PUBLIC_KEY environment variable']);
    exit;
}

$signature = $_SERVER['HTTP_X_SIGNATURE_ED25519'] ?? '';
$timestamp = $_SERVER['HTTP_X_SIGNATURE_TIMESTAMP'] ?? '';

if (!$signature || !$timestamp) {
    http_response_code(401);
    echo json_encode(['error' => 'Missing signature headers']);
    exit;
}

$body = file_get_contents('php://input');

if (!verifyDiscordSignature($signature, $timestamp, $body, $publicKey)) {
    http_response_code(401);
    echo json_encode(['error' => 'Invalid signature']);
    exit;
}

$payload = json_decode($body, true);

if ($payload['type'] === 1) { // PING
    echo json_encode(['type' => 1]); // PONG
    exit;
}

if ($payload['type'] === 2) { // APPLICATION_COMMAND
    $commandName = $payload['data']['name'];

    switch ($commandName) {
        case 'ping':
            echo json_encode([
                'type' => 4, // CHANNEL_MESSAGE_WITH_SOURCE
                'data' => [
                    'content' => 'Pong! 🏓'
                ]
            ]);
            exit;

        default:
            echo json_encode([
                'type' => 4, // CHANNEL_MESSAGE_WITH_SOURCE
                'data' => [
                    'content' => 'Unknown command: ' . $commandName
                ]
            ]);
            exit;
    }
}

echo json_encode(['error' => 'Unhandled interaction type']);
?>
