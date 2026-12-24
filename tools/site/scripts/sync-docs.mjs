#!/usr/bin/env node
// Builds the generated inputs of the documentation site from the repository's
// own Markdown, fonts, screenshots and Theme.luau palettes. Nothing generated
// is committed; run it before `astro dev` or `astro build` (see package.json).
//
//   src/content/docs/         pages (plain .md, two .mdx)
//   src/assets/fonts/         Selawik TTFs + OFL license (bundled via CSS)
//   src/assets/screenshots/   README/docs screenshots (optimized by Astro)
//   src/data/themes.json      built-in themes exported by themes.luau
//   src/data/site.json        version, quick-start code, preview captures
//   public/fonts/LICENSE.txt  Selawik SIL OFL 1.1 license shipped with build
//
// Every expectation is checked: missing headings, broken repo links, missing
// images or failed theme export throw and exit 1.

import { execFileSync } from 'node:child_process';
import { copyFileSync, existsSync, mkdirSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { REPO_BRANCH, REPO_URL, withBase } from '../src/lib/site.mjs';

const SITE_DIR = path.resolve(fileURLToPath(new URL('../', import.meta.url)));
const ROOT = path.resolve(SITE_DIR, '../..');
const BLOB_URL = `${REPO_URL}/blob/${REPO_BRANCH}/`;
const TREE_URL = `${REPO_URL}/tree/${REPO_BRANCH}/`;
const VERBOSE = process.argv.includes('--verbose');

// ---------------------------------------------------------------------------
// Small utilities
// ---------------------------------------------------------------------------

function fail(message) {
	throw new Error(message);
}

function assert(condition, message) {
	if (!condition) fail(message);
}

function readText(rel) {
	const abs = path.join(ROOT, rel);
	assert(existsSync(abs), `missing input file: ${rel}`);
	return readFileSync(abs, 'utf8').replace(/^\uFEFF/, '').replace(/\r\n?/g, '\n');
}

function ensureDir(abs) {
	mkdirSync(abs, { recursive: true });
}

function writeOut(abs, text) {
	ensureDir(path.dirname(abs));
	writeFileSync(abs, text.endsWith('\n') ? text : `${text}\n`);
}

function writeJson(rel, data) {
	writeOut(path.join(SITE_DIR, rel), JSON.stringify(data, null, 2));
}

function trimBlank(lines) {
	let a = 0;
	let b = lines.length;
	while (a < b && lines[a].trim() === '') a++;
	while (b > a && lines[b - 1].trim() === '') b--;
	return lines.slice(a, b);
}

// ---------------------------------------------------------------------------
// Markdown structure (fence-aware, reused from Celer's sync-docs.mjs)
// ---------------------------------------------------------------------------

const FENCE = /^(\s*(?:>\s?)*)(`{3,}|~{3,})(.*)$/;
const HEADING = /^ {0,3}(#{1,6})[ \t]+(.+?)[ \t]*$/;

/** kind per line: 'text', 'open' (opening fence), 'code', 'close' (closing fence). */
function classify(lines) {
	const kinds = new Array(lines.length);
	let open = null;
	for (let i = 0; i < lines.length; i++) {
		const m = FENCE.exec(lines[i]);
		if (!open) {
			if (m && !(m[2][0] === '`' && m[3].includes('`'))) {
				open = { ch: m[2][0], len: m[2].length };
				kinds[i] = 'open';
			} else {
				kinds[i] = 'text';
			}
		} else if (m && m[2][0] === open.ch && m[2].length >= open.len && m[3].trim() === '') {
			open = null;
			kinds[i] = 'close';
		} else {
			kinds[i] = 'code';
		}
	}
	assert(open === null, 'unterminated code fence');
	return kinds;
}

function headingsOf(lines) {
	const kinds = classify(lines);
	const out = [];
	for (let i = 0; i < lines.length; i++) {
		if (kinds[i] !== 'text') continue;
		const m = HEADING.exec(lines[i]);
		if (m) out.push({ index: i, level: m[1].length, text: m[2].replace(/\s+#+\s*$/, '').trim() });
	}
	return out;
}

/** The text of a heading as the browser sees it, which is what the id is made from. */
function headingPlainText(text) {
	return text
		.replace(/!\[([^\]]*)\]\([^)]*\)/g, '$1')
		.replace(/\[([^\]]*)\]\([^)]*\)/g, '$1')
		.replace(/`/g, '')
		.replace(/[*]/g, '')
		.replace(/<[^>]+>/g, '');
}

/** github-slugger, as Astro's heading ids use it. */
function slugify(text) {
	return headingPlainText(text)
		.toLowerCase()
		.replace(/[^\p{L}\p{M}\p{N}\p{Pc}\- ]/gu, '')
		.replace(/ /g, '-');
}

