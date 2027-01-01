# Changelog

User-visible changes to the public VarioHyve preview. Preview versions may change
the Java embedding API. The Java tools require a separate Java 23 installation.

## 0.11.0 — 2027-01-01

- [Handle a failure and run cleanup](preview/versions/0.11.0/reference/native-exceptions.html).
  Diagnostics preserve the original failing send and bounded cause history
  across callbacks and rethrows.
- [Recover a lost reply](preview/versions/0.11.0/reference/native-recovery.html).
  An authorized inquiry can distinguish a successful write from a failed
  one without making a second attempt.
- [Upgrade existing providers](preview/versions/0.11.0/reference/getting-started.html#upgrading-from-0100)
  together for Lean boundary ABI 16. Worker waits are unlimited by default.
- Read the [VM measurements](preview/versions/0.11.0/reference/vm-measurements.html)
  and the updated [formal rules](spec/formal-core.html).

## 0.10.0 — 2026-12-29

The shared `variohyve` command runs the same application on Java or Lean.
For an existing deployment, [review the grants and rebuild the providers](preview/versions/0.10.0/#upgrading-an-existing-deployment)
before switching hosts. The Lean boundary ABI has changed from 6 to 15.

- Use `vh.worldProviderPlan` in VS Code for a paired worker plan or
  `vh.worldHostProviders` for explicitly trusted in-process packages.
  A package root alone grants neither loader.
- The Java starter and packaging tools both include the template for
  building Java-backed VarioHyve world packages with `build-providers`.
  [Lesson 17](preview/versions/0.10.0/learn/17-java-lean.html) uses a Java worker
  to update a departure board running on the standalone Lean preview.
- Java lists and maps support [paged visits](https://github.com/plug-obp/variohyve/blob/2325d058e4b494442e4976e92fac42ec9b0b07d9/docs/catalog/java-aliens.md#visiting-a-collection-in-pages) (source access required)
  with `cursor.open` and `next(limit, block)`. Snapshots retain the original
  entries across mutation without duplicating their wire receipts.
  List and map `close` now return `0` in place of host null so cleanup
  works even at the configured publication limit. Cursor `close` also returns `0`.
- Java launchers report incomplete source analysis as `admissionRejected`
  with unknown validity when frontend nesting exhausts the stack.
- Lean shares publication indexes and operation banks across snapshots,
  indexes retained handles and reuses foreign allocation indexes during
  native collection. The native collector reuses its marking stack and
  rebuilds value and scope indexes one active page at a time.
- Lean native-world workers pace full collections by the size of the
  surviving heap. A large drop in held receipts now brings the next
  collection forward. Dense heaps use smaller adjacency and mark tables.
  [Provider measurements](dev/bench/0.10.0/#provider-memory-and-collection-pauses)
  cover resident memory, pauses and recovery after release.
  Finite SDK grants measure packed rows and directories directly,
  avoiding temporary lists while preserving the same byte charges.
  Publishing a child shares the previous alias indexes.
  Mixed collections reuse the portion of each allocation list after its
  last deletion. Explicit SDK and CLI collection settings are unchanged.
- Lean keeps descriptor entries opaque when whitespace or comments precede
  a group separator. Use `;` before an initializer after a described member.
- Lean-owned native worlds can return more than 1,024 distinct children or
  module instances without exhausting the worker's receipt slots. Both
  owners report `conversionFailed` for malformed captured source names.
- Idle evaluators remember retirement refusals until the next interaction
  with that instance. Lean providers with open dictionaries can opt in
  using `Object.reclaimableDynamic`.
- Java and Lean providers can opt short-lived products into
  [cooperative retirement](https://github.com/plug-obp/variohyve/blob/2325d058e4b494442e4976e92fac42ec9b0b07d9/vh-lean/platform/foreign-worlds.md#cooperative-object-retirement) (source access required).
  Both evaluators can free publications while the worker keeps running.
  Set `VH_ALIEN_OBJECT_LIMIT` to bound live publications per instance.
  The default remains uncapped.
- Package VarioHyve [modules and worlds](https://github.com/plug-obp/variohyve/blob/2325d058e4b494442e4976e92fac42ec9b0b07d9/examples/interop/native-world/README.md) (source access required)
  from `.vh` sources for Java or Lean. Both hosts can load either evaluator's
  packages in workers. A trusted matching host can run them in process.
  Public keys come from the object, including any ordinary `close` method.
- Grant [`captureSource`](https://github.com/plug-obp/variohyve/blob/2325d058e4b494442e4976e92fac42ec9b0b07d9/examples/interop/native-world/README.md#import-text-supplied-by-another-world) (source access required)
  to capture provider-supplied text on Java or Lean. The caller separately
  chooses whether to import or evaluate it.
- Java module deployments use a [VarioHyve writer](https://github.com/plug-obp/variohyve/blob/2325d058e4b494442e4976e92fac42ec9b0b07d9/vh-source/recipes/packaging/DeploymentMetadata.vh) (source access required)
  for the manifest and provenance. The host still verifies the pinned files.
- Grant `interfaceMirror` to inspect native public keys and complete static
  Alien dictionaries with the host-specific launchers.
- Both distributions provide `variohyve` for common run, observe, inspect,
  hash, package and launch commands. Either host can publish a saved source
  or JSON world for a fresh launch on either evaluator.
- Grant Java and Lean packages together with a pinned `--providers` plan and
  an explicit `loadAlien` capability. Workers are private by default.
  Compatible grants can explicitly share a process. Independent instances
  of the same library still run in separate processes.
  All provider plans now require `alien-1`. Rebuild both runners, Lean plugins
  and linked clients for the current SDK (Lean boundary ABI 15). Review the
  granted packages, regenerate pins and republish affected deployments.
- Lean providers in distinct folders can reuse module names and registration
  names on both evaluators. Repeated loads of the same package call its
  factory each time. Repin the updated Lean runner and republish existing
  deployments to use this fix.
- Alien objects resolve each send dynamically by default. A provider can
  explicitly publish a complete static dictionary for an object. Both
  profiles support retained callbacks, worker cancellation and terminal sends.

## 0.9.0 — 2026-12-24

- The separate Lean preview archive includes the native CLI, the session VM,
  runnable examples and a manifest for its operating system and CPU. Run the
  included examples without a development toolchain. Java Alien packages still
  require the Java host and Lean plugins require a matching Lean host.
- Lean shares optimized message lookup and activation setup across execution
  paths, reduces work during provider handoffs and traces heap and metadata
  together. Automatic collection remains enabled.
- Select compact native continuations with `--tail-calls` on the Java or Lean CLI,
  or turn on `vh.worldTailCalls` for saved Run and Test worlds in VS Code.
  Ordinary execution remains the default. Choose step limits for the selected
  engine. Synchronous foreign callbacks still use the host stack.
- Java providers can opt into [terminal delegation](https://github.com/plug-obp/variohyve/blob/95149827aba3c25310abf567ef935a2dbc10eeb2/vh-core/README.md#delegating-an-alien-result) (source access required)
  with `ForeignOperation.completing`. Return `call.tailSend(...)` or
  `call.tailApply(...)` to let the VM deliver the answer directly to the
  caller. Both execution modes support this. The starter's `ifTrue` still
  waits for a callback.
- Java now settles failed provider selection and lifetime checks without
  replaying earlier effects. Aborted execution retires pending return homes.
- Saved world launches accept capture limits, the package root and the launch
  digest on either side of `--launch FILE`. Existing world files keep their format.

## 0.8.2 — 2026-12-02

- Run the lesson 13 label maker with explicit CLI arguments. The Java CLI can
  supply a rooted package loader as `cap:loadAlien` to a VarioHyve module.
  Pass the name after `--send greet` and change it at the terminal.
- Learn introduces saved launches when a project needs to share or reuse its
  settings. Ordinary run instructions use a direct command.

## 0.8.1 — 2026-12-02

- Learn VarioHyve lesson 13 follows a Java Alien from its source to a JAR and
  package manifest, then loads it into a VarioHyve application to make a greeting.
- Lesson 14 shows the other direction. A Java application constructs a
  VarioHyve calculator and sends it a message.

## 0.8.0 — 2026-12-02

- Pass ordinary text directly to a world. `--reading=007` keeps its leading
  zeros. Use `int:42` for an integer and `cap:files` for a file reader.
  The same spellings work for ordered arguments after `--send`. The optional
  `json:` form still accepts a string or signed 64-bit integer.
- Learn VarioHyve introduces direct commands before saving a world for VS Code
  or deployment. To migrate a saved world, prefix each provision reference in
  its bindings and action arguments with `cap:`, then set its format to
  `variohyve-world-2`. Existing `json:` operands retain their meaning.
  Repackage saved-world deployments for this release.

## 0.7.1 — 2026-12-02

- Use one Java launcher, `variohyve-java-cli`, in the starter, packaging tools
  and VS Code extension. From the starter's `learn/` directory, run
  `../bin/variohyve-java-cli starter run examples/hello.vh`.
- Run the same client in an application world and a test world. The bundled
  `examples/world-first/` project includes both saved launches and a JSON
  document with a project-defined interpretation. Select each world in VS Code
  and inspect its entry while editing the client.
- Pass capabilities explicitly to a module or factory at construction, then
  select an action and its arguments. Use `package --world` and `launch --world`
  to move a saved world with its pinned files and apply the destination's grants.
- The Windows launcher checks the JDK selected by `JAVA_HOME` when the installation path contains spaces.
- The separately maintained Lean CLI supports the same native world workflow.
  The public archives and extension ship the Java implementation.

## 0.6.4 — 2026-11-17

- Give Learn VarioHyve a consecutive beginner path: lessons 1–6 establish the
  basics; lessons 7–12 build useful programs and test collaborating objects.
  Java integration and packaging follow as optional lessons 13–16.
- Add complete receipt, stock-list, reorder-report, reusable-block and component
  testing lessons, with downloadable examples, expected output and small exercises.
- Simplify the course index and move advanced setter and collection-lifetime
  details into the reference. Check both learning paths and all 22 executable cases.
- Bundle the consolidated course and matching public help with the starter,
  packaging tools and VS Code extension 0.6.4.

## 0.6.3 — 2026-11-07

- Generate the starter quick-start download link from release metadata.
- Carry runtime dependency notices and license texts into generated deployments,
  with pinned inventory entries verified after relocation.
- Make the beginner course's first milestone and optional integration paths
  clearer. Put common editing questions first in the optional reference.
- Welcome readers to the component example after objects and basic tests, and
  describe its numbering literally. No source-language contract changes.

## 0.6.1 — 2026-11-07

- Repair installed documentation and extension help/support links; pin public
  guides to the matching release. Include a starter quick start and license.
- Check assembled ZIP/VSIX documentation and release identity before publication.
  Launchers explain the JDK 23 minimum before application class loading.
- Add a beginner-friendly component composition lesson and a three-layer world
  explanation. Correct the Java-capability lesson's constructor spelling.
- Clarify shipped Java tools, separately maintained Lean proofs, platform evidence
  and benchmark revision/scope. Improve benchmark loading and variability labels.
- Include the post-0.6.0 library-backed game worlds and bounded frontend/callback
  adapter validation already merged on main. No source-language contract change.

## 0.6.0 — 2026-11-07

The first seedless language revision intentionally breaks the
0.5.0 language and embedding contracts; no compatibility mode is provided.

- Use a fixed Object/Class/Metaclass/Lambda graph with an empty Object protocol.
  Load native unit/Boolean protocols as ordinary libraries with explicit inputs.
- Require initializers for all source slots and locals, and an explicit final
  expression or return operand in methods, factories and lambdas. Private
  initializer work can be empty; empty executable input is rejected.
- Remove runtime seed adoption and native null/Boolean identities. Preserve
  incoming host null and Booleans as foreign values, and choose identity-query
  results from values supplied by the caller.
- Use native artifact version 3, the `native-sovereign-v1` profile and
  `native-core-v3` transport. Fresh/reset sessions export no value handles;
  legacy artifacts and null nodes are rejected.
- Use bracket constructor parameters/routes, private and immutable declarations
  by default, explicit `pub` publication and `var` mutation. Immutable locals
  use `let`; mixin occurrences retain disjoint storage and finite publication maps.
- Preserve independent source histories, native capability confinement and
  resumable execution across the Java/Lean conformance corpus. Optional Lean
  preparation policies retain their separate refinement and measurement scope.
- Consolidate the specification/Java/Lean evidence map and Learn VarioHyve
  language reference. Ship matching starter, packaging tools and VS Code
  extension **0.6.0**; the installation lesson points to this release.

Source/native proof integration, the full Lean audit, Java tests and cross-VM
conformance checks pass. The
[accepted design note](https://github.com/plug-obp/variohyve/blob/v0.6.3/docs/design-notes/seedless-language-and-explicit-values.md) (source access required)
records the contract, validation evidence and proof boundaries.

## 0.5.0 — 2026-10-28

Release the native execution and frontend refinements before the seedless
language transition. VS Code extension remains **0.4.0**.

- Run native sessions with indexed code, structural metadata, heap rows and
  handles, allocation-paced tracing, and separate external refinement observers.
- Preserve independent source histories and ordered effects across collection,
  linking, suspension and resumption. Keep optional function/class/initializer
  preparation tied to checked refinement and explicit workload measurements.
- Improve Lean parsing and source admission with proved scanner refinements,
  prepared indexes and source-produced-core admission for normal imports.
- Audit Lean declarations by owning module, including private and generated
  declarations, and consolidate repository guidance and revision-pinned history.

The seedless design is recorded for the next language revision. This release
retains the existing seed, implicit-null and boundary contracts.

## 0.4.0 — 2026-10-25

Add the native execution milestone and native recipe driven packaging worlds.

- Execute source driven packaging recipes through explicitly granted native
  source services. Native policy selects and composes dependencies while the
  host retains file access, classloading and publication authority.
- Expand native execution with symbolic integer support, loadable Natural/List
  kernel modules, and resumable sessions with explicit imports, sends and handles.
- Strengthen the independent Lean native semantics and Java comparison corpus,
  including retained histories, cyclic code graphs and frontend boundaries.
- Keep source validation, native execution budgets, failures and re-entry
  explicit across tooling and packaging flows.

**Migration:** the preview advances to 0.4.0. VS Code extension remains 0.4.0;
the extension API and package version are tracked independently from the language
distribution.

## 0.3.2 — 2026-10-16

Public release of the packaging changes below, with VS Code extension **0.4.0**.
Preserve source bytes across Windows checkouts so packaged native libraries
match their frozen provenance digests. The 0.3.0 and 0.3.1 validation candidates
were tagged but not publicly released.

## 0.3.1 — unpublished candidate, 2026-10-16

Packaging validation candidate with VS Code extension **0.4.0**.
The tagged 0.3.0 candidate was not published: Windows validation found test
assertions that assumed Unix line endings and unescaped JSON paths. Correct
those assertions and bound concurrent CI JVM work without changing runtime
behavior or relaxing test deadlines. Installed-user instructions now point to
public downloads.

## 0.3.0 — unpublished candidate, 2026-10-16

Merged native world packaging into `main` before this version bump. Ships with
VS Code extension **0.4.0** and separate starter and packaging archives.

- Construct development and deployment worlds through native recipes. Modules
  receive explicit dependencies; the host supplies bounded source access,
  classloading, stream grants and publication.
- Load independently packaged Alien realizers without registration. Declare JARs
  and resources with pinned digests, compose them natively, and deploy their
  captured bytes. RE2 and the small Learn kernel capabilities use this path.
- Ship the packaging tools and a native project template in the archive and VSIX.
  Run, test, package and launch a relocated deployment through CLI or VS Code.
  Tests report native assertion details and remain outside production packages.
- Ship a tiny native source package and the same `multiply/1` client for native
  and Alien dependencies. Extracted-archive checks cover both journeys without a
  checkout, build tools or credentials, plus direct embedding without sidecars.
- Select immutable execution step budgets before runtime entry. Launch and
  deployment metadata accept `execution.maxSteps`; native policy declares the
  deployment budget through `output.execution`. Nested imports/callbacks share
  the active budget; the default independent-entry limit remains 100000.
- Remove unused OBP3 dependencies and keep ANTLR generator dependencies out of
  installed runtimes. Document the GitHub Packages token needed for source builds.
- Apply conservative recipe editor help throughout marked projects; bind actual
  specification examples to stable IDs and publish a contract conformance map.
- Add two Learn chapters for custom worlds and native packages. Preserve earlier
  public tutorials with a version selector; the latest release is the default.

**Migration:** existing launch/deployment manifests remain valid without an
`execution` field. The project template now supplies a `multiply/1` capability
instead of the earlier example's `factor` object. This is template policy, not a
language-level API. Existing applications and recipes keep their own protocols.

## 0.2.0 — 2026-10-12

Includes the changes on `main` since `v0.1.0`. Ships with VS Code extension
**0.3.0** (the previous preview shipped extension 0.2.0).

### Foreign lifetimes and Java embedding

- Native arguments and callback results attach to the enclosing foreign
  invocation. Retaining them beyond that invocation requires declared detach
  permission and an explicitly acquired receipt.
- Independent native exports use `ExpatReceipt`: send through the receipt,
  `retain()` for an independent holder, and `close()` when finished. Closed
  receipts and expired attachments fail explicitly. Canonical Expat identity
  remains separate from each holder's lifetime.
- Native GC can reclaim unreachable Alien wrappers without identity caches
  retaining them permanently. Reimport preserves foreign identity and identity
  hashes. Releasing an adapter's hold does not close an unrelated foreign resource.
- Host lists and maps acquire receipts for retained native entries, release
  replaced entries, and provide explicit `close()`. Snapshot callbacks protect
  their entries until completion.
- Cross-boundary cycles remain legal and conservatively retained; this release
  does not provide automatic collection of arbitrary foreign/native cycles.

**Java migration:** keep module/evaluation results that are native references in
try-with-resources blocks and use their receipts for sends and transport. A saved
`VHExpat` alone is no longer a durable hold. Adapters storing native arguments must
declare `ForeignOperation.detachable(...)` and acquire a receipt with
`CallbackContext.detachArgument(...)` or `ForeignOperation.retainArgument(...)`
before storing them. Callback-result detachment has a separate permission.
Close each owned receipt when its use ends; compare `receipt.expat()` for canonical
identity. Scalar results such as Java numbers need no receipt. The bundled
embedding tutorial uses the updated API.

### Frontend and editor

- Shared UTF-16 source coordinates improve diagnostics, including Unicode,
  multiline text and individual cascade arms. Runtime source metadata is optional
  and remains separate from executable core trees.
- Descriptors are opaque, inert tooling text, with verbatim fences for arbitrary
  payloads. Method-header and trailing descriptors are supported and receive
  distinct metadata highlighting. Tools explicitly opt into interpreting them.
- Bounded, cancellable analysis coalesces editor updates and distinguishes
  incomplete analysis from invalid source. API help reports conditional evidence
  rather than promising dynamic message resolution.
- Improve literal and starter API help, untitled documents, assistance status,
  folding, selection ranges, server shutdown and restart.
- Fix Run/Test selection and cancellation races, stale runtime diagnostics,
  terminal navigation sequences and multiline input.
- Add **Evaluate Selection in Scratch** and **Evaluate Scratch**. These execute
  an independent expression in a fresh tooling context; they do not capture the
  original method's locals or resume a failed execution.
- Refresh the tutorial with inline, downloadable examples matching the runtime.
- Use the same VarioHyve and Java highlighting engine and token palette in the
  web specification, PDF specification and deployed tutorial.

### Runtime and packaging

- Finalize class definitions before publication and make initialization routes
  and member realization transitions explicit.
- Reuse complete layouts and selected contribution metadata, and lazily prepare
  reusable declaration/function metadata to reduce repeated runtime work and
  allocation. Performance depends on the workload; no universal speedup is claimed.
- Fix Windows starter CI failures caused by a five-second frontend deadline
  rejecting valid programs under load. Batch reads retain structural/work limits
  and cancellation without a wall-clock deadline; interactive reads retain theirs.
  Correct platform-specific paths in the extension test harness so Windows runs
  the same launch, cancellation and scratch regressions.
- Keep the extracted starter self-contained apart from its required JDK, and
  package the matching language server and runner in the extension.

## 0.1.0 — 2026-10-09

- First public preview: starter archives for macOS, Linux and Windows, and
  VS Code extension 0.2.0 with the matching runner and language server.
- JavaHostKernel console, scalar and collection protocols, SUnit, and explicit
  Run/Test/Stop commands.
- Eight tutorial lessons, executable examples and Java interoperability clients.

Downloads and per-release checksums:
[public preview releases](https://github.com/plug-obp/variohyve-benchmarks/releases).
