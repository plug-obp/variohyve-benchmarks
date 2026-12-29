# Run a project as a world

Put the Java distribution's `bin` directory on your path, change into its
`examples/world-first` directory, and pass a station label to [Probe.vh](Probe.vh).
If you use the Lean CLI, substitute `variohyve-lean-cli` in every example.

```sh
variohyve-java-cli run Probe.vh --reading="Pump 17" --send sample
```

This prints `"Pump 17"`. The named input `reading` supplies the value during
construction. The optional `--send sample` asks the result for that value.
Try `--reading=007` to get the text `"007"`, or `--reading=int:7` to get
the number `7`.

To run a world with both Java and Lean providers, follow the
[mixed launch walkthrough](../../vh-lean/platform/mixed-deployment.md#build-and-launch).
It builds one dynamic and one static package for each owner. Both evaluators
use the same `generic.json` plan, verify the pins and print `5`. The caller
supplies that plan separately from the saved application.

## Choose a source form

Use a named module for a maintained world. [Application.vh](Application.vh)
starts with `class Application[files, importModule]`. The header tells a reader
which capabilities the application receives. Its initializer uses both to
construct the client, and its `run` method uses the resulting private slot.
To run the application, give it the project reader and module importer.
`--source-entry=host-scalars` lets its source use text literals.

```sh
variohyve-java-cli run --source-entry=host-scalars Application.vh --files=cap:files --importModule=cap:importModule --send run
```

The application prints `"Station ready"`. The `cap:` prefix requests a
capability by name. Both the test world and the JSON model declare their own
inputs in the same way.

For a short anonymous factory, [Probe.vh](Probe.vh) spells out
`fun(reading) { { pub sample { reading } } }`. The fixture invokes the
function once and then sends the requested action to the object it returns.

For a scratch version, save just
`{ pub sample { reading } }` as `Scratch.vh`. On either host, `--show-entry`
displays the implicit function the fixture supplies around the literal.

```sh
variohyve-java-cli run --show-entry Scratch.vh --reading="Pump 17"
```

The preview shows `fun(reading)` surrounding the object. The object owns
its normal receiver and methods. Removing `--show-entry` and adding
`--send sample` runs the example.

## Keep editing the client

When you want to repeat or share an invocation, a saved world records the
target, bindings and action. These launches run the same application as above
and a test of its client. They print `"Station ready"` and `"PASS"`.

```sh
variohyve-java-cli run --launch Application.world.json
variohyve-java-cli run --launch Tests.world.json
```

Paths in a saved world resolve relative to that file. Its operands use the same
spelling as the CLI. For example, the test's `frameworkSource` is simply
`"ExpectReady.vh"` in the JSON file.

Both hosts can run the same saved world with compact continuations.
For example, `variohyve-lean-cli run --launch Application.world.json --tail-calls`
prints `"Station ready"`. Substitute `variohyve-java-cli` to run it on Java.
For a direct launch, put `--tail-calls` before the target.

In a trusted VS Code workspace, use **Select Run World** to choose
[Application.world.json](Application.world.json) and **Select Test World** to
choose [Tests.world.json](Tests.world.json). Open [Client.vh](Client.vh).
With the client still active, choose **Show Run World Entry** to see
`class Application[files, importModule]`, then **Show Test World Entry** to
see the test world's constructor. Each command uses the host selected by
`vh.worldPlatform` and reads the saved world. Neither executes the action.
**Run World** and **Test World** use those same selections when you want to
execute them.

The client sends one notification. [ExpectReady.vh](ExpectReady.vh) checks
that interaction by supplying an object that accepts `ready/0`. For a failing
test, change `to.ready` in the client to `to.offline`, save, and choose
**Test World**. On Java the diagnostic identifies the unexpected send in the
executed revision of the client. Restore `to.ready` to make the assertion pass.

Try changing these bindings in the test launch independently. The test world
uses its explicitly supplied file reader and importer to construct the
selected modules and passes the report object to the framework.

| Framework source | Output source | Result for the original client |
|---|---|---|
| `ExpectReady.vh` | `TextReport.vh` | `"PASS"` |
| `ExpectReady.vh` | `CodeReport.vh` | `1` |
| `RecordEvent.vh` | `TextReport.vh` | `"Event recorded"` |
| `RecordEvent.vh` | `CodeReport.vh` | `2` |

The recording framework accepts either notification. An integer result of
`1` is an ordinary successful return. The launcher assigns no test meaning
to the selector, result, or filename.

## Give a document a project interpretation

[Station.world.json](Station.world.json) registers two ways to open
[station.json](station.json). Its default entry constructs [Pump.vh](Pump.vh),
whose header is `class Pump[document]`, and sends `validate/0` to the resulting model. That
method returns the first pump's capacity as a signed 64-bit integer.

```sh
variohyve-java-cli run --launch Station.world.json
variohyve-java-cli run --json-entry data --json-entry project/pump=Pump.vh --source-entry=data station.json --send kind
variohyve-java-cli run --json-entry data --json-entry project/pump=Pump.vh --source-entry=project/pump station.json --send station
```

These commands print `42`, `"object"` and `"North"`. Remove the explicit source
entry from either direct command to see both candidate names. Automatic selection
requires a single match or a configured default. A registered model receives
only `document` and its explicitly supplied construction arguments.

## Relocate a saved world

From this project directory, package into two new destinations. Use a matching
host CLI at the destination. These commands work with either platform name.

```sh
variohyve-java-cli package --world Station.world.json ../station-delivery
variohyve-java-cli launch --world ../station-delivery --default-json-entry data
variohyve-java-cli package --world Application.world.json ../app-delivery --include Client.vh
variohyve-java-cli launch --world ../app-delivery --grant files --grant importModule
```

The first launch returns `42`. The deployment pins the pump recipe selected
when the station was packaged. The second returns `"Station ready"`.
`--include Client.vh` puts the imported module in the inventory. The two
destination grants let the application read that module and construct it.
Move either deployment to another directory and repeat its launch with the
new path. No command requires the producing project after publication.
Append `--tail-calls` to `launch --world` to enable compact execution at
the destination. On `package --world` it applies only to the builder.