function slugListOf(markdown) {
	const seen = new Map();
	const slugs = [];
	for (const h of headingsOf(markdown.split('\n'))) {
		const base = slugify(h.text);
		const count = seen.get(base) ?? 0;
		seen.set(base, count + 1);
		slugs.push({ ...h, slug: count === 0 ? base : `${base}-${count}` });
	}
	return slugs;
}

function slugSetOf(markdown) {
	return new Set(slugListOf(markdown).map((h) => h.slug));
}

/** Lines of the section with this heading, up to the next heading of the same or higher level. */
function section(markdown, level, matcher, label) {
	const lines = markdown.split('\n');
	const heads = headingsOf(lines);
	const found = heads.filter(
		(h) => h.level === level && (typeof matcher === 'string' ? h.text === matcher : matcher(h.text)),
	);
	assert(found.length === 1, `expected exactly one ${'#'.repeat(level)} section "${label ?? matcher}", found ${found.length}`);
	const head = found[0];
	const next = heads.find((h) => h.index > head.index && h.level <= level);
	const end = next ? next.index : lines.length;
	return { title: head.text, level, slug: slugify(head.text), body: trimBlank(lines.slice(head.index + 1, end)).join('\n') };
}

/** Splits a section body into leading content before child headings and each child heading at `childLevel`. */
function splitChildren(body, childLevel) {
	const lines = body.split('\n');
	const heads = headingsOf(lines).filter((h) => h.level === childLevel);
	if (heads.length === 0) {
		return { lead: trimBlank(lines).join('\n'), children: [] };
	}
	const lead = trimBlank(lines.slice(0, heads[0].index)).join('\n');
	const children = heads.map((head, idx) => {
		const next = heads[idx + 1];
		const end = next ? next.index : lines.length;
		return {
			title: head.text,
			slug: slugify(head.text),
			body: trimBlank(lines.slice(head.index + 1, end)).join('\n'),
		};
	});
	return { lead, children };
}

