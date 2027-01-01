# Public preview and tutorial versions

`index.html` and `learn/` show the newest published release by default. Every
published tutorial has a permanent snapshot at `versions/<version>/learn/`, next
to its original download page and build manifest. `versions.json` records all
versions in descending numeric order. The selector keeps the current chapter
when the selected release has it, matching the chapter's filename topic after
renumbering, and otherwise opens that release's lesson index.
[All versions](versions.html) works without browser JavaScript.

The recovered v0.1.0 snapshot comes from public-site commit
`dfe2b814f7440a98732d81495d9b1c0eea980e1e` (including its checked inline examples);
v0.2.0 comes from `f93d29f361b4dc83d64a2c9608f75ed321d7677d`. Their examples,
release manifests and instructional content are preserved. Shared navigation may
be refreshed. Preserve published lesson content except for explicitly requested
documentation corrections with recorded provenance, as described below. Published
binary assets must not be overwritten.

Release binaries are assets on this public repository, not the private language
repository. Each manifest records the exact source revision, CI run, checksums
and validation. Do not change an existing release asset in place.

## Prepare a release

Merge the implementation into the source repository's `main` branch, then bump
its release version before publishing the new tutorial. Build and validate the
release from that exact source revision. Match the tutorial, source, CLI tools,
VS Code extension, specification and release manifest to that revision. Keep
actual platform validation distinct from checks not yet run.

Stage a directory outside this checkout with `index.html`, `manifest.json`,
`preview.css` and `learn/`. Include `SHA256SUMS.txt` to preserve the release's
checksum list with its download page. An optional `reference/` directory carries supplemental
public documents with that same version. Write the matching release downloads and checksums in
its manifest and download page. Render the tutorial from the extracted starter's
`learn/` directory, supplying the staged manifest explicitly:

```sh
node scripts/render-learn.cjs /path/to/extracted/learn /path/to/node_modules/markdown-it /path/to/source/docs/spec/theme /path/to/staged/preview/learn /path/to/staged/preview/manifest.json
```

The renderer traverses every lesson and copies every supporting file, including
`examples/`, `packages/` and `projects/`. It imports the specification's shared
`highlighting/render.cjs`: VarioHyve has its own grammar and Java retains the
bundled Java grammar. Generated highlighting uses the deployed mdBook palette
and `theme/vh.css`. `learn.css` is carried into a new output directory. Local
links labelled `Download filename.vh`, `Download filename.java`,
`Download filename.json` or `Download filename.md` become download buttons.
Markdown files are copied alongside their rendered HTML so a contract's Download
button delivers its original text. The renderer adds stable heading anchors for lesson cross-references. Links to
the conformance map resolve to the versioned public reference; specification
links resolve to the public book. The renderer does not change `spec/`.

When teaching a world launch, give readers a command they can run directly
with their target, inputs, capabilities and action. Run this example from the
extracted distribution without a saved launch. Introduce a saved invocation
afterward for sharing or repeated use. When an Alien package needs a manifest,
explain how that file describes the provider and how the command supplies it
to the application.

The current course uses consecutive lessons 1–12 and optional lessons 13–17.
Source-only `<!-- learning-path: starter -->` and `<!-- learning-path: optional -->`
markers separate their navigation checks; they are removed from rendered prose.
Each marked path returns to the course index at its end. Older unmarked indexes
retain their original sequence. The renderer supplies forwarding pages for the
published `07-java-capability`, `08-embedding`, `09-worlds` and
`10-native-packages` URLs when their renumbered source chapters exist. It never
replaces an old chapter that remains in the selected source tree. Historical
versioned content stays at its original addresses.

In [lesson 17](learn/17-java-lean.html), a Java worker calls back to a
departure board on Lean. Keep the three files in `learn/projects/platform-change/`
with their download links. Check that lesson 16 leads to lesson 17, that
lesson 17 returns to the index and that selecting an older release without
the lesson opens its index.

To check the project on both runtimes, extract the matching Java starter
and Lean archive on a supported machine. From the tagged source checkout,
set `starter` and `lean` to the extracted roots and run

```sh
python3 scripts/check-learn.py --distribution "$starter" --learn-dir "$starter/learn" --lean-cli "$lean/bin/variohyve-lean-cli"
```

The check builds the station once and verifies Platform 7, the edit to
Platform 12 and the unchanged Platform 3 when the board skips the call.
Without `--lean-cli`, the installed check exercises only the Java host.

Promote the staged release locally after validation:

```sh
python3 scripts/stage-preview.py promote --release /path/to/staged/preview --source-repository /path/to/variohyve
python3 scripts/check-preview.py --learn /path/to/extracted/learn --assets /path/to/release-assets
python3 -m unittest discover -s tests -p 'test_*.py'
node --test tests/*.test.cjs
```

Promotion verifies that the pinned source commit is on `main`, contains the
bumped version and is exactly the release tag target. It refuses an existing
version, saves the new snapshot and makes it
the default. It does not commit, push, upload assets or publish a release. Review
the generated pages in a browser, commit the coherent update, and publish the
matching assets and Pages update. Preserve benchmark reports and unrelated files.

