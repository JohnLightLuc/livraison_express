import { Link } from '@inertiajs/react';
import type { Pagination } from '@/types';

/** [label] au singulier : le « s » du pluriel est ajouté. */
export function PageLinks({ pagination, label, href }: { pagination: Pagination; label: string; href: (page: number) => string }) {
    const { page, last_page, total } = pagination;

    return (
        <div className="mt-4 flex items-center justify-between gap-4 text-sm text-muted">
            <p>
                {total} {label}
                {total > 1 && 's'}
                {last_page > 1 && `, page ${page} sur ${last_page}`}
            </p>
            <div className="flex gap-5 font-semibold text-brand">
                {page > 1 && <Link href={href(page - 1)}>Précédent</Link>}
                {page < last_page && <Link href={href(page + 1)}>Suivant</Link>}
            </div>
        </div>
    );
}
