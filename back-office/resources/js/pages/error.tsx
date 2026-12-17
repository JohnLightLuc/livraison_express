import { Head } from '@inertiajs/react';

const messages: Record<number, [string, string]> = {
    403: ['Accès refusé', "Votre rôle ne permet pas d'ouvrir cette page. Demandez à un administrateur."],
    404: ['Page introuvable', "Cette page n'existe pas ou n'existe plus."],
    415: ["Ce document n'est pas une photo", "Par sécurité, il n'est pas affiché."],
    429: ['Trop de demandes', 'Attendez une minute, puis réessayez.'],
    503: ['Le serveur Express ne répond pas', 'Réessayez dans un instant. Si cela dure, prévenez le responsable technique.'],
};

export default function ErrorPage({ status }: { status: number }) {
    const [title, text] = messages[status] ?? ['Une erreur est survenue', 'Réessayez dans un instant.'];

    return (
        <main className="mx-auto flex min-h-screen max-w-lg flex-col justify-center px-6">
            <Head title={title} />
            <h1 className="text-4xl">{title}</h1>
            <p className="mt-3 mb-7 text-muted">{text}</p>
            <div className="flex gap-6 font-semibold text-brand">
                {/* Liens simples : la page est rechargée en entier après une panne. */}
                <a href="/" className="hover:underline">
                    Retour à l'accueil
                </a>
                <a href="" className="hover:underline">
                    Réessayer
                </a>
            </div>
        </main>
    );
}
