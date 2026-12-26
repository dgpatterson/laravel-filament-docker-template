<?php

use Illuminate\Contracts\Console\Kernel;
use Illuminate\Support\Facades\Artisan;
use Symfony\Component\Console\Output\ConsoleOutput;

// Intentionally separate from production Artisan migration commands.
require __DIR__.'/../vendor/autoload.php';

$app = require __DIR__.'/../bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();

$connection = config('database.connections.mysql');
if (getenv('FILAMENTSTACK_LOCAL_DOCKER') !== '1'
    || ! $app->environment('local')
    || $app->configurationIsCached()
    || config('database.default') !== 'mysql'
    || ($connection['driver'] ?? null) !== 'mysql'
    || ($connection['host'] ?? null) !== 'mysql'
    || (string) ($connection['port'] ?? '') !== '3306'
    || ! empty($connection['url'])
    || ! empty($connection['unix_socket'])
    || empty($connection['database'])
    || empty($connection['username'])
    || $connection['username'] === 'root') {
    fwrite(STDERR, "Refusing migration: effective configuration is not the local Compose MySQL service.\n");
    exit(1);
}

exit(Artisan::call(
    'migrate',
    ['--no-interaction' => true],
    new ConsoleOutput
));
