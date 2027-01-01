const assert = require('node:assert/strict');
const test = require('node:test');
const { referenceTarget, assignHeadingIds, linkStarterGuides } = require('../scripts/render-reference.cjs');
const commit = 'a'.repeat(40);

test('0.10.0 links only the published migration and provider measurements to the public site', () => {
  const measurements = 'docs/benchmarking.md#provider-memory-and-collection-pauses';
  const migration = 'vh-lean/platform/mixed-deployment.md#upgrading-an-existing-deployment';
  const changelog = (link, version = '0.10.0') => referenceTarget(link, version, commit, 'CHANGELOG.md');
  assert.deepEqual(changelog(measurements), {
    href: '/variohyve-benchmarks/dev/bench/0.10.0/#provider-memory-and-collection-pauses', privateSource: false
  });
  assert.deepEqual(changelog(migration), { href: '../#upgrading-an-existing-deployment', privateSource: false });
  assert.equal(changelog(measurements, '0.9.0').privateSource, true);
  assert.equal(changelog('docs/benchmarking.md#other').privateSource, true);
  assert.deepEqual(changelog(measurements, '0.11.0'), changelog(measurements));
  assert.deepEqual(changelog(migration, '0.11.0'), {
    href: '/variohyve-benchmarks/preview/versions/0.10.0/#upgrading-an-existing-deployment', privateSource: false
  });
});

test('starter library guides preserve cross-links and publish only reviewed inputs from 0.11.0', () => {
  const exceptions = 'vh-source/lib/native-exceptions/README.md';
  const recovery = 'vh-source/lib/native-recovery/README.md';
  const from = (file, href) => referenceTarget(href, '0.11.0', commit, file);
  assert.deepEqual(from(exceptions, '../native-recovery/README.md#one-write-two-histories'),
    { href: 'native-recovery.html#one-write-two-histories', privateSource: false });
  assert.deepEqual(from(recovery, '../native-exceptions/README.md#run-cleanup-on-exit'),
    { href: 'native-exceptions.html#run-cleanup-on-exit', privateSource: false });
  for (const [file, folder] of [[exceptions, 'native-exceptions'], [recovery, 'native-recovery']]) {
    assert.deepEqual(from(file, 'Checks.vh'), { href: folder + '/Checks.vh', privateSource: false });
    assert.equal(from(file, 'Unreleased.vh').privateSource, true);
    assert.equal(referenceTarget(file, '0.10.0', commit, 'CHANGELOG.md').privateSource, true);
    assert.equal(referenceTarget('Checks.vh', '0.10.0', commit, file).privateSource, true);
  }
  assert.equal(from(recovery, '../../../scripts/tests/common_launch.py').privateSource, true);
});

test('changelog and evidence link inline starter paths without changing examples or existing links', () => {
  class Token {
    constructor(type, content) { Object.assign(this, { type, content }); }
    attrSet(key, value) { this[key] = value; }
  }
  for (const file of ['CHANGELOG.md', 'docs/release-evidence.md']) {
    const code = new Token('code_inline', 'lib/native-exceptions/README.md');
    const link = [new Token('link_open'), code, new Token('link_close')];
    const unrelated = new Token('code_inline', 'lib/unreleased');
    const paragraph = { type: 'inline', children: [code, ...link, unrelated] };
    const fence = new Token('fence', 'lib/native-exceptions/README.md');
    linkStarterGuides([paragraph, fence], Token, file);
    const [opening, label, closing, ...remaining] = paragraph.children;
    assert.deepEqual(referenceTarget(opening.href, '0.11.0', commit, file),
      { href: 'native-exceptions.html', privateSource: false });
    assert.equal(label, code);
    assert.equal(closing.type, 'link_close');
    assert.deepEqual(remaining, [...link, unrelated]);
    assert.equal(fence.content, 'lib/native-exceptions/README.md');
  }
});

test('the 0.11.0 VM audit links public guides and identifies its measured private revisions', () => {
  const file = 'docs/evals/preview-0110.md';
  assert.deepEqual(referenceTarget(file + '#vm-cost-checks', '0.11.0', commit, 'CHANGELOG.md'),
    { href: 'vm-measurements.html#vm-cost-checks', privateSource: false });
  assert.equal(referenceTarget(file, '0.10.0', commit, 'CHANGELOG.md').privateSource, true);
  assert.deepEqual(referenceTarget('../../vh-packaging/GETTING-STARTED.md#upgrading-from-0100', '0.11.0', commit, file),
    { href: 'getting-started.html#upgrading-from-0100', privateSource: false });
  const measured = 'https://github.com/plug-obp/variohyve/commit/' + 'b'.repeat(40);
  assert.deepEqual(referenceTarget(measured, '0.11.0', commit, file), { href: measured, privateSource: true });
  const publicSite = 'https://github.com/plug-obp/variohyve-benchmarks/releases';
  assert.equal(referenceTarget(publicSite, '0.11.0', commit, file).privateSource, false);
});

