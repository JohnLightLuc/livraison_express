import type { ReactNode } from 'react';

type Props = { columns: (string | { label: string; align?: 'right'; hidden?: boolean })[]; children: ReactNode };

/** Tableau qui défile seul sur petit écran, sans élargir la page. */
export function Table({ columns, children }: Props) {
    return (
        <div className="relative overflow-x-auto rounded-2xl border border-line bg-card">
            <table className="w-full text-left">
                <thead className="text-sm text-muted">
                    <tr className="border-b border-line">
                        {columns.map((column) => {
                            const { label, align = undefined, hidden = false } = typeof column === 'string' ? { label: column } : column;

                            return (
                                <th key={label} className={`px-4 py-3 font-semibold ${align === 'right' ? 'text-right' : ''}`}>
                                    {hidden ? <span className="sr-only">{label}</span> : label}
                                </th>
                            );
                        })}
                    </tr>
                </thead>
                <tbody>{children}</tbody>
            </table>
        </div>
    );
}