/** Removes the single leading `# Title` line. The page title comes from frontmatter. */
function stripH1(markdown, file) {
	const lines = markdown.split('\n');
	let first = 0;
	while (first < lines.length && lines[first].trim() === '') first++;
	assert(/^# \S/.test(lines[first] ?? ''), `${file} does not start with a "# Title" line`);
	const rest = lines.slice(first + 1);
	const others = headingsOf(rest).filter((h) => h.level === 1);
	assert(others.length === 0, `${file} has a second level-1 heading: "${others[0]?.text}"`);
	return trimBlank(rest).join('\n');
}

/** Fenced code blocks of a section: [{ info, code, start, end }]. */
function fencedBlocks(markdown) {
	const lines = markdown.split('\n');
	const kinds = classify(lines);
	const blocks = [];
	let current = null;
	for (let i = 0; i < lines.length; i++) {
		if (kinds[i] === 'open') {
			current = { info: FENCE.exec(lines[i])[3].trim(), lines: [], start: i };
		} else if (kinds[i] === 'code') {
			current.lines.push(lines[i]);
		} else if (kinds[i] === 'close') {
			blocks.push({ info: current.info, code: current.lines.join('\n'), start: current.start, end: i });
			current = null;
		}
	}
	return { blocks, lines };
}

// ---------------------------------------------------------------------------
// Link and image rewriting
// ---------------------------------------------------------------------------

// Repository files that have a page of their own on the site (routes without base).
const SITE_ROUTES = {
	'docs/DataGrid.md': '/data-grid/',
	'docs/PropertyGrid.md': '/property-grid/',
	'docs/Toolbar.md': '/toolbar/',
	'docs/Splitter.md': '/splitter/',
	'docs/StatusBar.md': '/status-bar/',
	'docs/WinUI-parity.md': '/winui-parity/',
};

const FRIENDLY_LABELS = {
	'docs/DataGrid.md': 'DataGrid',
	'docs/PropertyGrid.md': 'PropertyGrid',
	'docs/Toolbar.md': 'Toolbar',
	'docs/Splitter.md': 'Splitter',
	'docs/StatusBar.md': 'StatusBar',
	'docs/WinUI-parity.md': 'WinUI parity',
};

const slugCache = new Map();
function slugsOfFile(rel) {
	if (!slugCache.has(rel)) slugCache.set(rel, slugSetOf(readText(rel)));
	return slugCache.get(rel);
}

const rewrittenLinks = [];
const copiedScreenshots = new Map();

/** Copies a repo-relative image into src/assets/screenshots/ and returns the relative path from src/content/docs/. */
function stageImage(repoRel, srcFile) {
	const abs = path.join(ROOT, repoRel);
	assert(existsSync(abs), `${srcFile}: image "${repoRel}" does not exist`);
	const ext = path.extname(repoRel).toLowerCase();
	assert(['.jpg', '.jpeg', '.png', '.webp', '.svg', '.avif'].includes(ext), `${srcFile}: unsupported image type "${repoRel}"`);

	// Preserve subfolder uniqueness if any image lives outside docs/screenshots/.
	const sub = repoRel.startsWith('docs/screenshots/')
		? repoRel.slice('docs/screenshots/'.length)
		: repoRel.replace(/[^a-zA-Z0-9._-]+/g, '-');
	const dest = path.join(SITE_DIR, 'src/assets/screenshots', sub);
	if (!copiedScreenshots.has(repoRel)) {
		ensureDir(path.dirname(dest));
		copyFileSync(abs, dest);
		copiedScreenshots.set(repoRel, sub);
	}
	return { sub, relFromDocs: `../../assets/screenshots/${sub}` };
}

/**
 * Rewrites one link target.
 * `ctx.srcFile` is the repo-relative source file.
 * `ctx.currentRoute` is the unprefixed route of the page being written (e.g. '/window/').
 * `ctx.readmeAnchors` maps README heading slugs to `{ route, fragment }`.
 */
function rewriteTarget(raw, ctx) {
	if (/^(?:https?:|mailto:|tel:)/i.test(raw) || raw.startsWith('//')) return raw;

	if (raw.startsWith('#')) {
		const anchor = raw.slice(1);
		if (!anchor) return raw;
		if (ctx.srcFile === 'README.md') {
			const mapped = ctx.readmeAnchors.get(anchor);
			assert(mapped, `${ctx.srcFile}: link "${raw}" points at a heading that is not mapped to any site page`);
			if (mapped.route === ctx.currentRoute) {
				return mapped.fragment ? `#${mapped.fragment}` : withBase(mapped.route);
			}
			return mapped.fragment ? `${withBase(mapped.route)}#${mapped.fragment}` : withBase(mapped.route);
		}
		assert(slugsOfFile(ctx.srcFile).has(anchor), `${ctx.srcFile}: link "${raw}" points at a heading that does not exist`);
		return ctx.anchorBase ? `${withBase(ctx.anchorBase)}${raw}` : raw;
	}

	const hash = raw.indexOf('#');
	const rel = hash < 0 ? raw : raw.slice(0, hash);
	const anchor = hash < 0 ? '' : raw.slice(hash + 1);
	assert(rel !== '', `${ctx.srcFile}: empty link target "${raw}"`);
	assert(!/^[a-z][a-z0-9+.-]*:/i.test(rel), `${ctx.srcFile}: unsupported link scheme in "${raw}"`);

	const resolved = path.posix.normalize(path.posix.join(path.posix.dirname(ctx.srcFile), decodeURI(rel)));
	assert(!resolved.startsWith('..') && !path.posix.isAbsolute(resolved), `${ctx.srcFile}: link "${raw}" leaves the repository`);
	const abs = path.join(ROOT, resolved);
	assert(existsSync(abs), `${ctx.srcFile}: link "${raw}" points at ${resolved}, which does not exist`);

	const route = SITE_ROUTES[resolved];
	if (route) {
		if (anchor) {
			assert(
				slugsOfFile(resolved).has(anchor),
				`${ctx.srcFile}: link "${raw}" points at "#${anchor}", which is not a heading of ${resolved}`,
			);
		}
		return anchor ? `${withBase(route)}#${anchor}` : withBase(route);
	}

	const isDir = statSync(abs).isDirectory();
	return `${isDir ? TREE_URL : BLOB_URL}${resolved}${anchor ? `#${anchor}` : ''}`;
}

const LINK = /(!?)\[((?:[^\[\]]|\[[^\]]*\])*)\]\(\s*(<[^>]*>|[^)\s]*)(\s+(?:"[^"]*"|'[^']*'))?\s*\)/g;

/** Replaces inline code spans by placeholders so nothing inside them is rewritten. */
function maskCode(line) {
	const spans = [];
	let out = '';
	let i = 0;
	while (i < line.length) {
		if (line[i] !== '`') {
			out += line[i++];
			continue;
		}
		let n = 0;
		while (line[i + n] === '`') n++;
		let found = -1;
		let j = i + n;
		while (j < line.length) {
			const k = line.indexOf('`', j);
			if (k < 0) break;
			let m = 0;
			while (line[k + m] === '`') m++;
			if (m === n) {
				found = k;
				break;
			}
			j = k + m;
		}
		if (found < 0) {
			out += line.slice(i, i + n);
			i += n;
		} else {
			spans.push(line.slice(i, found + n));
			out += `\u0000${spans.length - 1}\u0000`;
			i = found + n;
		}
	}
	return { out, spans };
}

function unmask(text, spans) {
	return text.replace(/\u0000(\d+)\u0000/g, (_, k) => spans[Number(k)]);
}

function rewriteLinksInLine(line, ctx) {
	const refDef = /^(\s{0,3}\[[^\]]+\]:\s*)(\S+)(.*)$/.exec(line);
	assert(
		!refDef || /^(?:https?:|mailto:)/i.test(refDef[2]),
		`${ctx.srcFile}: reference-style link definitions are not supported: ${line.trim()}`,
	);

	const { out, spans } = maskCode(line);
	const replaced = out.replace(LINK, (match, bang, label, rawTarget, title, offset) => {
		let target = rawTarget;
		const angled = target.startsWith('<');
		if (angled) target = target.slice(1, -1);

		if (bang) {
			if (/^(?:https?:|data:)/i.test(target)) return match;
			const resolved = path.posix.normalize(path.posix.join(path.posix.dirname(ctx.srcFile), decodeURI(target)));
			assert(!resolved.startsWith('..') && !path.posix.isAbsolute(resolved), `${ctx.srcFile}: image "${target}" leaves the repository`);
			const { relFromDocs } = stageImage(resolved, ctx.srcFile);
			rewrittenLinks.push(`${ctx.srcFile}: img ${target} -> ${relFromDocs}`);
			return `![${unmask(label, spans)}](${relFromDocs}${title ?? ''})`;
		}

		const next = rewriteTarget(target, ctx);
		if (next === target) return match;

		let text = unmask(label, spans);
		const bare = target.split('#')[0];
		const normalized = path.posix.normalize(path.posix.join(path.posix.dirname(ctx.srcFile), bare));
		if (text.trim() === bare && FRIENDLY_LABELS[normalized]) {
			let friendly = FRIENDLY_LABELS[normalized];
			const prefix = out.slice(0, offset).replace(/^\s*(?:[-*+]\s+|>\s*|\d+\.\s+)*/, '');
			if (prefix === '' || /[.!?]\s+$/.test(prefix)) friendly = friendly[0].toUpperCase() + friendly.slice(1);
			text = friendly;
		}
		rewrittenLinks.push(`${ctx.srcFile}: ${target} -> ${next}  [${text}]`);
		return `[${text}](${next}${title ?? ''})`;
	});
	return unmask(replaced, spans);
}

