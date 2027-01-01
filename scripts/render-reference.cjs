// Render a fixed set of public release references from pinned source, never the working tree.
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const { execFileSync } = require('node:child_process');
const references = {
  'docs/conformance.md': 'conformance.html',
  'docs/release-evidence.md': 'evidence.html',
  'CHANGELOG.md': 'changelog.html',
  'vh-lsp-vscode/CHANGELOG.md': 'extension-changelog.html',
  'vh-packaging/GETTING-STARTED.md': 'getting-started.html',
  'vh-packaging/CUSTOM-ALIENS.md': 'custom-aliens.html',
  'examples/world-first/README.md': 'world-first.html'
};
const worldProject = 'examples/world-first/';
const worldInput = /^(?:[\w.-]+\.(?:vh|json)|\.variohyve-project)$/;
// Publish only reviewed starter inputs. Keep each library's Checks.vh separate.
const starterLibraries = {
  'native-exceptions': ['Callback', 'Checks', 'DiagnosticChecks', 'Diagnostics', 'EnsureChecks',
    'Exceptions', 'GuardChecks', 'RaiseChecks', 'ScalarFree'],
  'native-recovery': ['Checks', 'Recording', 'Recovery', 'Simulation']
};
const starterFiles = new Map(Object.entries(starterLibraries).flatMap(([library, names]) =>
  names.map(name => [`vh-source/lib/${library}/${name}.vh`, `${library}/${name}.vh`])));

function hasStarterGuides(version) {
  const [major, minor] = version.split('.').map(Number);
  return major > 0 || minor >= 11;
}

function releaseReferences(version) {
  if (!hasStarterGuides(version)) return references;
  const pages = { ...references };
  for (const library of Object.keys(starterLibraries)) {
    pages[`vh-source/lib/${library}/README.md`] = `${library}.html`;
  }
  if (version === '0.11.0') pages['docs/evals/preview-0110.md'] = 'vm-measurements.html';
  return pages;
}

// The changelog and evidence name the starter paths as inline code, including
// in tables. Preserve the code and avoid changing fenced examples or links.
function linkStarterGuides(tokens, Token, sourceFile) {
  for (const token of tokens) {
    if (token.type !== 'inline') continue;
    let linked = false;
    token.children = token.children.flatMap(child => {
      if (child.type === 'link_open') linked = true;
      if (child.type === 'link_close') linked = false;
      if (linked || child.type !== 'code_inline') return [child];
      const library = /^lib\/([^/]+)(?:\/README\.md)?$/.exec(child.content)?.[1];
      if (!Object.hasOwn(starterLibraries, library)) return [child];
      const open = new Token('link_open', 'a', 1);
      open.attrSet('href', path.posix.relative(path.posix.dirname(sourceFile), `vh-source/lib/${library}/README.md`));
      return [open, child, new Token('link_close', 'a', -1)];
    });
  }
}

function assignHeadingIds(tokens) {
  // Use rendered inline text, so emphasis and link destinations do not enter IDs.
  const plainText = children => (children || []).map(token => {
    if (token.type === 'text' || token.type === 'code_inline') return token.content;
    if (token.type === 'image') return plainText(token.children);
    if (token.type === 'softbreak' || token.type === 'hardbreak') return ' ';
    return '';
  }).join('');
  const used = new Set(['reference']); // The page's main/skip-link target.
  for (let index = 0; index < tokens.length; index++) {
    if (tokens[index].type !== 'heading_open') continue;
    const base = plainText(tokens[index + 1]?.children).trim().toLowerCase()
      .replace(/[^\p{L}\p{N}\p{M}_ -]/gu, '').replace(/ /g, '-');
    let id = base;
    for (let suffix = 1; used.has(id); suffix++) id = `${base}-${suffix}`;
    used.add(id);
    tokens[index].attrSet('id', id);
  }
}

