<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

abstract class Controller
{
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