## Public release references

Render the supplemental contract map, packaging walkthrough and custom-Alien
guide directly from the tagged source, so local
source edits cannot enter the release:

```sh
node scripts/render-reference.cjs /path/to/variohyve FULL_SOURCE_COMMIT VERSION /path/to/staged/preview/reference /path/to/node_modules/markdown-it
```

The renderer uses a fixed allowlist for release guides, changelogs and evidence.
The separate `examples/world-first/` station project has its pinned guide at
`reference/world-first.html` and its native and JSON inputs under
`reference/world-first/`. The guide lists individual files and offers a ZIP of the complete project, including its editor marker and original README.
For 0.11.0 the two library guides include the downloadable exception and
recovery examples. The preview audit records the revisions measured on
each VM separately from the release commit.
The evidence page exports selected exact theorem declarations and source hashes;
it explicitly distinguishes statement inspection from independent proof replay. Tutorial links that point
outside `learn/` to the packaging guides are translated into these public
supplements. Text and code remain identical to the tagged documents.

Promotion includes optional `reference/` content in the permanent versioned
snapshot and the latest default. The page names its release and full source
revision. Specification links point to the public book; tutorial links point to
that release's permanent tutorial. Code, tests and other source references link
to the exact source revision on GitHub, with an explicit private-access note.
After building the specification, map its generated conformance link to
`/variohyve-benchmarks/preview/versions/<version>/reference/conformance.html` for the selected
release. This is a publication URL transformation, not a change to tagged source.

## Release assets and evidence

The source repository's `Release packages` workflow runs only on
`vMAJOR.MINOR.PATCH` tags. It checks release versions and tests both Java
ZIPs and the VSIX on Windows, Linux and macOS. Download each job's
`variohyve-starter-<runner.os>` and `checksums-<runner.os>-<commit>`
artifacts within three days. Linux supplies the single published
`variohyve-extension-Linux` VSIX after the extension-host check.
Verify each published file against its originating job's checksums before
renaming the outer download. Failed jobs retain test reports for one day.
Build and test native Lean archives locally. Run proofs, interoperability
suites and measurements locally as well.

Use this public naming convention:

| Contents | Public filename | CI artifact |
|---|---|---|
| macOS starter | `variohyve-<version>-macos.zip` | `variohyve-starter-macOS` |
| Linux starter | `variohyve-<version>-linux.zip` | `variohyve-starter-Linux` |
| Windows starter | `variohyve-<version>-windows.zip` | `variohyve-starter-Windows` |
| macOS tools | `variohyve-packaging-<version>-macos.zip` | `variohyve-starter-macOS` |
| Linux tools | `variohyve-packaging-<version>-linux.zip` | `variohyve-starter-Linux` |
| Windows tools | `variohyve-packaging-<version>-windows.zip` | `variohyve-starter-Windows` |
| Universal extension | `vh-lsp-vscode-<extension-version>.vsix` | `variohyve-extension-Linux` |
| Lean CLI and VM, per supported target | `variohyve-lean-<version>-<platform>-<architecture>.tar.gz` | Checked local build from the tag on each target |

The extension version is independent: preview v0.3.2 uses extension v0.4.0.
Include `SHA256SUMS.txt` alongside the seven Java downloads and any Lean archives.
Use the actual byte counts
and SHA-256 values of the renamed downloads in `manifest.json`; its `assets`
entries contain `name`, `kind` (`starter`, `packaging`, `extension` or `lean`),
`platform`, `bytes`, `sha256` and `ci_artifact` (or the local-build provenance
below). Never copy an old release's hashes
or validation counts into a new record.

Other manifest fields follow the existing v0.2.0 record:

- `schema_version`, `name`, `version`, release `date`, `java_requirement` and
  `extension_version` identify the user-facing release.
- `source` contains the repository, visibility, tag and full source commit.
- `ci` contains the actual workflow run ID, event, ref, conclusion and one entry
  per platform. Record Java tests, extension tests, extracted starter checks,
  native and custom-Alien archive journeys, VSIX packaging and the real VSIX
  smoke result separately. A platform not smoke-tested must say so.
- `additional_validation` records any local rechecks and documentation evidence
  with their exact `source_commit`. Record the spec PDF path, size and SHA-256,
  rendered tutorial page count, source-excerpt checks and highlighting checks.
- `packaging` explains any outer-filename changes and which job supplied the
  universal VSIX.

If GitHub cannot upload artifacts because of its storage quota, a release may use
locally built binaries from the exact tagged source after validation. Keep that
provenance explicit: each asset has `ci_artifact: null` and a `build_origin`
identifying the local build platform, source commit and toolchain. Record the
actual CI conclusion and the upload failure; distinguish successful source
validation steps from unavailable CI binaries. Local archive and VSIX checks
apply to the actual downloaded bytes, while checks on other CI platforms apply
to the matching source build, not those local byte hashes. Do not describe local
binaries as unmodified CI files.

