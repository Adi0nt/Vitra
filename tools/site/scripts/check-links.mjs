#!/usr/bin/env node
// Checks the built site (the Astro outDir, `public/` in the repository root):
// every expected page exists, and every internal link, image, stylesheet,
// script and favicon uses the configured base path and points at a file (and
// #fragment id) that exists in `public/`.
//
//   node scripts/check-links.mjs [directory]
//
// Prints `(source -> ref -> reason)` for each broken reference and exits 1;
// on success prints the counts and exits 0.

import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { BASE_PATH, themeSlug } from '../src/lib/site.mjs';

const SITE_DIR = path.resolve(fileURLToPath(new URL('../', import.meta.url)));
const PUBLIC_DIR = path.resolve(process.argv[2] ?? path.join(SITE_DIR, '../../public'));
const BASE_PREFIX = BASE_PATH === '/' ? '' : BASE_PATH.replace(/\/+$/, '');

const EXPECTED_ROUTES = [
	'index.html',
	'getting-started/index.html',
	'window/index.html',
	'tabs/index.html',
	'overlays/index.html',
	'controls/index.html',
	'control-reference/index.html',
	'data-grid/index.html',
	'property-grid/index.html',
	'toolbar/index.html',
	'splitter/index.html',
	'status-bar/index.html',
	'themes/index.html',
	'theming/index.html',
	'custom-fonts/index.html',
	'icons-and-motion/index.html',
	'saving-settings/index.html',
	'state-and-sizing/index.html',
	'winui-parity/index.html',
	'development/index.html',
	'credits/index.html',
];

const EXPECTED_ASSETS = ['favicon.svg', 'fonts/LICENSE.txt'];

const EXTERNAL = /^(?:[a-z][a-z0-9+.-]*:|\/\/)/i;
const ENTITIES = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: '\u00a0' };

function unescapeHtml(text) {
	return text.replace(/&(?:#(\d+)|#x([0-9a-f]+)|([a-z]+));/gi, (whole, dec, hex, name) => {
		if (dec) return String.fromCodePoint(Number(dec));
		if (hex) return String.fromCodePoint(parseInt(hex, 16));
		return ENTITIES[name.toLowerCase()] ?? whole;
	});
}

function walk(dir, out = []) {
	for (const name of readdirSync(dir)) {
		const abs = path.join(dir, name);
		if (statSync(abs).isDirectory()) walk(abs, out);
		else out.push(abs);
	}
	return out;
}

function safeDecode(text) {
	try {
		return decodeURIComponent(text);
	} catch {
		return text;
	}
}

function readAttr(tag, name) {
	const re = new RegExp(`\\s${name}\\s*=\\s*(?:"([^"]*)"|'([^']*)'|([^\\s"'=<>\\x60]+))`, 'i');
	const m = re.exec(tag);
	return m ? unescapeHtml(m[1] ?? m[2] ?? m[3]) : null;
}

