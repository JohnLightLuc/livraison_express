import type { ReactNode } from 'react';
import { Tabs } from '@/components/tabs';
import { AppLayout } from '@/layouts/app-layout';

export function TeamLayout({ title, active, action, children }: { title: string; active: string; action?: ReactNode; children: ReactNode }) {
    return (
        <AppLayout title={title}>
            <div className="flex flex-wrap items-center justify-between gap-4">
                <h1 className="text-3xl">Équipe</h1>
                {action}
            </div>
            <Tabs
                label="Équipe"
                active={active}
                tabs={[
                    { href: '/equipe', label: 'Membres' },
                    { href: '/equipe/roles', label: 'Rôles et droits' },
                ]}
            />
            <div className="mt-6">{children}</div>
        </AppLayout>
    );
}
