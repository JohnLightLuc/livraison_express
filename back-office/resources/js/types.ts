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
