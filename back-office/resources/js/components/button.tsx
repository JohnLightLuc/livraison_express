import type { ButtonHTMLAttributes } from 'react';

const variants = {
    primary: 'bg-brand text-on-brand hover:opacity-90',
    secondary: 'border border-line-strong bg-card text-ink hover:bg-sunken',
    dangerOutline: 'border border-danger bg-card text-danger hover:bg-danger-tint',
    danger: 'bg-danger text-on-danger hover:opacity-90',
};

type Props = ButtonHTMLAttributes<HTMLButtonElement> & { variant?: keyof typeof variants };

export function Button({ variant = 'primary', className = '', type = 'button', ...props }: Props) {
    return (
        <button
            type={type}
            className={`min-h-11 rounded-xl px-5 font-semibold transition disabled:opacity-50 ${variants[variant]} ${className}`}
            {...props}
        />
    );
}