/** Collects every id/name and internal references (a[href], img[src/srcset], link[href], script[src]). */
function inspectHtml(html) {
	const ids = new Set();
	const refs = [];
	const stripped = html
		.replace(/<(script|style)\b[^>]*>[\s\S]*?<\/\1>/gi, (match) => {
			// Keep external <script src="..."> tags so we verify their asset paths too.
			const open = /^<script\b[^>]*>/i.exec(match);
			if (open) {
				const src = readAttr(open[0], 'src');
				if (src) refs.push({ kind: 'script', value: src });
			}
			return '';
		})
		.replace(/<!--[\s\S]*?-->/g, '');

	for (const tagMatch of stripped.matchAll(/<([a-z][a-z0-9:-]*)\b[^>]*>/gi)) {
		const tag = tagMatch[0];
		const tagName = tagMatch[1].toLowerCase();

		for (const attr of tag.matchAll(/\s(?:id|name)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`]+))/gi)) {
			const raw = attr[1] ?? attr[2] ?? attr[3];
			ids.add(unescapeHtml(raw));
		}

		if (tagName === 'a') {
			const href = readAttr(tag, 'href');
			if (href !== null) refs.push({ kind: 'a', value: href });
		} else if (tagName === 'img') {
			const src = readAttr(tag, 'src');
			if (src !== null) refs.push({ kind: 'img', value: src });
			const srcset = readAttr(tag, 'srcset');
			if (srcset) {
				for (const entry of srcset.split(',')) {
					const url = entry.trim().split(/\s+/)[0];
					if (url) refs.push({ kind: 'img', value: url });
				}
			}
		} else if (tagName === 'link') {
			const rel = (readAttr(tag, 'rel') ?? '').toLowerCase();
			if (rel.split(/\s+/).includes('canonical')) continue;
			const href = readAttr(tag, 'href');
			if (href !== null) refs.push({ kind: 'link', value: href });
		}
	}

	return { ids, refs };
}

/** The served URL path for a built file, including BASE_PREFIX: `window/index.html` -> `/Vitra/window/`. */
function routeOf(rel) {
	if (rel === 'index.html') return `${BASE_PREFIX}/`;
	if (rel.endsWith('/index.html')) return `${BASE_PREFIX}/${rel.slice(0, -'index.html'.length)}`;
	return `${BASE_PREFIX}/${rel}`;
}

function loadThemeSlugs() {
	const themesPath = path.join(SITE_DIR, 'src/data/themes.json');
	if (!existsSync(themesPath)) return new Set();
	const data = JSON.parse(readFileSync(themesPath, 'utf8'));
	return new Set((data.themes ?? []).map((t) => themeSlug(t.name)));
}

function main() {
	if (!existsSync(PUBLIC_DIR) || !statSync(PUBLIC_DIR).isDirectory()) {
		console.error(`check-links: ${PUBLIC_DIR} does not exist; run the build first`);
		process.exit(1);
	}

	const files = walk(PUBLIC_DIR).map((abs) => path.relative(PUBLIC_DIR, abs).split(path.sep).join('/'));
	const fileSet = new Set(files);
	const htmlFiles = files.filter((f) => f.endsWith('.html'));
	const validThemeSlugs = loadThemeSlugs();

	const broken = [];
	const report = (source, ref, reason) => broken.push({ source, ref, reason });

	for (const route of EXPECTED_ROUTES) {
		if (!fileSet.has(route)) report('(site)', route, 'expected page is missing');
	}
	for (const asset of EXPECTED_ASSETS) {
		if (!fileSet.has(asset)) report('(site)', asset, 'expected asset is missing');
	}

	const pages = new Map();
	for (const rel of htmlFiles) {
		const html = readFileSync(path.join(PUBLIC_DIR, rel), 'utf8');
		pages.set(rel, inspectHtml(html));
	}

	let internalLinks = 0;
	let internalAssets = 0;
	let anchors = 0;

	for (const [rel, page] of pages) {
		const base = new URL(routeOf(rel), 'http://site.invalid');
		for (const ref of page.refs) {
			const trimmed = ref.value.trim();
			if (trimmed === '' || EXTERNAL.test(trimmed)) continue;

			let url;
			try {
				url = new URL(trimmed, base);
			} catch {
				report(rel, `${ref.kind}:${ref.value}`, 'not a valid URL');
				continue;
			}

			if (ref.kind === 'a') internalLinks++;
			else internalAssets++;

			const pathname = safeDecode(url.pathname);
			if (BASE_PREFIX) {
				if (pathname !== BASE_PREFIX && !pathname.startsWith(`${BASE_PREFIX}/`)) {
					report(rel, `${ref.kind}:${ref.value}`, `missing base prefix "${BASE_PREFIX}" (resolved to ${pathname})`);
					continue;
				}
			}

			const underBase = BASE_PREFIX ? pathname.slice(BASE_PREFIX.length) : pathname;
			const clean = underBase.replace(/^\/+/, '');
			let target = null;
			if (underBase === '' || underBase.endsWith('/')) {
				if (fileSet.has(`${clean}index.html`)) target = `${clean}index.html`;
			} else if (fileSet.has(clean)) {
				target = clean;
			} else if (fileSet.has(`${clean}/index.html`)) {
				target = `${clean}/index.html`;
			} else if (fileSet.has(`${clean}.html`)) {
				target = `${clean}.html`;
			}

			if (target === null) {
				report(rel, `${ref.kind}:${ref.value}`, `no file for ${pathname}`);
				continue;
			}

			if (ref.kind !== 'a') continue;
			const fragment = url.hash.replace(/^#/, '');
			if (fragment === '') continue;
			anchors++;
			if (fragment.startsWith(':~:')) continue;
			if (fragment === 'top') continue;
			if (fragment.startsWith('theme=')) {
				const slug = safeDecode(fragment.slice('theme='.length));
				if (!validThemeSlugs.has(slug)) {
					report(rel, ref.value, `unknown theme slug "${slug}"`);
				}
				continue;
			}

			const targetPage = pages.get(target);
			if (!targetPage) {
				report(rel, ref.value, `${target} is not an HTML page, so it has no #${fragment}`);
				continue;
			}
			if (!targetPage.ids.has(safeDecode(fragment)) && !targetPage.ids.has(fragment)) {
				report(rel, ref.value, `no element with id "${safeDecode(fragment)}" on ${routeOf(target)}`);
			}
		}
	}

	const summary = `check-links: ${pages.size} pages, ${internalLinks} internal links, ${internalAssets} internal assets/images, ${anchors} anchors (base ${BASE_PATH}): ${broken.length} broken`;
	if (broken.length) {
		for (const b of broken) console.error(`  ${b.source} -> ${b.ref} -> ${b.reason}`);
		console.error(summary);
		process.exit(1);
	}
	console.log(summary);
}

main();
