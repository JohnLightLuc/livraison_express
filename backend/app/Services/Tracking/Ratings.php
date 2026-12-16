<?php

namespace App\Services\Tracking;

use App\Exceptions\DomainException;
use App\Models\Delivery;

/** Notes de 1 à 5 après la livraison (docs/REGLES.md, section 10 bis), données une seule fois. */
class Ratings
{
    public function rateDriver(Delivery $delivery, int $score, ?string $comment): Delivery
    {
        return $this->save($delivery, 'rating', 'rating_comment', 'rated_at', $score, $comment);
    }

    public function rateClient(Delivery $delivery, int $score, ?string $comment): Delivery
    {
        return $this->save($delivery, 'client_rating', 'client_rating_comment', 'client_rated_at', $score, $comment);
    }

    private function save(Delivery $delivery, string $scoreColumn, string $commentColumn, string $dateColumn, int $score, ?string $comment): Delivery
    {
        if ($delivery->delivered_at === null) {
            throw new DomainException('rating_unavailable', 'Vous pourrez donner une note après la livraison.');
        }

        // La condition évite deux notes si l'utilisateur appuie deux fois.
        $saved = Delivery::whereKey($delivery->id)->whereNull($scoreColumn)->update([
            $scoreColumn => $score,
            $commentColumn => $comment,
            $dateColumn => now(),
        ]);
        if ($saved === 0) {
            throw new DomainException('already_rated', 'Vous avez déjà noté cette course.');
        }

        return $delivery->refresh();
    }
}
