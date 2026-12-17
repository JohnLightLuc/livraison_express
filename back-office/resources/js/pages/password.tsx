import { Link, useForm, usePage } from '@inertiajs/react';
import { Button } from '@/components/button';
import { TextField } from '@/components/field';
import { GuestLayout } from '@/layouts/guest-layout';
import type { SharedProps } from '@/types';

const empty = { current_password: '', password: '', password_confirmation: '' };

export default function Password() {
    const form = useForm(empty);
    const isTemporary = usePage<SharedProps>().props.auth.staff?.must_change_password;

    const field = (name: keyof typeof empty, label: string, autoComplete: string, hint?: string) => (
        <TextField
            label={label}
            type="password"
            autoComplete={autoComplete}
            required
            hint={hint}
            value={form.data[name]}
            onChange={(event) => form.setData(name, event.target.value)}
            error={form.errors[name]}
        />
    );

    return (
        <GuestLayout
            title="Votre mot de passe"
            intro={isTemporary ? 'Le mot de passe reçu est temporaire. Choisissez le vôtre pour continuer.' : 'Vos autres sessions seront fermées.'}
        >
            <form
                className="space-y-5"
                onSubmit={(event) => {
                    event.preventDefault();
                    form.put('/mot-de-passe', { onError: () => form.reset() });
                }}
            >
                {field('current_password', isTemporary ? 'Mot de passe temporaire' : 'Mot de passe actuel', 'current-password')}
                {field('password', 'Nouveau mot de passe', 'new-password', '12 caractères au moins.')}
                {field('password_confirmation', 'Répétez le nouveau mot de passe', 'new-password')}
                <Button type="submit" className="w-full" disabled={form.processing}>
                    Enregistrer
                </Button>
            </form>
            {isTemporary ? (
                <Link href="/connexion" method="delete" as="button" className="mt-6 text-sm font-semibold text-brand hover:underline">
                    Se déconnecter
                </Link>
            ) : (
                <Link href="/" className="mt-6 inline-block text-sm font-semibold text-brand hover:underline">
                    Annuler
                </Link>
            )}
        </GuestLayout>
    );
}