/**
 * Rewrites links and images, normalizes `lua` code fences to `luau`, and shifts headings by `ctx.shift`.
 */
function transform(markdown, ctx) {
	const lines = markdown.split('\n');
	const kinds = classify(lines);
	const shift = ctx.shift ?? 0;
	for (let i = 0; i < lines.length; i++) {
		if (kinds[i] === 'open') {
			const m = FENCE.exec(lines[i]);
			const words = m[3].trim().split(/\s+/);
			if (words[0] === 'lua') {
				words[0] = 'luau';
				lines[i] = `${m[1]}${m[2]}${words.join(' ')}`;
			}
		} else if (kinds[i] === 'text') {
			const h = HEADING.exec(lines[i]);
			if (h && shift !== 0) {
				const level = h[1].length + shift;
				assert(level >= 1 && level <= 6, `${ctx.srcFile}: heading "${h[2]}" would move to level ${level}`);
				lines[i] = `${'#'.repeat(level)} ${h[2]}`;
			}
			lines[i] = rewriteLinksInLine(lines[i], ctx);
		}
	}
	return lines.join('\n');
}

// ---------------------------------------------------------------------------
// Frontmatter & MDX safety
// ---------------------------------------------------------------------------

function frontmatter({ title, description, template, toc }) {
	const lines = ['---', `title: ${JSON.stringify(title)}`, `description: ${JSON.stringify(description)}`];
	if (template) lines.push(`template: ${template}`);
	lines.push('editUrl: false');
	if (toc === false) lines.push('tableOfContents: false');
	else if (toc) lines.push(`tableOfContents: { minHeadingLevel: ${toc.min}, maxHeadingLevel: ${toc.max} }`);
	lines.push('---', '');
	return lines.join('\n');
}

function assertMdxSafe(name, text) {
	const lines = text.replace(/^---\n[\s\S]*?\n---\n/, '').split('\n');
	const kinds = classify(lines);
	lines.forEach((line, i) => {
		if (kinds[i] !== 'text') return;
		if (/^\s*(?:import\s|<\/?[A-Z][A-Za-z]*[\s/>])/.test(line)) return;
		const prose = maskCode(line).out;
		assert(!/[{}<]/.test(prose), `${name}:${i + 1}: raw "{", "}" or "<" in MDX prose: ${line.trim()}`);
	});
}

// ---------------------------------------------------------------------------
// Theme export, fonts, version, quick start & preview captures
// ---------------------------------------------------------------------------

