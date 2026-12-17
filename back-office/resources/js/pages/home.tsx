import { usePage } from '@inertiajs/react';
import { AppLayout } from '@/layouts/app-layout';
import type { SharedProps } from '@/types';

export default function Home() {
    const staff = usePage<SharedProps>().props.auth.staff;

    return (
        <AppLayout title="Accueil">
            <h1 className="text-3xl">Bonjour {staff?.first_name}</h1>
            <p className="mt-3 max-w-prose text-muted">
                Aucun écran n'est encore disponible pour le rôle {staff?.role_label}. Un administrateur peut modifier vos droits.
            </p>
        </AppLayout>
    );
}
