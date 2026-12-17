import type { AccountStatus, DriverDocument } from '@/types';

export const neutral = 'bg-sunken text-muted';
export const waiting = 'bg-gold-tint text-gold-ink';
export const good = 'bg-brand-tint text-brand';
export const bad = 'bg-danger-tint text-danger';

export const accountStatuses: Record<AccountStatus, { label: string; tone: string }> = {
    pending_review: { label: 'À valider', tone: waiting },
    active: { label: 'Actif', tone: good },
    blocked: { label: 'Bloqué', tone: bad },
    onboarding: { label: 'Inscription en cours', tone: neutral },
};

const documentStatuses: Record<DriverDocument['status'], { label: string; tone: string }> = {
    pending: { label: 'À vérifier', tone: waiting },
    approved: { label: 'Validé', tone: good },
    rejected: { label: 'Refusé', tone: bad },
};

export function Pill({ label, tone }: { label: string; tone: string }) {
    return <span className={`inline-block rounded-full px-2.5 py-1 text-xs font-semibold whitespace-nowrap ${tone}`}>{label}</span>;
}

export const AccountPill = ({ status }: { status: AccountStatus }) => <Pill {...accountStatuses[status]} />;
export const DocumentPill = ({ status }: { status: DriverDocument['status'] }) => <Pill {...documentStatuses[status]} />;