function exportThemes() {
	execFileSync('lune', ['run', 'tools/site/scripts/themes.luau'], {
		cwd: ROOT,
		stdio: VERBOSE ? 'inherit' : 'pipe',
	});
	const outPath = path.join(SITE_DIR, 'src/data/themes.json');
	assert(existsSync(outPath), 'themes.luau did not write tools/site/src/data/themes.json');
	const parsed = JSON.parse(readFileSync(outPath, 'utf8'));
	assert(Array.isArray(parsed.themes) && parsed.themes.length > 0, 'themes.json has no themes');
	for (const theme of parsed.themes) {
		assert(typeof theme.name === 'string' && theme.name.length > 0, 'theme entry missing name');
		assert(['windows', 'contrast', 'more'].includes(theme.kind), `theme "${theme.name}" has unexpected kind "${theme.kind}"`);
		assert(typeof theme.dark === 'boolean', `theme "${theme.name}" missing boolean dark`);
		assert(theme.colors && typeof theme.colors.LayerFillAlt === 'string', `theme "${theme.name}" missing LayerFillAlt`);
		assert(theme.colors && typeof theme.colors.AccentFillDefault === 'string', `theme "${theme.name}" missing AccentFillDefault`);
		assert(theme.numbers && typeof theme.numbers.SubtleFillHoverTransparency === 'number', `theme "${theme.name}" missing SubtleFillHoverTransparency`);
	}
	return parsed.themes;
}

function copyFonts() {
	const files = ['selawk.ttf', 'selawksb.ttf', 'LICENSE.txt'];
	const srcAssetFontsDir = path.join(SITE_DIR, 'src/assets/fonts');
	const publicFontsDir = path.join(SITE_DIR, 'public/fonts');
	rmSync(srcAssetFontsDir, { recursive: true, force: true });
	rmSync(publicFontsDir, { recursive: true, force: true });
	ensureDir(srcAssetFontsDir);
	ensureDir(publicFontsDir);
	for (const file of files) {
		const src = path.join(ROOT, 'assets/fonts', file);
		assert(existsSync(src), `missing font asset: assets/fonts/${file}`);
		copyFileSync(src, path.join(srcAssetFontsDir, file));
	}
	copyFileSync(path.join(ROOT, 'assets/fonts/LICENSE.txt'), path.join(publicFontsDir, 'LICENSE.txt'));
}

function readVersion() {
	const src = readText('src/init.luau');
	const m = /\bVersion\s*=\s*"([^"]+)"/.exec(src);
	assert(m, 'src/init.luau has no Version = "..."');
	return m[1];
}

function extractQuickStart(readme) {
	const installSec = section(readme, 2, 'Installation & Quick Start');
	const { blocks } = fencedBlocks(installSec.body);
	const luauBlock = blocks.find((b) => b.info.split(/\s+/)[0] === 'luau' || b.info.split(/\s+/)[0] === 'lua');
	assert(luauBlock, 'README.md "## Installation & Quick Start" has no luau/lua fenced code block');
	return { code: luauBlock.code };
}

function tableCells(line) {
	return line
		.trim()
		.replace(/^\|/, '')
		.replace(/\|$/, '')
		.split('|')
		.map((c) => c.trim());
}

/** Parses README "## Preview" screenshots (preserving labels and alt text from the Markdown). */
function extractPreviews(readme) {
	const previewSec = section(readme, 2, 'Preview');
	const lines = previewSec.body.split('\n');
	const shots = [];
	const imgRe = /^!\[([^\]]*)\]\(([^)\s]+)\)$/;

	let lastLabels = [];
	for (const line of lines) {
		if (!line.trim().startsWith('|')) continue;
		const cells = tableCells(line);
		if (cells.every((c) => /^:?-{2,}:?$/.test(c))) continue;
		const hasImages = cells.some((c) => imgRe.test(c));
		if (hasImages) {
			cells.forEach((cell, idx) => {
				const m = imgRe.exec(cell);
				if (!m) return;
				const alt = m[1].trim();
				const rawPath = decodeURI(m[2].trim());
				assert(!rawPath.startsWith('..') && !path.posix.isAbsolute(rawPath), `README Preview: invalid image "${rawPath}"`);
				const { sub } = stageImage(path.posix.normalize(rawPath), 'README.md');
				const label = (lastLabels[idx] || alt).replace(/\*\*/g, '').trim();
				shots.push({ label, alt: alt || label, file: sub });
			});
		} else {
			lastLabels = cells.map((c) => c.replace(/\*\*/g, '').trim());
		}
	}

	// Fallback if Preview switches from a table to standalone image paragraphs.
	if (shots.length === 0) {
		for (const m of previewSec.body.matchAll(/!\[([^\]]*)\]\(([^)\s]+)\)/g)) {
			const alt = m[1].trim();
			const rawPath = decodeURI(m[2].trim());
			const { sub } = stageImage(path.posix.normalize(rawPath), 'README.md');
			shots.push({ label: alt, alt, file: sub });
		}
	}

	assert(shots.length > 0, 'README.md "## Preview" has no screenshot images');
	return shots;
}

// ---------------------------------------------------------------------------
// Main sync pipeline
// ---------------------------------------------------------------------------