When a distribution is Java-only and includes both POSIX and Windows launchers,
the same verified local archive may be offered under all three platform download
names. Say that the files are byte-identical aliases of a universal local build;
do not imply that each archive was built on its named platform. Preserve existing
GitHub artifacts: quota recovery does not authorize deleting unrelated history.

### Lean native archives

The first Lean download in v0.9.0 targets macOS on Apple Silicon. Set
`platform` to `macos` and `architecture` to `arm64` for that archive. Each
native target needs its own build, digest and installation evidence.
The 0.10.0 Linux ARM64 archive reports `platform: linux` and
`architecture: aarch64` in the release record. Keep
the toolchain, provider interface, signing status and platform limitations
visible. Link the exact versioned asset from the preview page. The standalone
runner needs no JDK, while the VS Code language server still requires Java.

For a local build, use a clean checkout at the source release tag and a
new output path. From the source repository, run

```sh
python3 scripts/package-native-vm.py --release "$archive"
python3 scripts/tests/native_vm_install.py "$archive" --version "$version" --revision "$(git rev-parse HEAD)"
```

Set `ci_artifact` to `null` and include the full source commit in
`build_origin` (or its `source_commit` field). Record hosted checks and
local checks separately. The site checker with `--assets` verifies the
download size and SHA-256, reads the archive's release and platform
identity, and checks its executable entries and payload digests without
running them. Repeat the check on the downloaded release.

### Specification and tutorial

For a new release, the source tag, CI run head, packaged runtime and documentation must all resolve
to the same source revision. Build the specification HTML/PDF from that revision
and render the tutorial from its extracted starter. Use the site publisher for the built book and its new dated PDF (Python with `pypdf`):

```sh
python3 scripts/publish-spec.py --source /path/to/tagged/source --commit FULL_SOURCE_COMMIT --version VERSION --pdf variohyve-spec-YYYY-MM-DD.pdf
```

It resolves HTML and PDF source links against the release revision and preserves historical PDFs. For an HTML-only build, omit `--pdf`. The current starter archive
contains the whole `learn/` tree, including native `packages/`; its checker
validates all marked excerpts and the original executable lessons. The separate
packaging journey checks execute the new native package and custom-Alien flows.
Run `check-preview.py --learn ... --assets ...` after promotion to validate every
local link, exact code excerpt and downloaded asset hash. The ordinary structure
check also covers all earlier versions. Finally, check the dropdown and matching
downloads in a browser before pushing the Pages commit.

## Historical releases and maintenance

### Correct a published tutorial

An explicitly requested documentation correction can update the affected
tutorial without replacing its software release. Fix and commit the source
Markdown and downloadable files in the language repository first. A complete
file uses `<!-- example-file: path/from/learn/root -->` immediately before its
fence and an explicit Download link; the source and site checks compare the full
contents, including the final newline. The older `example` marker still supports
excerpts relative to `examples/`.

Record a `tutorial_revision` object in both the selected version's site manifest
and the latest manifest when it is the default. Include its full `source_commit`,
the original `runtime_source_commit`, date, correction description and actual
validation results. Preserve `source`, `assets`, CI evidence and release checksum
files. The release-attached manifest remains the original binary release record;
the site manifest adds the later tutorial revision.

Render the corrected Learn tree into `versions/<version>/learn/` and, if current,
`learn/`, using their existing manifests. Run `stage-preview.py refresh`, then
`check-preview.py --learn /path/to/corrected/learn --assets /path/to/release-assets`
for the default and `--version <version>` for the selected snapshot. Do not use
`promote` to overwrite an existing version. Check Next links, complete code and
Download buttons (including JSON and raw Markdown) in a browser. Older tutorial
content and every binary asset remain intact unless separately in scope.

### Recover an earlier version

An existing published release can be recovered once from a full public-site
revision. Archive the current release before replacing it:

```sh
python3 scripts/stage-preview.py archive --revision <public-site-commit>
python3 scripts/stage-preview.py refresh
python3 scripts/check-preview.py
```

`refresh` updates the version index and shared navigation. The checker validates
links for the default and every archived version. Add `--version 0.1.0 --learn
/path/to/old/learn --assets /path/to/old/assets` to compare a historical tutorial
and its downloads with the corresponding release. Without `--learn`, only site
structure and links are checked; no source comparison is claimed.

Only when reproducing the original v0.1.0 tutorial from its starter, first apply
`scripts/learn-v0.1.0-inline.patch` inside the extracted `learn/` directory. The
patch adds inline examples and download links without changing its API or
example files. Check before applying; an already patched tutorial needs no patch.

After promotion or a navigation refresh, run `python3 scripts/check-site.py`
as well as the preview checks. The homepage and specification navigation derive
the release and PDF from the manifest. Source-only specification links must be
mapped during publication. Keep historical PDFs unchanged; when specification
inputs are byte-identical to a prior release, the manifest may retain that PDF
with its original source revision and an explicit input-equality check.

The homepage links to `dev/bench/<version>/` for the preview report and
`dev/bench/` for the full history. Before promotion, check the report exists
for the selected version and review its timing conditions and measured
revisions against the homepage text. If a release has no report, link to
the history and state which revision was measured.
