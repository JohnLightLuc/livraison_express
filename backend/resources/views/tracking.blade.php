@php
    use App\Enums\DeliveryStatus;

    $steps = [DeliveryStatus::Accepted, DeliveryStatus::ToPickup, DeliveryStatus::PickedUp, DeliveryStatus::Delivering, DeliveryStatus::Delivered];
    $status = $delivery->status;
    $current = array_search($status === DeliveryStatus::Disputed ? DeliveryStatus::Delivered : $status, $steps, true);
@endphp
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    @if ($status->isOngoing())
        <meta http-equiv="refresh" content="30">
    @endif
    <title>Suivi de votre colis | Express</title>
    <style>
        :root { color-scheme: light; --ink: #17211c; --muted: #5d6a63; --line: #dde3df; --accent: #0b6b45; --danger: #a52a1c; }
        * { box-sizing: border-box; }
        body { margin: 0; background: #f5f7f5; color: var(--ink); font: 1rem/1.5 system-ui, sans-serif; }
        main { max-width: 28rem; margin: 0 auto; padding: 1.5rem 1.25rem 3rem; }
        h1 { margin: .25rem 0 1.5rem; font-size: 1.75rem; line-height: 1.2; }
        .brand { color: var(--accent); font-weight: 700; }
        ol { margin: 0 0 1.5rem; padding: 0; list-style: none; }
        li { position: relative; padding: 0 0 1.1rem 1.75rem; color: var(--muted); }
        li::before { content: ""; position: absolute; left: 0; top: .35rem; width: .8rem; height: .8rem; border: 2px solid var(--line); border-radius: 50%; background: #fff; }
        li:not(:last-child)::after { content: ""; position: absolute; left: .35rem; top: 1.25rem; bottom: -.3rem; width: 2px; background: var(--line); }
        li.done::before { background: var(--accent); border-color: var(--accent); }
        li.done:not(:last-child)::after { background: var(--accent); }
        li.now { color: var(--ink); font-weight: 600; }
        .panel { margin-bottom: 1rem; padding: 1rem 1.1rem; border: 1px solid var(--line); border-radius: .75rem; background: #fff; }
        .panel p { margin: 0; }
        .muted { color: var(--muted); }
        button { width: 100%; min-height: 3rem; border: 0; border-radius: .6rem; background: var(--accent); color: #fff; font: inherit; font-weight: 600; cursor: pointer; }
        button.danger { background: var(--danger); }
        button:focus-visible, summary:focus-visible, select:focus-visible, textarea:focus-visible { outline: 3px solid #7fc4a6; outline-offset: 2px; }
        summary { padding: .75rem 0; color: var(--danger); font-weight: 600; cursor: pointer; }
        label { display: block; margin: .5rem 0 .25rem; font-weight: 600; }
        select, textarea { width: 100%; margin-bottom: .75rem; padding: .65rem; border: 1px solid #9aa69f; border-radius: .5rem; background: #fff; color: inherit; font: inherit; }
        .error { color: var(--danger); }
    </style>
</head>
<body>
<main>
    <div class="brand">Express</div>
    <h1>{{ match ($status) {
        DeliveryStatus::Cancelled => 'La livraison a été annulée',
        DeliveryStatus::Disputed => 'Votre signalement est en cours de traitement',
        DeliveryStatus::Delivered => 'Votre colis est livré',
        default => 'Votre colis arrive',
    } }}</h1>

    @if ($current !== false)
        <ol>
            @foreach ($steps as $index => $step)
                <li @class(['done' => $index <= $current, 'now' => $index === $current]) @if ($index === $current) aria-current="step" @endif>{{ $step->label() }}</li>
            @endforeach
        </ol>
    @endif

    <div class="panel">
        <p>Livreur : <strong>{{ $delivery->driver->first_name }}</strong>, {{ mb_strtolower($delivery->driver->driverProfile->vehicle->label()) }}</p>
        <p class="muted">Destination : {{ $delivery->dropoff_address }}</p>
    </div>

    @foreach ($errors->all() as $error)
        <p class="error" role="alert">{{ $error }}</p>
    @endforeach

    @if ($status === DeliveryStatus::Delivered)
        @if ($delivery->recipient_confirmed_at)
            <p class="panel">Merci, votre réception est confirmée.</p>
        @else
            <form method="post" action="{{ route('tracking.confirm', $delivery->tracking_token) }}">
                @csrf
                <button>J’ai reçu le colis</button>
            </form>
        @endif

        <details @if ($errors->any()) open @endif>
            <summary>Signaler un problème</summary>
            <form method="post" action="{{ route('tracking.report', $delivery->tracking_token) }}">
                @csrf
                <label for="category">Que s’est-il passé ?</label>
                <select id="category" name="category" required>
                    @foreach ($categories as $category)
                        <option value="{{ $category->value }}">{{ $category->label() }}</option>
                    @endforeach
                </select>
                <label for="description">Détails (facultatif)</label>
                <textarea id="description" name="description" rows="3" maxlength="1000">{{ old('description') }}</textarea>
                <button class="danger">Envoyer le signalement</button>
            </form>
        </details>
    @endif
</main>
</body>
</html>
