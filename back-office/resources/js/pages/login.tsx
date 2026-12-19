import { useForm } from '@inertiajs/react';
import { Button } from '@/components/button';
import { TextField } from '@/components/field';
import { GuestLayout } from '@/layouts/guest-layout';

export default function Login() {
    const form = useForm({ email: '', password: '' });

    return (
        <GuestLayout title="Connexion" intro="Entrez votre adresse et votre mot de passe.">
            <form
                className="space-y-5"
                onSubmit={(event) => {
                    event.preventDefault();
                    form.post('/connexion', { onError: () => form.reset('password') });
                }}
            >
                <TextField
                    label="Adresse e-mail"
                    type="email"
                    autoComplete="username"
                    autoFocus
                    required
                    value={form.data.email}
                    onChange={(event) => form.setData('email', event.target.value)}
                    error={form.errors.email}
                />
                <TextField
                    label="Mot de passe"
                    type="password"
                    autoComplete="current-password"
                    required
                    value={form.data.password}
                    onChange={(event) => form.setData('password', event.target.value)}
                    error={form.errors.password}
                />
                <Button type="submit" className="w-full" disabled={form.processing}>
                    Continuer
                </Button>
            </form>
        </GuestLayout>
    );
}
