<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>{{ config('app.name') }}</title>
        @vite(['resources/css/app.css', 'resources/js/app.js'])
        @livewireStyles
    </head>
    <body class="min-h-screen bg-stone-100 text-slate-900 antialiased">
        <main class="mx-auto flex min-h-screen max-w-xl flex-col justify-center px-6 py-16">
            <p class="mb-4 text-sm font-medium text-emerald-800">Laravel + Filament</p>
            <h1 class="text-4xl font-semibold tracking-tight">{{ config('app.name') }}</h1>
            <p class="mt-4 leading-relaxed text-slate-600">Your application is ready for its own public-facing experience. Administration lives in a separate Filament panel.</p>
            <div class="mt-8">
                <a href="{{ route('filament.admin.auth.login') }}" class="inline-flex rounded-md bg-emerald-800 px-5 py-3 font-medium text-white hover:bg-emerald-900">Open administration</a>
            </div>
        </main>
        @livewireScripts
    </body>
</html>
