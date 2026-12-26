<?php

it('serves the public homepage', function () {
    $this->withoutVite();

    $this->get('/')->assertOk();
    $this->get('/up')->assertOk();
});
