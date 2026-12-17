<?php

namespace App\Exceptions;

use Illuminate\Http\RedirectResponse;
use RuntimeException;

/** L'API a refusé l'action ou n'a pas répondu : le message s'affiche sur la page de départ. */
class ActionRefused extends RuntimeException
{
    /** @param string|null $errorCode Code stable de l'API, par exemple "reference_reused" */
    public function __construct(string $message, public readonly ?string $errorCode = null)
    {
        parent::__construct($message);
    }

    public function render(): RedirectResponse
    {
        return back()->with('error', $this->getMessage());
    }

    public function report(): bool
    {
        return true; // Déjà traité : inutile de le journaliser.
    }
}
