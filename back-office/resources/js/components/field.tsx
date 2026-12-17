import { type InputHTMLAttributes, type ReactNode, useId } from 'react';

export const controlClass =
    'min-h-11 w-full rounded-xl border border-line-strong bg-card px-3.5 py-2 text-ink aria-invalid:border-danger';

type WrapperProps = {
    label: string;
    error?: string;
    hint?: string;
    children: (control: { id: string; 'aria-invalid': boolean; 'aria-describedby'?: string }) => ReactNode;
};

export function Field({ label, error, hint, children }: WrapperProps) {
    const id = useId();
    const help = error ?? hint;

    return (
        <div>
            <label htmlFor={id} className="mb-1.5 block text-sm font-semibold">
                {label}
            </label>
            {children({ id, 'aria-invalid': Boolean(error), 'aria-describedby': help ? `${id}-aide` : undefined })}
            {help && (
                <p id={`${id}-aide`} role={error ? 'alert' : undefined} className={`mt-1.5 text-sm ${error ? 'text-danger' : 'text-muted'}`}>
                    {help}
                </p>
            )}
        </div>
    );
}

type TextFieldProps = InputHTMLAttributes<HTMLInputElement> & Pick<WrapperProps, 'label' | 'error' | 'hint'>;

export function TextField({ label, error, hint, className = '', ...props }: TextFieldProps) {
    return (
        <Field label={label} error={error} hint={hint}>
            {(control) => <input {...control} {...props} className={`${controlClass} ${className}`} />}
        </Field>
    );
}
