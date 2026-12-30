import { Head, Link, usePage } from '@inertiajs/react';
import type { ReactNode } from 'react';
import { Flash } from '@/components/flash';
import type { SharedProps } from '@/types';

const menu = [
    { label: 'Commandes', path: '/commandes', href: '/commandes', permission: 'view_orders' },
    { label: 'Litiges', path: '/litiges', href: '/litiges', permission: 'resolve_disputes' },
    { label: 'Livreurs', path: '/livreurs', href: '/livreurs?status=pending_review', permission: 'review_drivers' },
    { label: 'Clients', path: '/clients', href: '/clients', permission: 'block_clients' },
    { label: 'Recharges', path: '/recharges', href: '/recharges', permission: 'recharge_drivers' },
    { label: 'Tarifs', path: '/tarifs', href: '/tarifs', permission: 'manage_pricing' },
    { label: 'Contacts', path: '/contacts', href: '/contacts', permission: 'manage_pricing' },
    { label: 'Exports', path: '/exports', href: '/exports', permission: 'export_data' },
    { label: 'Équipe', path: '/equipe', href: '/equipe', permission: 'manage_team' },
    { label: 'Journal', path: '/journal', href: '/journal', permission: 'view_security' },
];

export function AppLayout({ title, children }: { title: string; children: ReactNode }) {
    const { url, props } = usePage<SharedProps>();
    const staff = props.auth.staff;

    return (
        <div className="min-h-screen lg:grid lg:grid-cols-[15rem_minmax(0,1fr)]">
            <Head title={title} />
            <header className="flex flex-wrap items-center gap-x-6 gap-y-2 bg-hero px-5 py-3 text-hero-ink lg:sticky lg:top-0 lg:h-screen lg:flex-col lg:flex-nowrap lg:items-stretch lg:p-5">
                <Link href="/" className="font-display text-2xl font-bold tracking-tighter outline-hero-gold lg:mb-6 lg:text-3xl">
                    Express
                </Link>
                <nav aria-label="Menu principal" className="flex flex-wrap gap-1 lg:flex-1 lg:flex-col lg:flex-nowrap">
                    {menu
                        .filter((item) => staff?.permissions.includes(item.permission))
                        .map((item) => {
                            const active = url.startsWith(item.path);

                            return (
                                <Link
                                    key={item.path}
                                    href={item.href}
                                    aria-current={active ? 'page' : undefined}
                                    className={`rounded-lg px-3 py-2.5 font-semibold outline-hero-gold hover:bg-white/10 ${active ? 'bg-white/10 text-hero-gold' : ''}`}
                                >
                                    {item.label}
                                </Link>
                            );
                        })}
                </nav>
                {staff && (
                    <div className="ml-auto flex items-center gap-4 text-sm lg:ml-0 lg:flex-col lg:items-stretch lg:gap-3 lg:border-t lg:border-white/15 lg:pt-4">
                        <p className="hidden sm:block">
                            <span className="block font-semibold">
                                {staff.first_name} {staff.last_name}
                            </span>
                            <span className="text-hero-ink/75">{staff.role_label}</span>
                        </p>
                        <Link href="/mot-de-passe" className="outline-hero-gold hover:underline">
                            Mot de passe
                        </Link>
                        <Link href="/connexion" method="delete" as="button" className="text-left outline-hero-gold hover:underline">
                            Se déconnecter
                        </Link>
                    </div>
                )}
            </header>
            <main className="min-w-0 px-5 py-7 lg:px-10 lg:py-9">
                <Flash />
                {children}
            </main>
        </div>
    );
}