function referenceTarget(href, version, commit, sourceFile = 'docs/conformance.md') {
  if (/^https:\/\/github\.com\/plug-obp\/variohyve(?:\/|$)/.test(href)) return { href, privateSource: true };
  if (/^(?:[a-z]+:|\/\/|#)/i.test(href)) return { href, privateSource: false };
  const hash = href.indexOf('#');
  const suffix = hash < 0 ? '' : href.slice(hash);
  const pathname = decodeURIComponent(hash < 0 ? href : href.slice(0, hash));
  const source = path.posix.normalize(path.posix.join(path.posix.dirname(sourceFile), pathname));
  // The download page has a Lean quick start from v0.9.0 onward.
  const [major, minor] = version.split('.').map(Number);
  if (version === '0.10.0' || (sourceFile === 'CHANGELOG.md' && hasStarterGuides(version))) {
    if (source === 'docs/benchmarking.md' && suffix === '#provider-memory-and-collection-pauses') {
      return { href: `/variohyve-benchmarks/dev/bench/0.10.0/${suffix}`, privateSource: false };
    }
    if (source === 'vh-lean/platform/mixed-deployment.md' && suffix === '#upgrading-an-existing-deployment') {
      const release = version === '0.10.0' ? '../' : '/variohyve-benchmarks/preview/versions/0.10.0/';
      return { href: release + suffix, privateSource: false };
    }
  }
  if (source === 'vh-lean/semantics/native-artifacts.md' && suffix === '#relocatable-native-bundle'
      && sourceFile === 'docs/release-evidence.md' && (major > 0 || minor >= 9)) {
    return { href: '../#lean', privateSource: false };
  }
  const pages = releaseReferences(version);
  if (Object.hasOwn(pages, source)) return { href: pages[source] + suffix, privateSource: false };
  if (hasStarterGuides(version) && starterFiles.has(source)) {
    return { href: starterFiles.get(source) + suffix, privateSource: false };
  }
  if (source.startsWith(worldProject) && worldInput.test(source.slice(worldProject.length))) {
    return { href: 'world-first/' + source.slice(worldProject.length) + suffix, privateSource: false };
  }
  if (source.startsWith('docs/spec/src/')) {
    const chapter = source.slice('docs/spec/src/'.length);
    return { href: '/variohyve-benchmarks/spec/' + (chapter === 'SUMMARY.md' ? 'index.html' : chapter.replace(/\.md$/, '.html')) + suffix, privateSource: false };
  }
  if (source.startsWith('docs/Learn VarioHyve/')) {
    const lesson = source.slice('docs/Learn VarioHyve/'.length).replace(/README\.md$/, 'index.html').replace(/\.md$/, '.html');
    return { href: `/variohyve-benchmarks/preview/versions/${version}/learn/` + lesson + suffix, privateSource: false };
  }
  if (source.startsWith('../') || path.posix.isAbsolute(source)) throw new Error('Reference escapes the source repository');
  return { href: `https://github.com/plug-obp/variohyve/blob/${commit}/` + source.split('/').map(encodeURIComponent).join('/') + suffix, privateSource: true };
}

function render(sourceRepository, commit, version, destination, markdownModule) {
  if (!/^[0-9a-f]{40}$/.test(commit)) throw new Error('Expected the full source commit');
  if (!/^\d+\.\d+\.\d+$/.test(version)) throw new Error('Expected the release version');
  const MarkdownIt = require(path.resolve(markdownModule));
  const hljs = require(path.join(sourceRepository, 'docs/spec/theme/highlight.js'));
  const sharedHighlight = require(path.join(sourceRepository, 'docs/spec/highlighting/render.cjs'));
  fs.mkdirSync(destination, { recursive: true });
  const show = file => execFileSync('git', ['-C',sourceRepository,'show',`${commit}:${file}`],{encoding:'utf8'});
  const worldFiles = execFileSync('git', ['-C', sourceRepository, 'ls-tree', '-r', '--name-only',
    commit, '--', worldProject], { encoding: 'utf8' }).split('\n').filter(Boolean);
  const projectFiles = worldFiles.filter(file => file === worldProject + 'README.md'
    || worldInput.test(file.slice(worldProject.length)));
  let projectDownloads = '';
  if (projectFiles.length) {
    const folder = path.join(destination, 'world-first');
    fs.mkdirSync(folder, { recursive: true });
    const links = [];
    for (const file of projectFiles) {
      const name = file.slice(worldProject.length);
      fs.writeFileSync(path.join(folder, name), show(file));
      links.push(`<li><a href="world-first/${encodeURIComponent(name)}">${name}</a></li>`);
    }
    const zip = 'world-first-' + version + '.zip';
    execFileSync('git', ['-C', sourceRepository, 'archive', '--format=zip',
      '--output=' + path.resolve(destination, zip), commit, '--', ...projectFiles]);
    projectDownloads = `<h2 id="project-files">Project files</h2><p><a class="button" download href="${zip}">Download the complete station project (ZIP)</a></p><ul>${links.join('')}</ul>`;
  }
  const pages = releaseReferences(version);
  if (hasStarterGuides(version)) {
    for (const [file, output] of starterFiles) {
      fs.mkdirSync(path.join(destination, path.dirname(output)), { recursive: true });
      fs.writeFileSync(path.join(destination, output), show(file));
    }
  }
  for (const [sourceFile, output] of Object.entries(pages)) {
    if (sourceFile === worldProject + 'README.md' && !worldFiles.includes(sourceFile)) continue;
    const markdown = show(sourceFile);
    const md = new MarkdownIt({
      html: false, linkify: false,
      highlight(code, language) {
        if (!language || !hljs.getLanguage(language)) return '';
        const highlighted = ['vh', 'java'].includes(language)
          ? sharedHighlight.html(code, language) : hljs.highlight(language, code, true).value;
        return `<pre><code class="hljs language-${md.utils.escapeHtml(language)}">${highlighted}</code></pre>\n`;
      }
    });
    md.core.ruler.push('reference_heading_ids', state => assignHeadingIds(state.tokens));
    const releaseOverview = output === 'changelog.html' || output === 'evidence.html';
    if (releaseOverview && hasStarterGuides(version)) {
      md.core.ruler.push('starter_guides', state => linkStarterGuides(state.tokens, state.Token, sourceFile));
    }
    const measurements = releaseOverview && pages['docs/evals/preview-0110.md']
      ? '<p><a href="vm-measurements.html">0.11.0 preview audit and VM measurements</a></p>' : '';
    const baseLink = md.renderer.rules.link_open || ((tokens, index, options, env, self) => self.renderToken(tokens, index, options));
    md.renderer.rules.link_open = (tokens, index, options, env, self) => {
      const token = tokens[index];
      const target = referenceTarget(token.attrGet('href'), version, commit, sourceFile);
      token.attrSet('href', target.href);
      if (target.privateSource) token.attrSet('title', 'Private source repository; access required');
      return baseLink(tokens, index, options, env, self);
    };
    const title = md.utils.escapeHtml(/^# (.+)$/m.exec(markdown)?.[1] || 'Release reference');
    const sourceUrl = `https://github.com/plug-obp/variohyve/blob/${commit}/${sourceFile}`;
    fs.writeFileSync(path.join(destination, output), `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>${title} · VarioHyve v${version}</title><link rel="stylesheet" href="../preview.css"><link rel="stylesheet" href="../learn/learn.css"><link rel="stylesheet" href="../learn/highlight.css"></head>
<body><a class="skip" href="#reference">Skip to reference</a><header class="site-header wrap"><a class="wordmark" href="../">VarioHyve<span aria-hidden="true">.</span></a><nav aria-label="Release navigation"><a href="../learn/">Tutorial</a><a href="../#downloads">Downloads</a></nav></header>
<main id="reference" class="lesson"><p class="eyebrow">RELEASE REFERENCE · V${version}</p><p>This public reference is rendered from the v${version} source commit <code>${commit}</code>. The specification, tutorial, packaging guides and published example files are available here. Links to other source and tests open the private repository and require access.</p>${measurements}${md.render(markdown)}${output === 'world-first.html' ? projectDownloads : ''}${output === 'evidence.html' ? '<h2 id=theorem-statements>Selected theorem statements</h2><p><a href=theorem-statements.json download>Download exact declarations, premises and source hashes</a>. The file identifies its source revision and toolchain. It is statement evidence, not a replayable proof bundle.</p><p><a href=../manifest.json>Release validation, commands and artifact hashes</a></p>' : ''}</main>
<footer class="wrap"><p>Supplemental reference · VarioHyve v${version}</p><a href="${sourceUrl}" title="Private source repository; access required">Pinned Markdown source (access required)</a></footer></body></html>
`);
  }

  const theoremFiles = [
    'vh-lean/semantics/VarioHyve/Semantics/Refinement/SourceAdequacy.lean',
    'vh-lean/semantics/VarioHyve/Semantics/Refinement/LanguageImmutable.lean'
  ];
  const evidence = {source_commit:commit, release:version,
    lean_toolchain:show('vh-lean/lean-toolchain').trim(),
    scope:'Selected exact declarations and premises; definitions and proof dependencies are required for independent replay.',
    files:theoremFiles.map(file => {
      const source = show(file);
      const declarations = [...source.matchAll(/^theorem [\s\S]*?(?= := by)/gm)].map(match=>match[0]);
      if (!declarations.length) throw new Error(`No theorem declarations in ${file}`);
      return {path:file, sha256:crypto.createHash('sha256').update(source).digest('hex'),
        imports:source.split('\n').filter(line=>line.startsWith('import ')),
        namespaces:source.split('\n').filter(line=>line.startsWith('namespace ') || line.startsWith('open ')), declarations};
    })};
  fs.writeFileSync(path.join(destination,'theorem-statements.json'), JSON.stringify(evidence,null,2)+'\n');
  fs.writeFileSync(path.join(destination,'launch.schema.json'),show('vh-lsp-vscode/schemas/launch.schema.json'));

}

if (require.main === module) {
  if (process.argv.length !== 7) {
    console.error('Usage: node scripts/render-reference.cjs <source-repository> <full-commit> <version> <destination-reference-dir> <markdown-it-module>');
    process.exit(1);
  }
  render(...process.argv.slice(2));
}
module.exports = { referenceTarget, assignHeadingIds, linkStarterGuides, render };
