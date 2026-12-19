import { Link } from '@inertiajs/react';

type Props = { label: string; active: string; tabs: { href: string; label: string }[]; preserveScroll?: boolean };

export function Tabs({ label, active, tabs, preserveScroll = false }: Props) {
    return (
        <nav aria-label={label} className="mt-6 flex gap-1 overflow-x-auto border-b border-line">
            {tabs.map((tab) => (
                <Link
                    key={tab.href}
                    href={tab.href}
                    preserveScroll={preserveScroll}
                    aria-current={active === tab.href ? 'page' : undefined}
                    className={`-outline-offset-2 border-b-2 px-3 py-2.5 font-semibold whitespace-nowrap ${active === tab.href ? 'border-brand text-brand' : 'border-transparent text-muted hover:text-ink'}`}
                >
                    {tab.label}
                </Link>
            ))}
        </nav>
    );
}
