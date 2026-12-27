import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import { BASE_PATH, REPO_URL, SITE_ORIGIN } from './src/lib/site.mjs';

/** Wraps Markdown tables in a horizontally scrollable container so narrow viewports never overflow the page. */
function rehypeWrapTables() {
	function walk(node) {
		if (!node || !Array.isArray(node.children)) return;
		for (let i = 0; i < node.children.length; i++) {
			const child = node.children[i];
			if (child.type === 'element' && child.tagName === 'table') {
				node.children[i] = {
					type: 'element',
					tagName: 'div',
					properties: { className: ['vt-table-wrap'], tabIndex: 0 },
					children: [child],
				};
			} else {
				walk(child);
			}
		}
	}
	return walk;
}

export default defineConfig({
	site: SITE_ORIGIN,
	base: BASE_PATH,
	outDir: '../../public',
	markdown: {
		rehypePlugins: [rehypeWrapTables],
	},
	integrations: [
		starlight({
			title: 'Vitra',
			description: 'A WinUI 3 style UI library for Roblox written in strict Luau.',
			logo: {
				light: './src/assets/vitra-mark-light.svg',
				dark: './src/assets/vitra-mark-dark.svg',
				alt: 'Vitra',
			},
			favicon: '/favicon.svg',
			social: [
				{
					icon: 'github',
					label: 'GitHub',
					href: REPO_URL,
				},
			],
			customCss: [
				'@fontsource/cascadia-code/400.css',
				'@fontsource/cascadia-code/600.css',
				'./src/styles/custom.css',
			],
			expressiveCode: {
				themes: ['github-dark-default', 'github-light-default'],
				useStarlightUiThemeColors: true,
				styleOverrides: {
					borderRadius: '4px',
					codeFontFamily: "'Cascadia Code', ui-monospace, SFMono-Regular, Menlo, Consolas, monospace",
				},
			},
			sidebar: [
				{
					label: 'Start here',
					items: [
						{ label: 'Overview', link: '/' },
						{ label: 'Getting started', slug: 'getting-started' },
					],
				},
				{
					label: 'Building a window',
					items: [
						{ label: 'Window', slug: 'window' },
						{ label: 'Tabs', slug: 'tabs' },
						{ label: 'Overlays', slug: 'overlays' },
					],
				},
				{
					label: 'Controls',
					items: [
						{ label: 'Controls overview', slug: 'controls' },
						{ label: 'Control reference', slug: 'control-reference' },
						{ label: 'Data grid', slug: 'data-grid' },
						{ label: 'Property grid', slug: 'property-grid' },
						{ label: 'Toolbar', slug: 'toolbar' },
						{ label: 'Splitter', slug: 'splitter' },
						{ label: 'Status bar', slug: 'status-bar' },
					],
				},
				{
					label: 'Look and feel',
					items: [
						{ label: 'Theme gallery', slug: 'themes' },
						{ label: 'Theming and accents', slug: 'theming' },
						{ label: 'Custom fonts', slug: 'custom-fonts' },
						{ label: 'Icons and motion', slug: 'icons-and-motion' },
					],
				},
				{
					label: 'Reference',
					items: [
						{ label: 'Saving settings', slug: 'saving-settings' },
						{ label: 'State and sizing', slug: 'state-and-sizing' },
						{ label: 'WinUI parity', slug: 'winui-parity' },
						{ label: 'Development', slug: 'development' },
						{ label: 'Credits and licenses', slug: 'credits' },
					],
				},
			],
		}),
	],
});