function assembleSectionWithChildren(parentSec, { exclude = [], requireChildren = [], includeHeading = false } = {}) {
	const { lead, children } = splitChildren(parentSec.body, 3);
	const childTitles = new Set(children.map((c) => c.title));
	for (const req of requireChildren) {
		assert(childTitles.has(req), `README.md "## ${parentSec.title}" is missing required "### ${req}" subsection`);
	}
	const excludeSet = new Set(exclude);
	const parts = [];
	if (includeHeading) parts.push(`## ${parentSec.title}`);
	if (lead) parts.push(lead);
	for (const child of children) {
		if (excludeSet.has(child.title)) continue;
		parts.push(`### ${child.title}\n\n${child.body}`);
	}
	return { markdown: parts.join('\n\n'), children };
}

function main() {
	assert(existsSync(path.join(ROOT, 'src/init.luau')), `${ROOT} does not look like the Vitra repository (no src/init.luau)`);

	const docsDir = path.join(SITE_DIR, 'src/content/docs');
	const screenshotsDir = path.join(SITE_DIR, 'src/assets/screenshots');
	for (const dir of [docsDir, screenshotsDir]) {
		rmSync(dir, { recursive: true, force: true });
		ensureDir(dir);
	}
	ensureDir(path.join(SITE_DIR, 'src/data'));

	// 1. Export themes via Lune and copy Selawik fonts + license.
	const themes = exportThemes();
	copyFonts();

	// 2. Read repo Markdown sources.
	const version = readVersion();
	const readme = readText('README.md');
	const dataGridDoc = readText('docs/DataGrid.md');
	const propertyGridDoc = readText('docs/PropertyGrid.md');
	const toolbarDoc = readText('docs/Toolbar.md');
	const splitterDoc = readText('docs/Splitter.md');
	const statusBarDoc = readText('docs/StatusBar.md');
	const parityDoc = readText('docs/WinUI-parity.md');

	// 3. Extract landing data (quick start code & real Studio preview captures).
	const quickstart = extractQuickStart(readme);
	const previews = extractPreviews(readme);
	writeJson('src/data/site.json', { version, repoUrl: REPO_URL, quickstart, previews });

	// 4. Split README.md strictly by headings.
	const installSec = section(readme, 2, 'Installation & Quick Start');
	const highlightsSec = section(readme, 2, 'Highlights');
	const windowSec = section(readme, 2, 'Window');
	const tabsSec = section(readme, 2, 'Tabs');
	const controlsSec = section(readme, 2, 'Sections & Controls');
	const overlaysSec = section(readme, 2, 'Overlays');
	const themingSec = section(readme, 2, 'Theming & Accent Colors');
	const configSec = section(readme, 2, (t) => t.startsWith('Settings Persistence'), 'Settings Persistence');
	const iconsSec = section(readme, 2, 'Icons, Motion & Engine Features');
	const fluxSec = section(readme, 2, 'Flux, Sizing & Core Conventions');
	const devSec = section(readme, 2, 'Development, Building & Testing');
	const demoSec = section(readme, 2, 'Demo Place');
	const layoutSec = section(readme, 2, 'Project Layout');
	const noticesSec = section(readme, 2, 'Third-Party Notices');
	const creditsSec = section(readme, 2, 'Credits');
	const licenseSec = section(readme, 2, 'License');

	const windowAssembled = assembleSectionWithChildren(windowSec, {
		requireChildren: ['Window behavior & methods', 'Window placement'],
	});
	const tabsAssembled = assembleSectionWithChildren(tabsSec, {
		requireChildren: ['Categories and groups', 'Title bar search'],
	});
	const controlsAssembled = assembleSectionWithChildren(controlsSec, {
		exclude: ['Section control reference'],
		requireChildren: [
			'Built-in icons',
			'Section control reference',
			'Keyboard accelerators',
			'Drag to reorder',
			'Input behavior notes',
		],
	});
	const controlRefSub = controlsAssembled.children.find((c) => c.title === 'Section control reference');
	assert(controlRefSub && controlRefSub.body.length > 0, 'README.md "### Section control reference" is empty');

	const themingAssembled = assembleSectionWithChildren(themingSec, {
		exclude: ['Custom fonts'],
		requireChildren: [
			'Appearance settings',
			'Custom fonts',
			'Backdrops and player preferences',
			'Accent title bar and window borders',
			'Exact Windows accent palette',
		],
	});
	const customFontsSub = themingAssembled.children.find((c) => c.title === 'Custom fonts');
	assert(customFontsSub && customFontsSub.body.length > 0, 'README.md "### Custom fonts" is empty');

	const iconsAssembled = assembleSectionWithChildren(iconsSec, {
		requireChildren: ['Fluent icons', 'Motion', 'Engine feature detection'],
	});

	// 5. Define every plain Markdown page along with heading shift & source metadata.
	const markdownPages = [
		{
			slug: 'getting-started',
			title: 'Getting started',
			description: 'Install Vitra in ReplicatedStorage and create your first window, tab, section and controls.',
			srcFile: 'README.md',
			shift: 0,
			rawBody: `${installSec.body}\n\n## ${highlightsSec.title}\n\n${highlightsSec.body}`,
			rootAnchors: [installSec.slug],
		},
		{
			slug: 'window',
			title: 'Window',
			description: 'Create windows, configure options, handle placement, focus, and window methods.',
			srcFile: 'README.md',
			shift: -1,
			rawBody: windowAssembled.markdown,
			rootAnchors: [windowSec.slug],
		},
		{
			slug: 'tabs',
			title: 'Tabs',
			description: 'Organize pages with tabs, badges, expandable navigation groups, and title bar search.',
			srcFile: 'README.md',
			shift: -1,
			rawBody: tabsAssembled.markdown,
			rootAnchors: [tabsSec.slug],
		},
		{
			slug: 'overlays',
			title: 'Overlays',
			description: 'Dialogs, notifications, teaching tips, menu flyouts, command bar flyouts and custom flyouts.',
			srcFile: 'README.md',
			shift: -1,
			rawBody: overlaysSec.body,
			rootAnchors: [overlaysSec.slug],
		},
		{
			slug: 'controls',
			title: 'Controls overview',
			description: 'Section layouts, built-in Fluent icons, tooltips, keyboard accelerators, drag to reorder and input notes.',
			srcFile: 'README.md',
			shift: -1,
			rawBody: controlsAssembled.markdown,
			rootAnchors: [controlsSec.slug],
		},
		{
			slug: 'control-reference',
			title: 'Control reference',
			description: 'Reference tables for all Vitra section controls, options and callbacks.',
			srcFile: 'README.md',
			shift: -2,
			rawBody: controlRefSub.body,
			rootAnchors: [controlRefSub.slug],
			toc: { min: 2, max: 3 },
		},
		{
			slug: 'data-grid',
			title: 'Data grid',
			description: 'Virtualized data grid with sorting, frozen columns, column reordering, grouping and inline editing.',
			srcFile: 'docs/DataGrid.md',
			shift: 0,
			rawBody: stripH1(dataGridDoc, 'docs/DataGrid.md'),
		},
		{
			slug: 'property-grid',
			title: 'Property grid',
			description: 'Categorized property inspector with type glyphs, expandable trees, links and filtering.',
			srcFile: 'docs/PropertyGrid.md',
			shift: 0,
			rawBody: stripH1(propertyGridDoc, 'docs/PropertyGrid.md'),
		},
		{
			slug: 'toolbar',
			title: 'Toolbar',
			description: 'Compact wrapping toolbar strip with search boxes, dropdowns, toggles and command buttons.',
			srcFile: 'docs/Toolbar.md',
			shift: 0,
			rawBody: stripH1(toolbarDoc, 'docs/Toolbar.md'),
		},
		{
			slug: 'splitter',
			title: 'Splitter',
			description: 'Resizable horizontal or vertical split panes hosting controls and filling layouts.',
			srcFile: 'docs/Splitter.md',
			shift: 0,
			rawBody: stripH1(splitterDoc, 'docs/Splitter.md'),
		},
		{
			slug: 'status-bar',
			title: 'Status bar',
			description: 'Window footer bar with text segments, severity indicators, progress bars and separators.',
			srcFile: 'docs/StatusBar.md',
			shift: 0,
			rawBody: stripH1(statusBarDoc, 'docs/StatusBar.md'),
		},
		{
			slug: 'theming',
			title: 'Theming and accents',
			description: 'Windows 11 accent ramps, appearance snapshots, backdrops, player accessibility and contrast themes.',
			srcFile: 'README.md',
			shift: -1,
			rawBody: themingAssembled.markdown,
			rootAnchors: [themingSec.slug],
		},
		{
			slug: 'custom-fonts',
			title: 'Custom fonts',
			description: 'Load Selawik, Segoe UI or custom TTF and OTF fonts at runtime with Vitra.Fonts.',
			srcFile: 'README.md',
			shift: -2,
			rawBody: customFontsSub.body,
			rootAnchors: [customFontsSub.slug],
		},
		{
			slug: 'icons-and-motion',
			title: 'Icons and motion',
			description: 'Embedded Fluent System Icons masks, WinUI timing and motion settings, and engine feature detection.',
			srcFile: 'README.md',
			shift: -1,
			rawBody: iconsAssembled.markdown,
			rootAnchors: [iconsSec.slug],
		},
		{
			slug: 'saving-settings',
			title: 'Saving settings',
			description: 'Explicit JSON save and load profiles with Vitra.Config and pluggable storage adapters.',
			srcFile: 'README.md',
			shift: -1,
			rawBody: configSec.body,
			rootAnchors: [configSec.slug],
		},
		{
			slug: 'flux-and-sizing',
			title: 'Flux and sizing',
			description: 'Embedded Flux reactivity, Maid lifecycle management, logical scaling and strict Luau conventions.',
			srcFile: 'README.md',
			shift: -1,
			rawBody: fluxSec.body,
			rootAnchors: [fluxSec.slug],
		},
		{
			slug: 'winui-parity',
			title: 'WinUI parity',
			description: 'Comparison against the WinUI 3 Gallery catalog, control metrics and Studio verification notes.',
			srcFile: 'docs/WinUI-parity.md',
			shift: 0,
			rawBody: stripH1(parityDoc, 'docs/WinUI-parity.md'),
		},
		{
			slug: 'development',
			title: 'Development',
			description: 'Building standalone artifacts, running offline Lune tests, the demo place and repository layout.',
			srcFile: 'README.md',
			shift: 0,
			rawBody: [
				`## ${devSec.title}\n\n${devSec.body}`,
				`## ${demoSec.title}\n\n${demoSec.body}`,
				`## ${layoutSec.title}\n\n${layoutSec.body}`,
			].join('\n\n'),
		},
		{
			slug: 'credits',
			title: 'Credits and licenses',
			description: 'Third-party notices, credits and the MIT license for Vitra.',
			srcFile: 'README.md',
			shift: 0,
			rawBody: [
				`## ${noticesSec.title}\n\n${noticesSec.body}`,
				`## ${creditsSec.title}\n\n${creditsSec.body}`,
				`## ${licenseSec.title}\n\n${licenseSec.body}`,
			].join('\n\n'),
		},
	];

	// 6. Build the README anchor map so every `#heading` link resolves to the page now holding it.
	const readmeAnchors = new Map();
	readmeAnchors.set('preview', { route: '/', fragment: 'in-roblox-studio' });
	for (const page of markdownPages) {
		if (page.srcFile !== 'README.md') continue;
		const route = `/${page.slug}/`;
		for (const rootSlug of page.rootAnchors ?? []) {
			readmeAnchors.set(rootSlug, { route, fragment: null });
		}
		for (const h of slugListOf(page.rawBody)) {
			if (!readmeAnchors.has(h.slug)) {
				readmeAnchors.set(h.slug, { route, fragment: h.slug });
			}
		}
	}

	// 7. Transform and emit all plain Markdown pages.
	for (const page of markdownPages) {
		const route = `/${page.slug}/`;
		const body = transform(page.rawBody, {
			srcFile: page.srcFile,
			currentRoute: route,
			shift: page.shift,
			readmeAnchors,
		});
		const toc = page.toc ?? { min: 2, max: 3 };
		writeOut(
			path.join(docsDir, `${page.slug}.md`),
			`${frontmatter({ title: page.title, description: page.description, toc })}\n${body}\n`,
		);
	}

	// 8. Emit MDX pages (landing page and Theme gallery).
	const mdx = {};

	mdx.index = `${frontmatter({
		title: 'Vitra',
		description: 'A WinUI 3 style UI library for Roblox written in strict Luau.',
		template: 'splash',
	})}
import HomeLanding from '../../components/HomeLanding.astro';
import site from '../../data/site.json';
import themesData from '../../data/themes.json';

<HomeLanding site={site} themes={themesData.themes} />
`;

	mdx.themes = `${frontmatter({
		title: 'Theme gallery',
		description: 'Preview every built-in Vitra theme live and copy the matching SetTheme call.',
		toc: false,
	})}
import ThemeExplorer from '../../components/ThemeExplorer.astro';
import themesData from '../../data/themes.json';

Pick a theme to see it on the window, then copy the \`SetTheme\` call. The colors come straight from \`src/Core/Theme.luau\`. For accents, backdrops and saved appearance settings, see [Theming and accents](${withBase('/theming/')}).

<ThemeExplorer themes={themesData.themes} mode="gallery" />
`;

	for (const [name, text] of Object.entries(mdx)) {
		assertMdxSafe(`${name}.mdx`, text);
		writeOut(path.join(docsDir, `${name}.mdx`), text);
	}

	// Verify skipped internal prompt doc was not emitted.
	assert(!existsSync(path.join(docsDir, 'CODEX_WINUI3_PARITY_PROMPT.md')), 'internal prompt doc should not be emitted');

	if (VERBOSE) {
		for (const l of rewrittenLinks) console.log(`  link ${l}`);
	}
	const totalPages = markdownPages.length + Object.keys(mdx).length;
	console.log(
		`sync-docs: v${version}; ${totalPages} pages (${markdownPages.length} md, ${Object.keys(mdx).length} mdx), ` +
			`${themes.length} themes, ${previews.length} previews, ${copiedScreenshots.size} screenshots, ${rewrittenLinks.length} rewritten links`,
	);
}

try {
	main();
} catch (error) {
	console.error(`sync-docs: ${error instanceof Error ? error.message : error}`);
	process.exit(1);
}
