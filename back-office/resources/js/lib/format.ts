import type { Account } from '@/types';

const day = new Intl.DateTimeFormat('fr-FR', { dateStyle: 'medium', timeZone: 'Africa/Abidjan' });
const dayAndTime = new Intl.DateTimeFormat('fr-FR', { dateStyle: 'medium', timeStyle: 'short', timeZone: 'Africa/Abidjan' });

export const formatDate = (value: string) => day.format(new Date(value));
export const formatDateTime = (value: string) => dayAndTime.format(new Date(value));

/** +2250700000002 devient +225 07 00 00 00 02. */
export const formatPhone = (phone: string) => phone.replace(/^\+225(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})$/, '+225 $1 $2 $3 $4 $5');

export const fullName = (account: Pick<Account, 'first_name' | 'last_name'>) =>
    [account.first_name, account.last_name].filter(Boolean).join(' ') || 'Nom non renseigné';

/** Date du jour à Abidjan (UTC), au format de l'API. */
export const isPast = (date: string) => date < new Date().toISOString().slice(0, 10);

/** 10 000 : l'espace fine du français est trop étroite dans notre police. */
export const formatNumber = (value: number) => new Intl.NumberFormat('fr-FR').format(value).replace(/\u202f/g, '\u00a0');
export const formatRating = (rating: number) => rating.toLocaleString('fr-FR', { minimumFractionDigits: 1 });
export const formatMoney = (amount: number) => `${formatNumber(amount)}\u00a0F`;
export const formatDistance = (meters: number) => `${(meters / 1000).toLocaleString('fr-FR', { maximumFractionDigits: 1 })}\u00a0km`;
export const formatDuration = (seconds: number) => `${Math.round(seconds / 60)}\u00a0min`;
