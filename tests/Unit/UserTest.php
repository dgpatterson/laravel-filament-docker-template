<?php

use App\Models\User;
use Filament\Panel;

it('limits administrators to the admin panel', function () {
    $user = new User;
    $user->is_admin = true;

    $panel = $this->createStub(Panel::class);
    $panel->method('getId')->willReturn('other');

    expect($user->canAccessPanel($panel))->toBeFalse();
});
