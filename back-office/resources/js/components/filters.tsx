import { router } from '@inertiajs/react';
import { type ReactNode, useState } from 'react';
import { Button } from '@/components/button';
import { Field, TextField, controlClass } from '@/components/field';
import { withQuery } from '@/lib/url';

type Values = Record<string, string | null>;

/** Filtres d'une liste, appliqués ensemble. [children] reçoit les valeurs en cours de saisie. */
export function Filters<T extends Values>({
    url,
    filters,
    children,
}: {
    url: string;
    filters: T;
    children: (values: T, set: (name: keyof T, value: string) => void) => ReactNode;
}) {
    const [values, setValues] = useState(filters);

    return (
        <form
            role="search"
            className="mt-5 flex flex-wrap items-end gap-3"
            onSubmit={(event) => {
                event.preventDefault();
                router.get(withQuery(url, values));
            }}
        >
            {children(values, (name, value) => setValues({ ...values, [name]: value || null }))}
            <Button type="submit" variant="secondary">
                Filtrer
            </Button>
        </form>
    );
}

type Option = { key: string; label: string };
type ControlProps = { label: string; value: string | null; onChange: (value: string) => void };

export function SelectFilter({ label, value, onChange, all, options }: ControlProps & { all: string; options: Option[] }) {
    return (
        <Field label={label}>
            {(control) => (
                <select {...control} className={controlClass} value={value ?? ''} onChange={(event) => onChange(event.target.value)}>
                    <option value="">{all}</option>
                    {options.map((option) => (
                        <option key={option.key} value={option.key}>
                            {option.label}
                        </option>
                    ))}
                </select>
            )}
        </Field>
    );
}

export const DateFilter = ({ label, value, onChange }: ControlProps) => (
    <TextField label={label} type="date" value={value ?? ''} onChange={(event) => onChange(event.target.value)} />
);
