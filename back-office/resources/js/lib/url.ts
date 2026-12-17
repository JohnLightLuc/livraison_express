type Params = Record<string, string | number | null | undefined>;

/** Adresse avec ses filtres, sans ceux qui sont vides ni la première page. */
export function withQuery(path: string, params: Params) {
    const query = new URLSearchParams();
    for (const [name, value] of Object.entries(params)) {
        if (value && !(name === 'page' && value === 1)) query.set(name, String(value));
    }

    return query.size ? `${path}?${query}` : path;
}
