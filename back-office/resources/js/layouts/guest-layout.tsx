import { Head } from '@inertiajs/react';
import type { ReactNode } from 'react';
import { Flash } from '@/components/flash';

type Props = { title: string; intro: string; children: ReactNode };

export function GuestLayout({ title, intro, children }: Props) {
    return (
        <div className="grid min-h-screen lg:grid-cols-[minmax(0,2fr)_minmax(0,3fr)]">
            <Head title={title} />
            <div className="bg-hero px-6 py-5 text-hero-ink lg:flex lg:flex-col lg:justify-between lg:p-12">
                <p className="font-display text-3xl font-bold tracking-tighter lg:text-5xl">Express</p>
                <p className="hidden max-w-xs text-hero-ink/75 lg:block">
                    Espace réservé à l'équipe. Les connexions et les décisions sont inscrites au journal.
                </p>
            </div>
            <main className="flex items-start justify-center px-6 py-10 lg:items-center">
                <div className="w-full max-w-sm">
                    <h1 className="text-3xl">{title}</h1>
                    <p className="mt-2 mb-7 text-muted">{intro}</p>
                    <Flash />
                    {children}
                </div>
            </main>
        </div>
    );
}
