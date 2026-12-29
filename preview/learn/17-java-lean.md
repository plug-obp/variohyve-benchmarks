# Update a departure board with Java and Lean

The train has moved from Platform 3 to Platform 7. A station running on
Java needs to update a departure board running on Lean. Write both parts
in VarioHyve and give the station one way to change the display.

## Run the announcement

Start with [JDK 23 or newer](01-install.md) and the
[matching downloads](https://obpcdl.org/variohyve-benchmarks/preview/versions/0.10.0/).
Choose the Java starter and a Lean preview for your operating system and
processor. The starter includes the three files below. You can run this
project without installing a Lean compiler.

Extract both archives into the same folder. Open a Bash terminal there
on macOS or Linux. Check that `java` is on your `PATH` and keep this
terminal open for the whole lesson.

```sh
starter="$PWD/vh-host-0.10.0"
lean="$PWD/variohyve-native"
cd "$starter/learn/projects/platform-change"
```

Package the station once. The Java starter supplies the tools for this step.

```sh
"$starter/bin/variohyve-java-cli" build-providers --source . --output station-build --java-sdk "$starter" Build.vh --send build
```

The command prints the path to `station-build/plan.json`. The plan identifies
the Java worker program and the station package it can run. Use the plan
you just built. A plan from someone else can start programs on your machine.

Now run the board on Lean. The last argument gives the new platform.

```sh
"$lean/bin/variohyve-lean-cli" run --source-root . --source-entry=host-scalars --java-provider station-build/plan.json --alien-root station-build/packages Board.vh --load=cap:loadAlien --send announce "Platform 7"
```

```text
"Platform 7"
```

That text came from the board’s own display. How did the station change it?

## Follow the announcement

In `Board.vh`, `screen` starts on Platform 3. The board loads the station
package and calls its factory with that same screen. Follow the two lines
in `announce`. First the board asks the station to change the platform.
Then it reads the screen.

<!-- example-file: projects/platform-change/Board.vh -->
```vh
class Board[load] {
    screen = {
        var line = "Platform 3";
        pub show(text) { line = text; 0 }
        pub read { line }
    };
    station = load("station").apply(screen);

    pub announce(platform) {
        station.change(platform);
        screen.read
    }
}
```

[Download Board.vh](projects/platform-change/Board.vh)

The command supplies the package loader to the board’s `load` parameter
with `--load=cap:loadAlien`. The plan selects the Java worker and
`--alien-root` tells it where to find the packages. The board uses
`host-scalars` so it can write text and numbers directly in its source.

In `Station.vh`, the station keeps a reference to the screen in `display`.
When the board asks for a change, the station sends `show` back to that
screen on Lean. This return trip is a **callback**.

<!-- example-file: projects/platform-change/Station.vh -->
```vh
class Station[board] {
    display = board;

    pub change(platform) {
        display.show(platform)
    }
}
```

[Download Station.vh](projects/platform-change/Station.vh)

Notice that `show` updates `line` and returns `0`. The board gets the
platform name by reading its changed slot after the callback finishes.

## Give the station just one message

`Build.vh` is the recipe you ran at the start. It packages `Station.vh` for
the Java worker under the name `station`.

<!-- example-file: projects/platform-change/Build.vh -->
```vh
class Build[packages] {
    writer = packages;

    pub build {
        writer.module("Station.vh")
            .callback("board", "show", 1)
            .java("station");
        writer.finish
    }
}
```

[Download Build.vh](projects/platform-change/Build.vh)

The line `.callback("board", "show", 1)` lets the station keep its `board`
input and send it `show` with one argument. The station can update the screen.
The recipe gives it no way to ask the screen for `read`.

## Make it yours

Change the last argument to `"Platform 12"`. Reuse the same station package.

```sh
"$lean/bin/variohyve-lean-cli" run --source-root . --source-entry=host-scalars --java-provider station-build/plan.json --alien-root station-build/packages Board.vh --load=cap:loadAlien --send announce "Platform 12"
```

```text
"Platform 12"
```

To see the effect of the callback, remove `station.change(platform);` from
`Board.vh` and run that command again. The screen still says `"Platform 3"`.
Put the line back to restore announcements.

The board is read afresh on each run. If you edit `Station.vh` or `Build.vh`,
build into a new directory such as `station-build-2` and use that name in
both paths on the run command.

[Next: Choose your next project](README.md)
