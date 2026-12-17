import { usePage } from '@inertiajs/react';
import type { SharedProps } from '@/types';

export function Flash() {
    const { flash } = usePage<SharedProps>().props;
    const message = flash.error ?? flash.success;

    return (
        <div aria-live="polite" className="sticky top-3 z-10">
            {message && (
                <p className={`mb-5 rounded-xl px-4 py-3 font-medium ${flash.error ? 'bg-danger-tint text-danger' : 'bg-brand-tint text-brand'}`}>
                    {message}
                </p>
            )}
        </div>
    );
}
