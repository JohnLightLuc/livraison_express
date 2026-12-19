/** Chiffres clés alignés, sous un titre commun. */
export function Stats({ title, items }: { title: string; items: [label: string, value: string][] }) {
    return (
        <section aria-label={title}>
            <h2 className="text-lg">{title}</h2>
            <dl className="mt-3 flex flex-wrap gap-x-10 gap-y-4">
                {items.map(([label, value]) => (
                    <div key={label}>
                        <dt className="text-sm text-muted">{label}</dt>
                        <dd className="text-xl font-semibold tabular-nums">{value}</dd>
                    </div>
                ))}
            </dl>
        </section>
    );
}
