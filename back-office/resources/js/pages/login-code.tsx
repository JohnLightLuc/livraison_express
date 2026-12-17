import { Link, useForm } from '@inertiajs/react';
import { Button } from '@/components/button';
import { TextField } from '@/components/field';
import { GuestLayout } from '@/layouts/guest-layout';

type Props = { setup: { secret: string; qr_code: string } | null };

export default function LoginCode({ setup }: Props) {
    const form = useForm({ code: '' });

    return (
        <GuestLayout
            title={setup ? 'Protéger votre compte' : 'Code de connexion'}
            intro={
                setup
                    ? 'Scannez ce code avec Google Authenticator ou une application équivalente, puis entrez les 6 chiffres affichés.'
                    : "Entrez les 6 chiffres affichés par votre application d'authentification."
            }
        >
            {setup && (
                <div className="mb-6">
                    <img
                        src={setup.qr_code}
                        alt="QR code à scanner"
                        width={200}
                        height={200}
                        className="rounded-xl border border-line bg-white p-2"
                    />
                    <p className="mt-3 text-sm text-muted">Impossible de scanner ? Saisissez cette clé dans l'application :</p>
                    <p className="mt-1 font-mono text-sm font-semibold break-words select-all">{setup.secret.match(/.{1,4}/g)?.join(' ')}</p>
                </div>
            )}
            <form
                className="space-y-5"
                onSubmit={(event) => {
                    event.preventDefault();
                    form.post('/connexion/code', { onError: () => form.reset() });
                }}
            >
                <TextField
                    label="Code à 6 chiffres"
                    inputMode="numeric"
                    autoComplete="one-time-code"
                    autoFocus
                    required
                    className="font-mono text-2xl tracking-[0.4em]"
                    value={form.data.code}
                    onChange={(event) => form.setData('code', event.target.value.replace(/\D/g, '').slice(0, 6))}
                    error={form.errors.code}
                />
                <Button type="submit" className="w-full" disabled={form.processing || form.data.code.length !== 6}>
                    Se connecter
                </Button>
            </form>
            <Link href="/connexion" className="mt-6 inline-block text-sm font-semibold text-brand hover:underline">
                Revenir au mot de passe
            </Link>
        </GuestLayout>
    );
}
