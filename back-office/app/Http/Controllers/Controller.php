<?php

namespace App\Http\Controllers;

use Illuminate\Http\Client\Response as ApiResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Str;

abstract class Controller
{
    private const PHOTO_TYPES = ['image/jpeg', 'image/png', 'image/webp'];

    /** Seule une photo est servie : un autre contenu pourrait s'exécuter dans la session de l'agent. */
    protected function photo(ApiResponse $photo): Response
    {
        abort_unless(in_array($photo->header('Content-Type'), self::PHOTO_TYPES, true), 415);

        return response($photo->body(), headers: ['Content-Type' => $photo->header('Content-Type')]);
    }

    /** Filtre choisi dans une liste. @param list<string> $choices */
    protected function choice(Request $request, string $name, array $choices): ?string
    {
        $value = $request->query($name);

        return in_array($value, $choices, true) ? $value : null;
    }

    /** Texte cherché. */
    protected function searched(Request $request): ?string
    {
        $value = $request->query('q');

        return is_string($value) && trim($value) !== '' ? Str::limit(trim($value), 100, '') : null;
    }

    /** Filtre lu dans l'adresse, ignoré s'il n'a pas la forme attendue. */
    protected function matching(Request $request, string $name, string $pattern): ?string
    {
        $value = $request->query($name);

        return is_string($value) && preg_match($pattern, $value) === 1 ? $value : null;
    }

    /** Date au format 2026-12-31. */
    protected function date(Request $request, string $name): ?string
    {
        $value = $this->matching($request, $name, '/^\d{4}-\d{2}-\d{2}$/');

        return $value !== null && checkdate((int) substr($value, 5, 2), (int) substr($value, 8, 2), (int) substr($value, 0, 4)) ? $value : null;
    }
}
