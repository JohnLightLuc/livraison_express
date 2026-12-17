import { type ReactNode, useEffect, useId, useRef } from 'react';
import { Button } from '@/components/button';

type Props = { title: string; onClose: () => void; children: ReactNode };

/** Fenêtre native : le clavier reste à l'intérieur et Échap la ferme. */
export function Dialog({ title, onClose, children }: Props) {
    const ref = useRef<HTMLDialogElement>(null);
    const titleId = useId();

    useEffect(() => {
        const dialog = ref.current;
        dialog?.showModal();

        return () => dialog?.close();
    }, []);

    return (
        <dialog
            ref={ref}
            aria-labelledby={titleId}
            onCancel={(event) => {
                event.preventDefault();
                onClose();
            }}
            className="w-[min(30rem,calc(100vw-2rem))] rounded-2xl border border-line bg-card p-6 text-ink"
        >
            <h2 id={titleId} className="mb-4 text-xl">
                {title}
            </h2>
            {children}
        </dialog>
    );
}

export function DialogActions({
    label,
    cancelLabel = 'Annuler',
    danger = false,
    disabled,
    onClose,
}: {
    label: string;
    cancelLabel?: string;
    danger?: boolean;
    disabled: boolean;
    onClose: () => void;
}) {
    return (
        <div className="mt-6 flex flex-wrap justify-end gap-3">
            <Button variant="secondary" onClick={onClose}>
                {cancelLabel}
            </Button>
            <Button type="submit" variant={danger ? 'danger' : 'primary'} disabled={disabled}>
                {label}
            </Button>
        </div>
    );
}
