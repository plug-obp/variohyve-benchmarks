# Failure handling and recovery in preview 0.11.0

The [preview](preview/versions/0.11.0/) was built from source tag
`v0.11.0` at `036f38adac88d499824978da3190c950cc63cfad`.
Use the [exception guide](preview/versions/0.11.0/reference/native-exceptions.html)
to inspect failures, rethrow the original report and run cleanup.
The [recovery guide](preview/versions/0.11.0/reference/native-recovery.html)
uses a separate inquiry to resolve a lost reply. The
[upgrade guide](preview/versions/0.11.0/reference/getting-started.html#upgrading-from-0100)
covers ABI 16 and the new defaults for deadlines and admission limits.

The [build record](preview/versions/0.11.0/manifest.json) identifies the
three tagged Java builds. Windows Server 2022, Ubuntu 24.04 and macOS 15
passed the Java, deployment and extension checks. The first Ubuntu attempt
lost the connection while downloading VS Code. Only that job was repeated.
The published extension passed the installed checks in VS Code 1.90.0 on
Ubuntu and 1.151.0 on macOS. The ZIPs and VSIX match their build checksums.

Both local standalone Lean builds passed the relocated installation checks,
50 wire commands, collection and lesson 17 alongside their Java starter.
The Linux archive targets Ubuntu ARM64. The Apple Silicon binaries are
ad hoc signed and lack notarization. Proof checks ran locally.
The [specification PDF](spec/variohyve-spec-2027-01-01.pdf) and
[proof inventory](preview/versions/0.11.0/reference/evidence.html)
identify the source revision. Independent replay requires access to the
source repository.

The [preview audit](preview/versions/0.11.0/reference/vm-measurements.html)
compares earlier revisions on the same Apple M5. It distinguishes ordinary
calls, protected paths, allocations and whole sessions. The existing
[benchmark history](dev/bench/) retains its original measured revisions.

# A Java worker and a Lean departure board in preview 0.10.0

The [preview](preview/versions/0.10.0/) was built from source tag
`v0.10.0` at `2325d058e4b494442e4976e92fac42ec9b0b07d9`.
[Lesson 17](preview/versions/0.10.0/learn/17-java-lean.html) builds a station
worker with the Java starter and changes a display through a callback into
Lean. The starter and both standalone Lean archives passed the example,
including its unchanged-display control, on macOS and Ubuntu ARM64.

The [build manifest](preview/versions/0.10.0/manifest.json) records each
download, the hosted jobs and the local checks. The Java jobs on Windows,
Ubuntu and macOS passed their checks before GitHub's artifact quota blocked
uploads. The two published ZIPs match the Ubuntu and macOS logs. Windows
used a separate build. Each ZIP has three platform names and includes both
launcher families. The universal VSIX was installed in VS Code 1.90.0 on
Linux ARM64 and 1.151.0 on macOS with both runtimes.

The macOS archive targets Apple Silicon and has ad hoc signatures without
Apple notarization. The Linux archive was built and tested on Ubuntu 24.04
ARM64 in Docker. Each passed a relocated installation test, 50 wire
commands and the automatic collection check. Local validation included
2,058 Gradle tests, 91 extension tests, the Lean proof and example checks,
native and boundary comparisons and both deployment journeys.

The hosted Lean runner lost contact with GitHub during the tag run.
GitHub marked the proof step as failed and retained no artifacts. The
complete local Lean platform suite passed, including relocation, mixed
providers, collection and both cold and retained crossing checks.

The [HTML specification](spec/) and [175-page PDF](spec/variohyve-spec-2026-12-29.pdf)
come from the tagged revision. The [tutorial](preview/versions/0.10.0/learn/)
comes from the extracted starter. The [performance report](dev/bench/0.10.0/)
identifies the earlier measurements used for native and prepared timings,
Java–Lean worker calls, provider memory and collection pauses. Those local
runs stay separate from the [CI history](dev/bench/).

---

# Java and Lean in preview 0.9.0

The [preview](preview/versions/0.9.0/) pairs the Java starter with a separate
[Lean VM for Apple Silicon](preview/versions/0.9.0/#lean). Both extracted
archives ran the same Probe.vh example with compact tail calls and returned
"Pump 17". The relocated Lean installation also passed the automatic GC check
and 50 wire commands. Its executables have ad hoc signatures and no Apple
notarization.

The [manifest](preview/versions/0.9.0/manifest.json) records the local macOS
ARM64 build from source tag v0.9.0 at
`95149827aba3c25310abf567ef935a2dbc10eeb2`. Each set of three Java ZIP
names shares one archive. Local checks included 1,847 Gradle tests, 90
extension tests, both deployment journeys, the installed VSIX with both
runtimes and the full Lean check.

The tagged Java jobs passed their tests on Linux, macOS and Windows before
artifact uploads hit the quota. Only the Linux and macOS ZIP hashes matched
the published ZIPs. The separate Lean runner shut down during the proof
build, before producing a Linux archive.

The [HTML book](spec/index.html) and [165-page PDF](spec/variohyve-spec-2026-12-24.pdf)
were rebuilt from this tag. The [course](preview/versions/0.9.0/learn/)
comes from the extracted Java starter.

---

# Direct command-line launches in preview 0.8.2

Source tag `v0.8.2` pins `fc5defceca9706a899db9a40b83f745c42197764`.
[Lesson 13](preview/versions/0.8.2/learn/13-java-capability.html) packages the
Java label maker and runs `Welcome.vh` directly. The named constructor inputs
supply the package loader and provider name. The action `--send greet Ada`
supplies the name for the greeting. The exercise changes that argument to
`"Grace Hopper"` and runs the same application again.

The [release manifest](preview/versions/0.8.2/manifest.json) records the
tagged platform builds, distribution hashes, editor runs and comparison of the
three starter courses. On macOS, both greeting commands ran from the extracted
starter with the locally compiled and hashed provider JAR. Lesson 14’s Java
caller also produced its two documented calculator results.

The HTML specification was rebuilt from the tag. The PDF retains the verified original bytes because the specification input trees match. [HTML book](spec/index.html) · [PDF](spec/variohyve-spec-2026-12-02-v0.8.0.pdf)

---

# Java interoperability in preview 0.8.1

Source tag `v0.8.1` pins `934374ed4d462d9a904e6876d1a0d337f969a766`.
[Lesson 13](preview/versions/0.8.1/learn/13-java-capability.html) builds a Java
label maker, packages its JAR with a SHA-256 digest, and imports it into a
VarioHyve application. [Lesson 14](preview/versions/0.8.1/learn/14-embedding.html)
takes the other direction. A Java caller sends `twice(21)` to a VarioHyve
calculator and prints `42`.

The [release manifest](preview/versions/0.8.1/manifest.json) identifies the
tagged jobs, downloadable archives, and course comparison across the platform
starter ZIPs. The extracted-starter check builds the lesson 13 provider using
the shipped Java API, runs the two documented greetings, and verifies the
provider’s rejection of a blank name. It also compiles and runs the Java
caller from lesson 14.

The [HTML specification](spec/index.html) was rebuilt with links to the 0.8.1
public references and the tagged private source. The
[specification PDF](spec/variohyve-spec-2026-12-02-v0.8.0.pdf) retains the
0.8.0 bytes and source revision. Both tags identify the same `docs/spec`
tree, `f8498b64cd06a774f33ebf2e159e60381d8911f1`.

---

# Plain command-line arguments in preview 0.8.0

Source tag `v0.8.0` pins `af0266082ba0eeee347a3f915f6f2c8bbf1a7a6d`.
[Lesson 15](preview/versions/0.8.0/learn/15-worlds.html) starts with a terminal
command and a text reading. The next examples introduce a typed integer,
a file reader, and a saved launch. Existing launch descriptions have a
[migration example](preview/versions/0.8.0/reference/changelog.html).

The [build manifest](preview/versions/0.8.0/manifest.json) records the three
tagged platform builds, seven download hashes, 234 cross-host launches, and
the extracted starter, packaging and editor checks. The published course was
rendered from the macOS starter and compared with the Linux and Windows ZIPs.
The revised specification includes the saved-world format and deployment ABI.
It has a [separate PDF](spec/variohyve-spec-2026-12-02-v0.8.0.pdf) for this
edition. Earlier downloads, lessons and PDFs retain their versioned URLs.

---

# World-first public preview — 0.7.1

Source tag `v0.7.1` pins `7cf68fb480bc48fb8513a595060a63fe49dffbf9`
on `main`. The Java starter, packaging tools and VS Code extension use the
same `variohyve-java-cli` launcher. [Lesson 15](preview/versions/0.7.1/learn/15-worlds.html)
runs the same client in an application world and a test world. The
[station project](preview/versions/0.7.1/reference/world-first.html) includes
the versioned sources, launch files, JSON example and relocation commands.

The [release manifest](preview/versions/0.7.1/manifest.json) records per-platform
artifact hashes, toolchains and CI results. The release uses the two ZIPs built
on each respective runner and the universal VSIX from the Linux extension
artifact. The published Linux VSIX also passed its installed-editor smoke test on
macOS 26.6 arm64 with VS Code 1.148.0. Windows launcher checks caught a batch preflight failure during
release preparation. The corrected launcher preserves Windows line endings throughout the
JDK preflight. Version 0.7.0 remained a source tag.

The [specification PDF](spec/variohyve-spec-2026-12-02.pdf) and mdBook were
built from the tagged source. All 152 PDF pages were rendered for review.
The public edition resolves 105 PDF links to versioned references or the
pinned source. The HTML book links the station example to the public project.

---

# Learn course consolidation — 0.6.4

The 17 November 2026 release gives Learn VarioHyve consecutive numbering and a
shorter, more welcoming index. Source tag `v0.6.4` pins
`a5373379d438681a7dcee2c4363875820ecc32d6` on `main`. The release integrates only
the tutorial work onto the existing main branch; separate later proof-branch
work is outside this release.

Lessons 1–6 establish a first milestone. Lessons 7–12 build a receipt, stock list,
reorder report and reusable formatter, then connect and test collaborating
objects. Java integration and packaging are optional lessons 13–16. Each path
returns to the index. Four published chapter URLs forward to their new numbers,
and version selection matches chapter topics across numbering changes. Older
instructional content and binary assets are preserved.

The [0.6.4 manifest](preview/versions/0.6.4/manifest.json) records exact artifact
hashes, source identity, commands and platform scope. Validation includes:

- All 1,644 Java tests, 78 extension tests, standalone bootstrap checks and the
  strict assembled ZIP/VSIX documentation and version gate.
- All 22 course cases, 15 native deployment checks and 23 custom-Alien checks
  against extracted archives on macOS arm64 and Linux arm64.
- Ten suggested lesson edits with exact expected output, and 37 isolated
  installed-editor checks in VS Code 1.90 on Linux arm64.
- The full Lean checker, including module structure, proof audits, negative-audit
  regressions and inventory regressions. Main already contained proof changes
  since 0.6.3, so the previous release's Lean results were not reused.
- Eight tutorial versions, 192 preview pages, 16 chapter transitions, exact
  code/download matching and 16 public help destinations from the built artifacts.
  Site regressions cover old URLs and version switching in both directions.

Downloads are local builds from the exact tag. Each OS-named ZIP is explicitly a
byte-identical alias of a universal Java archive. Hosted CI ran no validation
steps: payment/spending limits blocked Linux, Windows and Lean; the macOS runner
configuration was unsupported. Windows and x86_64 execution, the macOS installed
editor, and browser visual review were not performed. Browser access is disabled
in Work settings; HTTP and structural checks are recorded separately.

Specification HTML is rebuilt from the tag. The existing PDF retains its
original bytes, source revision and visual-review evidence: `git diff v0.6.0
v0.6.4 -- docs/spec` is empty. No new PDF build or visual inspection is claimed.

---

# Public preview review follow-up — 0.6.3

The follow-up review keeps Learn VarioHyve focused on small, rewarding programs.
The source release is `v0.6.3`, commit
`873bd8bb0f302e5e82c651bdeaa0bd1c36efa147`.

| Finding | Resolution |
|---|---|
| Generated applications omitted runtime notices | `RuntimeIngredients.vh` now declares `THIRD-PARTY.md` and dependency license files. The manifest admits the root notice; distribution assembly preserves its exact bytes. Native and custom-Alien relocation checks verify contents, inventory pins and rejection of changed notice bytes. |
| Homepage card suggested a first lesson but opened the component demo | Renamed to “See components working together”; the primary learning action still starts the course. |
| Notebook metaphor suggested stored history | Lesson 11 says the component numbers each result; the program remains small and unchanged. |
| Later topics looked mandatory | Lessons 1–6 mark a first milestone. Optional routes cover components, Java integration and packaging without renumbering the course. Lesson 11 welcomes readers after objects and tests. |
| Reference opened with deep rules | Common editing questions come first, with the precise rules retained below. |
| Suggested beginner edits needed predictable results | Changing wording, adding a fourth review and supplying a fresh notebook were run against the released starter and matched expected output. |
| Starter root README bypassed release URL rewriting | Its build filter now uses the shared release-link generator. The assembled-distribution gate checks the root README as well as the remaining archive documentation. |

The source-only v0.6.2 candidate failed the assembled-documentation gate before
public promotion. Its existing source tag is preserved; no v0.6.2 download
release was published. v0.6.3 contains the completed corrections.

The [0.6.3 manifest](preview/versions/0.6.3/manifest.json) records exact bytes, commands and
platform scope. Local validation is separate from hosted CI, which again ran no
validation steps because of billing and runner configuration failures. Browser
access remains disabled. The specification PDF is retained with its original
source and hash after verifying unchanged inputs; unchanged Lean development
retains its historical evidence without claiming a fresh build.

The maintained release skill now covers generated-deployment notices as well as
the producing archives, candidate checks before tagging, predictable beginner
exercises, optional learning paths and labels that match their destinations.

---

# Previous consolidation — 0.6.1

The 7 November 2026 public-preview review was addressed through a new patch
release. The runtime tag is `v0.6.1`, source
`8232f4876b00485e56ef457f62b2016154a538d1`. Prior binary assets and measurement
records remain unchanged.

| Finding | Resolution |
|---|---|
| Packaging walkthrough linked 0.3.2 | Source link corrected; build-time release metadata rewrites guide destinations; assembled-archive gate rejects wrong-version help links. |
| Extension help/support was private | Versioned public tutorial, packaging and changelog destinations, public homepage/issues, generated installed README; contributor source is separately labelled access-limited. |
| Starter Markdown assumed a checkout | Publication mapping runs during distribution assembly; actual ZIP/VSIX relative links are checked. |
| Homepage version and PDF drifted | Homepage and specification navigation are generated from the current manifest, including the current PDF destination. |
| Starter lacked usage terms and a first step | Root README, project license and upstream dependency notices included; VSIX includes resolved JavaScript license texts. |
| Lesson 7 used obsolete constructor prose | Corrected to brackets; a regression rejects that obsolete declaration in packaged Markdown. |
| Java requirements/startup | JDK 23 minimum distinguished from tested versions; generated POSIX/Windows launchers check Java before application class loading. Windows execution remains unvalidated. |
| Purpose and learning curve | Added a small, progressive review-desk lesson with a replaceable checker and a shared notebook; linked the complete hero example. Advanced wiring/failure and surprising lookup exercises were deliberately kept out of the beginner course at the owner's request. |
| Proof evidence and shipped runtimes | Public evidence summary plus five exact theorem declarations with premises, namespaces, toolchain and source hashes. Java downloads and separately maintained Lean development are clearly distinguished. Full independent proof replay remains access-limited. |
| Benchmark interpretation | Release/measured revision status, scoped JUnit wording, consistent guest-JIT qualification, sample counts/ranges and reduced ratio precision. No near-parity ranking or new benchmark measurement claimed. |
| Eager history loading | Derived summary first, selected recent/full workload history on demand, raw archive fetched only on explicit download. Original measurement bytes retained. |

The source release also synchronizes `ListConstruction.consSource` with the
already implemented `Cons.match` method, discovered by the release's full Lean
check. This restores exact source-declaration alignment without weakening a
proof or changing runtime behavior.

That release's validation is recorded in [its manifest](preview/versions/0.6.1/manifest.json), with
commands, hashes and platform scope. Hosted CI performed no validation steps;
local checks are not labelled as CI artifacts. Browser review is unavailable
because local browser access is disabled. Automated site checks cover links,
fragments, release identity, selectors, exact tutorial code and downloads.

## Repeatable publication checks

```sh
python3 scripts/stage-preview.py refresh
python3 scripts/check-preview.py --learn /path/to/extracted/learn --assets /path/to/assets
python3 scripts/check-site.py
python3 -m unittest discover -s tests -p 'test_*.py'
node --test tests/*.test.cjs
```

Regenerate the benchmark summary after any measurement update with the source
repository's `scripts/benchmark-dashboard/build-history.cjs`; the normal report
publisher already does this. Build the mdBook from the pinned source, then use
`scripts/publish-spec.py` for source-only link mapping and `render-site.py` for
project navigation. Neither transformation changes specification semantics.