test('specification and tutorial references resolve to public pages', () => {
  assert.deepEqual(referenceTarget('spec/src/SUMMARY.md', '0.3.0', commit), { href: '/variohyve-benchmarks/spec/index.html', privateSource: false });
  assert.equal(referenceTarget('spec/src/tooling-architecture.md#optional-metadata-and-source-coordinates', '0.3.0', commit).href, '/variohyve-benchmarks/spec/tooling-architecture.html#optional-metadata-and-source-coordinates');
  assert.equal(referenceTarget('Learn%20VarioHyve/packages/multiplier/README.md', '0.3.0', commit).href, '/variohyve-benchmarks/preview/versions/0.3.0/learn/packages/multiplier/index.html');
});

test('source references pin the full revision and identify private access', () => {
  assert.deepEqual(referenceTarget('../vh-core/src/test/java/boundaryclient/ModuleEntryTest.java', '0.3.0', commit), { href: `https://github.com/plug-obp/variohyve/blob/${commit}/vh-core/src/test/java/boundaryclient/ModuleEntryTest.java`, privateSource: true });
  assert.equal(referenceTarget('design-notes/README.md#accepted', '0.3.0', commit).href, `https://github.com/plug-obp/variohyve/blob/${commit}/docs/design-notes/README.md#accepted`);
  assert.throws(() => referenceTarget('../../outside', '0.3.0', commit), /escapes/);
});

test('the packaged world project and its inputs are public release references', () => {
  assert.deepEqual(referenceTarget('../examples/world-first/README.md#relocate-a-saved-world', '0.7.0', commit),
    { href: 'world-first.html#relocate-a-saved-world', privateSource: false });
  for (const name of ['Client.vh', 'Application.world.json', '.variohyve-project']) {
    assert.deepEqual(referenceTarget(name, '0.7.0', commit, 'examples/world-first/README.md'),
      { href: 'world-first/' + name, privateSource: false });
  }
});


test('packaging guides stay public and link to each other', () => {
  assert.deepEqual(referenceTarget('../vh-packaging/GETTING-STARTED.md', '0.3.1', commit), { href: 'getting-started.html', privateSource: false });
  assert.deepEqual(referenceTarget('CUSTOM-ALIENS.md', '0.3.1', commit, 'vh-packaging/GETTING-STARTED.md'), { href: 'custom-aliens.html', privateSource: false });
  assert.deepEqual(referenceTarget('GETTING-STARTED.md', '0.3.1', commit, 'vh-packaging/CUSTOM-ALIENS.md'), { href: 'getting-started.html', privateSource: false });
  assert.equal(referenceTarget('CUSTOM-ALIENS.md#build-a-provider', '0.3.2', commit,
    'vh-packaging/GETTING-STARTED.md').href, 'custom-aliens.html#build-a-provider');
});

function headingTokens(children) {
  return [{ type: 'heading_open', attrSet(name, value) { this[name] = value; } },
    { type: 'inline', children }, { type: 'heading_close' }];
}

test('reference headings expose stable anchors using formatted text and Unicode', () => {
  const provider = headingTokens([{ type: 'text', content: 'Build a provider' }]);
  const formatted = headingTokens([
    { type: 'text', content: 'Été: ' }, { type: 'em_open' },
    { type: 'text', content: 'Native' }, { type: 'em_close' },
    { type: 'text', content: ' ' }, { type: 'code_inline', content: 'loadAlien/1' },
    { type: 'text', content: ' & ' }, { type: 'link_open', content: 'ignored-url' },
    { type: 'text', content: 'Packages!' }, { type: 'link_close' }
  ]);
  assignHeadingIds([...provider, ...formatted]);
  assert.equal(provider[0].id, 'build-a-provider');
  assert.equal(formatted[0].id, 'été-native-loadalien1--packages');
});

test('heading anchors deduplicate collisions per document and preserve the skip target', () => {
  const headings = ['Build a provider', 'Build a provider', 'Build a provider-1',
    'Build a provider', 'Reference'].map(content => headingTokens([{ type: 'text', content }]));
  assignHeadingIds(headings.flat());
  assert.deepEqual(headings.map(tokens => tokens[0].id), [
    'build-a-provider', 'build-a-provider-1', 'build-a-provider-1-1',
    'build-a-provider-2', 'reference-1'
  ]);
  const nextPage = headingTokens([{ type: 'text', content: 'Build a provider' }]);
  assignHeadingIds(nextPage);
  assert.equal(nextPage[0].id, 'build-a-provider');
});

test('Lean preview links stay with the release that shipped the runner', () => {
  const bundle = '../vh-lean/semantics/native-artifacts.md#relocatable-native-bundle';
  assert.deepEqual(referenceTarget(bundle, '0.9.0', commit, 'docs/release-evidence.md'),
    { href: '../#lean', privateSource: false });
  assert.equal(referenceTarget(bundle, '0.8.2', commit, 'docs/release-evidence.md').privateSource, true);
});
