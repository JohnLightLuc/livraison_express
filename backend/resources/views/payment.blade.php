@php
    use App\Enums\PaymentStatus;

    $status = $payment->status;
    $waiting = $status === PaymentStatus::Pending;
@endphp
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    @if ($waiting && ! $simulated)
        <meta http-equiv="refresh" content="5">
    @endif
    <title>Recharge de votre crédit | Express</title>
    <style>
        :root { color-scheme: light; --ink: #17211c; --muted: #5d6a63; --line: #dde3df; --accent: #0b6b45; --danger: #a52a1c; }
        * { box-sizing: border-box; }
        body { margin: 0; background: #f5f7f5; color: var(--ink); font: 1rem/1.5 system-ui, sans-serif; }
        main { max-width: 28rem; margin: 0 auto; padding: 1.5rem 1.25rem 3rem; }
        h1 { margin: .25rem 0 1rem; font-size: 1.75rem; line-height: 1.2; }
        .brand { color: var(--accent); font-weight: 700; }
        .panel { margin-bottom: 1rem; padding: 1rem 1.1rem; border: 1px solid var(--line); border-radius: .75rem; background: #fff; }
        .panel p { margin: 0; }
        .muted { color: var(--muted); }
        form { display: grid; gap: .75rem; }
        button { width: 100%; min-height: 3rem; border: 0; border-radius: .6rem; background: var(--accent); color: #fff; font: inherit; font-weight: 600; cursor: pointer; }
        button.danger { background: var(--danger); }
        button:focus-visible { outline: 3px solid #7fc4a6; outline-offset: 2px; }
    </style>
</head>
<body>
<main>
    <div class="brand">Express</div>
    <h1>{{ match (true) {
        $waiting && $simulated => 'Paiement d’essai',
        $waiting => 'Vérification du paiement',
        $status === PaymentStatus::Succeeded => 'Votre crédit est rechargé',
        default => 'Le paiement n’a pas abouti',
    } }}</h1>

    <div class="panel">
        <p><strong>{{ number_format($payment->amount, 0, ',', ' ') }} F</strong></p>
        <p class="muted">{{ $payment->method->label() }}</p>
    </div>

    @if ($waiting && $simulated)
        <p>Aucun argent n’est débité. Choisissez le résultat à simuler.</p>
        <form method="post" action="{{ route('payment.simulate', $payment, absolute: false) }}">
            @csrf
            <button name="result" value="succeeded">Réussir le paiement</button>
            <button name="result" value="failed" class="danger">Faire échouer le paiement</button>
        </form>
    @elseif ($waiting)
        <p>Cela prend en général quelques secondes. Vous pouvez déjà revenir dans l’application Express.</p>
    @elseif ($status === PaymentStatus::Succeeded)
        <p>Revenez dans l’application Express : votre nouveau crédit y est affiché.</p>
    @else
        <p>Votre crédit n’a pas changé. Revenez dans l’application Express pour réessayer.</p>
    @endif
</main>
</body>
</html>
