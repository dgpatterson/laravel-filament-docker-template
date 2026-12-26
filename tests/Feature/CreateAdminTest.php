<?php

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;

uses(RefreshDatabase::class);

function createAdminPrompt(string $password, ?string $confirmation = null)
{
    return test()->artisan('filamentstack:make-admin')
        ->expectsQuestion('Name', 'Local Admin')
        ->expectsQuestion('Email address', 'admin@example.test')
        ->expectsQuestion('Password (at least 12 characters)', $password)
        ->expectsQuestion('Confirm password', $confirmation ?? $password);
}

it('accepts a confirmed password exactly 72 bytes long', function () {
    $password = str_repeat('é', 36);
    createAdminPrompt($password)->assertSuccessful()->run();

    $user = User::sole();
    expect($user->is_admin)->toBeTrue()
        ->and(Hash::check($password, $user->password))->toBeTrue();
});

it('rejects invalid admin passwords', function (string $password, ?string $confirmation) {
    createAdminPrompt($password, $confirmation)->assertFailed()->run();
    expect(User::count())->toBe(0);
})->with([
    'short' => ['short', null],
    'multibyte over bcrypt limit' => [str_repeat('é', 36).'a', null],
    'mismatch' => ['CorrectLength', 'DifferentValue'],
]);

it('does not promote or overwrite an existing user', function () {
    $user = User::factory()->create(['email' => 'admin@example.test']);
    createAdminPrompt('CorrectLength')->assertFailed()->run();

    $stored = User::sole();
    expect($stored->is_admin)->toBeFalse()
        ->and($stored->password)->toBe($user->password)
        ->and($stored->name)->toBe($user->name);
});

it('refuses unattended administrator creation', function () {
    $this->artisan('filamentstack:make-admin', ['--no-interaction' => true])
        ->expectsOutputToContain('Run this command interactively')
        ->assertFailed();
});
