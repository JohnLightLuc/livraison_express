<?php

namespace App\Services;

use App\Exceptions\DomainException;
use Closure;
use Illuminate\Contracts\Filesystem\Filesystem;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Throwable;

/** Photos privées : documents des livreurs et preuves de livraison. */
class PrivateFiles
{
    public function disk(): Filesystem
    {
        return Storage::disk(config('express.documents_disk'));
    }

    /**
     * Enregistre le fichier puis appelle $save avec son chemin. Le fichier est effacé si $save échoue.
     *
     * @template T
     *
     * @param  Closure(string): T  $save
     * @return T
     */
    public function store(UploadedFile $file, string $directory, Closure $save): mixed
    {
        $path = $file->store($directory, ['disk' => config('express.documents_disk')]);

        if ($path === false) {
            throw new DomainException('storage_failed', "Le fichier n'a pas pu être enregistré. Réessayez.", 503);
        }

        try {
            return $save($path);
        } catch (Throwable $e) {
            $this->disk()->delete($path);

            throw $e;
        }
    }
}
