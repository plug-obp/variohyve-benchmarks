# Runnable lesson files

Run programs with `variohyve-java-cli starter run file.vh`; run `tests/lessons.vh` with
`variohyve-java-cli starter test tests/lessons.vh`. See [the installation lesson](../01-install.md)
for commands from the starter's `learn` folder.

`intentional-failures/` is separate from the passing tests. Its assertion and
runtime-error cases are teaching exercises and must return a nonzero status.

In [lesson 13](../13-java-capability.md), the VarioHyve application
[Welcome.vh](../projects/label-maker/Welcome.vh) calls the Java adapter
[LabelMaker.java](java/LabelMaker.java). [LabelMaker.vh](java/LabelMaker.vh)
describes the adapter’s public protocol. In [lesson 14](../14-embedding.md),
the Java caller [Embed.java](java/Embed.java) constructs
[calculator.vh](java/calculator.vh) and sends it `twice`.

[manifest.json](manifest.json) identifies every complete VarioHyve example,
input/output fixtures and expected exit status. The repository checker runs
the real files, compiles all Java clients against the installed starter jars,
and compares results. It also verifies tutorial code excerpts against their
source files. It never rewrites expected output automatically.

Examples that read input expect the supplied fixture or a typed line. To see
the exact output without terminal echo, redirect input, for example:

```sh
../bin/variohyve-java-cli starter run examples/greeting.vh < examples/fixtures/greeting.in
```

That command assumes the current directory is `learn`, as in the lessons.

The [starter practice path](../README.md#build-useful-programs) adds
`receipt.vh`, `stock-list.vh`, `stock-report.vh` and `stock-format.vh`. Run each
with `variohyve-java-cli starter run`. After the review desk in `federation.vh`, run
`../bin/variohyve-java-cli starter test examples/tests/review-desk.vh` from `learn` to check its collaborators.

## Course files and contributor checks

This folder contains the starter programs for lessons 1–12, the Java adapter
for lesson 13, the Java caller and VarioHyve calculator for lesson 14, and
their test and output fixtures. The [recipe projects](../projects/README.md)
include the label maker application, the worlds for lessons 15 and 16,
and the [Java–Lean departure board](../17-java-lean.md) for lesson 17.
Lesson 16 also uses the
[native multiplier package](../packages/multiplier/README.md).

From the source repository root, after building the starter distribution, run:

```sh
python3 scripts/check-learn.py --distribution vh-host/build/install/vh-host
```

This checks every example and compiles the Java clients against the packaged
jars. `python3 scripts/check-learn.py --source-only` checks the inline files,
downloads, lesson navigation and canonical recipe copies without a JDK.
