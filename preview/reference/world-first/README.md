# Run a project as a world

This project has one client, an application world, and a test world. Put the
Java distribution's `bin` directory on your path and run these commands from
the project directory (or pass absolute paths to the launch files). If you
have the Lean CLI installed separately, you can also run every example here
by using `variohyve-lean-cli` with the same arguments.

```sh
variohyve-java-cli run --launch Application.world.json
variohyve-java-cli run --launch Tests.world.json
variohyve-java-cli run --launch Station.world.json
```

The results are `"Station ready"`, `"PASS"`, and `42`. Each process resolves
source paths relative to the saved file. The Java tools distribution includes
this directory under `examples/world-first`.

## Choose a source form

Use a named module for a maintained world. [Application.vh](Application.vh)
starts with `class Application[files, importModule]`. The header tells a reader
which capabilities the application receives. Its initializer uses both to
construct the client, and its `run` method uses the resulting private slot.
The test world and JSON model declare their own inputs in the same way.

For a short anonymous factory, [Probe.vh](Probe.vh) spells out
`fun(reading) { { pub sample { reading } } }`. The fixture invokes the
function once and then sends the requested action to the object it returns.

```sh
variohyve-java-cli run Probe.vh --reading=json:42 --send sample
```

This prints `42`. For a scratch version, save just
`{ pub sample { reading } }` as `Scratch.vh`. On either host, `--show-entry`
displays the implicit function the fixture supplies around the literal.

```sh
variohyve-java-cli run --show-entry Scratch.vh --reading=json:42
```

The preview shows `fun(reading)` surrounding the object. The object owns
its normal receiver and methods. Removing `--show-entry` and adding
`--send sample` runs the example.

## Keep editing the client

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
variohyve-java-cli run --json-entry data --json-entry project/pump=Pump.vh --source-entry=data station.json --send kind
variohyve-java-cli run --json-entry data --json-entry project/pump=Pump.vh --source-entry=project/pump station.json --send station
```

These commands print `"object"` and `"North"`. Remove the explicit source
entry from either command to see both candidate names. Automatic selection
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
