// Single source of truth for the deployed site origin, base path, and repo URLs.
export const SITE_ORIGIN = 'https://adi0nt.github.io';
export const BASE_PATH = '/Vitra';
export const REPO_URL = 'https://github.com/Adi0nt/Vitra';
export const REPO_BRANCH = 'main';

const NORMALIZED_BASE = BASE_PATH === '/' ? '' : BASE_PATH.replace(/\/+$/, '');

/** Prepends the configured base path to a site-root path like "/themes/". */
export function withBase(route) {
	if (!route) return `${NORMALIZED_BASE}/`;
	const clean = route.startsWith('/') ? route : `/${route}`;
	if (NORMALIZED_BASE && (clean === NORMALIZED_BASE || clean.startsWith(`${NORMALIZED_BASE}/`))) {
		return clean;
	}
	return `${NORMALIZED_BASE}${clean}`;
}

/** Deterministic URL-safe hash slug for any theme name, including accents and spaces. */
export function themeSlug(name) {
	return String(name)
		.normalize('NFD')
		.replace(/[\u0300-\u036f]/g, '')
		.toLowerCase()
		.replace(/[^a-z0-9]+/g, '-')
		.replace(/^-+|-+$/g, '');
}
