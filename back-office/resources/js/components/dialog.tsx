import { type ReactNode, useEffect, useId, useRef } from 'react';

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
