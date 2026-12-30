export type Staff = {
    id: number;
    email: string;
    first_name: string;
    last_name: string;
    role_label: string;
    permissions: string[];
    must_change_password: boolean;
};

export type SharedProps = {
    auth: { staff: Staff | null };
    flash: { success: string | null; error: string | null };
};

export type AccountStatus = 'onboarding' | 'pending_review' | 'active' | 'blocked';

export type DriverDocument = {
    type: string;
    label: string;
    status: 'pending' | 'approved' | 'rejected';
    rejection_reason: string | null;
    expires_at: string | null;
    opened_at: string | null;
    reviewed_at: string | null;
};

export type DriverActivity = {
    credit: number;
    min_credit: number;
    is_online: boolean;
    rating: number | null;
    ratings_count: number;
    deliveries_count: number;
    last_30_days: { deliveries: number; cash: number; fees: number; net: number; cancelled: number };
};

export type CreditMovement = {
    id: number;
    type: string;
    label: string;
    amount: number;
    staff: string | null;
    reason: string | null;
    created_at: string;
};

export type Delivery = {
    id: string;
    status: string;
    status_label: string;
    client: { id: number; name: string };
    driver: { id: number; name: string } | null;
    pickup: string;
    dropoff: string;
    price: number | null;
    fee: number | null;
    cancelled_by: 'client' | 'driver' | 'expiration' | null;
    cancel_reason: string | null;
    rating: number | null;
    rating_comment: string | null;
    client_rating: number | null;
    client_rating_comment: string | null;
    created_at: string;
    accepted_at: string | null;
    delivered_at: string | null;
};

export type Account = {
    id: number;
    phone: string;
    first_name: string | null;
    last_name: string | null;
    status: AccountStatus;
    block: { reason: string; label: string; note: string | null; at: string } | null;
    created_at: string;
};

export type Client = Account & {
    activity?: {
        rating: number | null;
        ratings_count: number;
        deliveries_count: number;
        last_30_days: { requests: number; deliveries: number; spent: number; cancelled: number };
    };
};

export type Driver = Account & {
    code: string | null;
    zone_label: string | null;
    vehicle_label: string | null;
    submitted_at: string | null;
    documents?: DriverDocument[];
    activity?: DriverActivity;
};

export type Pagination = { page: number; last_page: number; total: number };

export type Recharge = {
    id: number;
    amount: number;
    bonus: number;
    driver: { id: number; code: string; name: string };
    staff: string | null;
    /** Dépôt Mobile Money vérifié par l'agent. */
    deposit_reference: string | null;
    /** Opérateur d'une recharge payée dans l'application. */
    payment_method: string | null;
    created_at: string;
    correction: { reason: string; staff: string | null; at: string } | null;
};

export type AccountFilters = { status: AccountStatus | null; q: string | null };

export type Member = {
    id: number;
    email: string;
    first_name: string;
    last_name: string;
    role: string;
    role_label: string;
    active: boolean;
    two_factor_enabled: boolean;
};

export type Role = { key: string; label: string; editable: boolean; permissions: string[] };
export type Permission = { key: string; label: string; assignable: boolean };

export type LogEntry = {
    id: number;
    label: string;
    details: string | null;
    actor: string | null;
    subject: { kind: 'client' | 'driver' | 'staff' | 'delivery'; id: number | string; name: string } | null;
    ip_address: string | null;
    created_at: string;
};

export type OrderFilters = { state: string | null; q: string | null; from: string | null; to: string | null };

export type Dispute = {
    id: number;
    category_label: string;
    opened_by_label: string;
    description: string | null;
    resolution: string | null;
    created_at: string;
    resolved_at: string | null;
};

export type Order = Omit<Delivery, 'client' | 'driver'> & {
    client: { id: number; name: string; phone: string };
    driver: { id: number; name: string; phone: string; code: string } | null;
    recipient: { name: string | null; phone: string };
    mode_label: string;
    vehicle_label: string;
    distance_m: number;
    duration_s: number;
    note: string | null;
    needs_insulated_bag: boolean;
    requires_code: boolean;
    recipient_confirmed_at: string | null;
    recommended_price: number;
    proposed_price: number;
    price_details: { trip?: number; base?: number; surge_pct?: number; factors?: Record<string, number> } | null;
    photos: { pickup: boolean; delivery: boolean };
    timeline: { status: string; label: string; at: string }[];
    offers: {
        id: number;
        driver: { id: number; name: string };
        price: number;
        is_counter: boolean;
        status: string;
        status_label: string;
        created_at: string;
    }[];
    disputes: Dispute[];
};

export type SettingValue = number | boolean | string;

export type Setting = {
    key: string;
    label: string;
    help: string | null;
    unit: string | null;
    type: 'number' | 'boolean' | 'text';
    value: SettingValue;
    default: SettingValue;
    min: number | null;
    max: number | null;
    /** Contacts seulement : phone, whatsapp, email, text ou deposits. */
    format?: string | null;
};

export type SettingGroup = { key: string; label: string; settings: Setting[] };
export type Changes = Record<string, SettingValue>;
