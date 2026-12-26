<?php

namespace Tests;

use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use LogicException;

abstract class TestCase extends BaseTestCase
{
    public function createApplication()
    {
        $app = parent::createApplication();

        // Called before RefreshDatabase can migrate anything. A test run must
        // never target a persistent development, shared or production database.
        $config = $app['config'];
        if ($app->configurationIsCached()
            || ! $app->environment('testing')
            || $config->get('database.default') !== 'sqlite'
            || $config->get('database.connections.sqlite.database') !== ':memory:'
            || ! empty($config->get('database.connections.sqlite.url'))) {
            throw new LogicException('Tests require an uncached, in-memory SQLite database.');
        }

        return $app;
    }
}
