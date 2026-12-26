<?php

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;

uses(RefreshDatabase::class);

it('redirects guests to the admin login', function () {
    $this->get('/admin')->assertRedirect(route('filament.admin.auth.login'));
});

it('denies an ordinary authenticated user access to the admin panel', function () {
    $this->actingAs(User::factory()->create())
        ->get('/admin')
        ->assertForbidden();
});

it('allows an explicitly authorized administrator into the panel', function () {
    $this->actingAs(User::factory()->admin()->create())
        ->get('/admin')
        ->assertOk();
});

it('does not allow mass assignment of admin access', function () {
    $user = new User([
        'name' => 'Ordinary User',
        'email' => 'ordinary@example.test',
        'password' => 'local-test-password',
        'is_admin' => true,
    ]);
    $user->save();
    expect($user->fresh()->is_admin)->toBeFalse();
});

it('renders the sign-in form', function () {
    $this->get('/admin/login')->assertOk()->assertSee('type="password"', false);
});

it('renders local avatars with XML-safe initials', function () {
    $user = User::factory()->make(['name' => '<name &name']);
    $url = Filament\Facades\Filament::getUserAvatarUrl($user);

    expect($url)->toStartWith('data:image/svg+xml;base64,');
    expect(base64_decode(explode(',', $url, 2)[1], true))->toContain('&lt;&amp;');
});
