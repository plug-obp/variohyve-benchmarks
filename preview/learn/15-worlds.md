# From starter to your own world

The starter lessons supply a ready-made JavaHostKernel. In your own world, you
choose the objects an application receives. You can even run the same client
with a test collaborator that checks what the client did.

## Pass a value from the command line

From the starter's `learn` directory, open the station project and try its probe.
On Windows use `..\..\bin\variohyve-java-cli.bat` for the launcher in this section.

```sh
cd ../examples/world-first
../../bin/variohyve-java-cli run Probe.vh --reading="Pump 17" --send sample
```

The command prints `"Pump 17"`. The probe receives one input called `reading`.
Once the probe exists, `--send sample` asks it to return the reading. The
quotes keep the words together in the shell. Try `--reading=007` and you get
`"007"`, with both leading zeros. Change it to `--reading=int:7` to pass
the number `7`.

## Run the same client in two worlds

`Application.vh` loads `Client.vh` using a file reader and a module importer.
Its header declares both inputs. Give it those capabilities with `cap:` and
enable the text literals used in its source with `--source-entry=host-scalars`.

```sh
../../bin/variohyve-java-cli run --source-entry=host-scalars Application.vh --files=cap:files --importModule=cap:importModule --send run
```

The application prints `"Station ready"`. Its client sends `ready` to the
receiver the application gives it. The test world supplies a receiver that
checks for the same notification. Run that world with the framework and
reporter you want to use.

```sh
../../bin/variohyve-java-cli run --source-entry=host-scalars Tests.vh --files=cap:files --importModule=cap:importModule --frameworkSource=ExpectReady.vh --outputSource=TextReport.vh --send check
```

The test prints `"PASS"`. **Make it yours.** Change the command to
`--outputSource=CodeReport.vh` and run it again. It prints `1`. The client
and its test are the same. You chose how the test reports its result.

## Share a run with the editor

When you want to share a command or run it from the editor, a saved world
keeps the arguments together. The project includes the original working
application and test commands in this form.

```sh
../../bin/variohyve-java-cli run --launch Application.world.json
../../bin/variohyve-java-cli run --launch Tests.world.json
```

The application prints the same message. The test prints `"PASS"`.

To try this in VS Code, open the installation's `examples/world-first` folder.
Use **Select Run World** for `Application.world.json` and **Select Test World**
for `Tests.world.json`. Keep `Client.vh` open and choose **Run World** or
**Test World**. The matching **Show Run World Entry** and **Show Test World
Entry** commands display the source each action would run.

## Start a project for deployment

Next, assemble a project that you can deploy with its own runtime. In VS Code
run **VarioHyve: New Recipe Project** in a trusted workspace and choose a new
folder. For the command line, extract the matching packaging archive and copy
its `examples/project` folder to a writable location. The supplied launch file
records the console streams, value adapter, test entry and packaging policy
used by this project. The `world` commands below exercise those settings before
you package it. Set `VH` to the extracted tools and `PROJECT` to that copy.

```sh
export JAVA_HOME=/path/to/jdk-23
export PATH="$JAVA_HOME/bin:$PATH"
VH=/path/to/extracted/vh-packaging
PROJECT=/path/to/my-project
cp -R "$VH/examples/project" "$PROJECT"
"$VH/bin/variohyve-java-cli" world "$VH" "$PROJECT/Main.vh.launch.json" --test
"$VH/bin/variohyve-java-cli" world "$VH" "$PROJECT/Main.vh.launch.json"
```

Use absolute paths; on Windows use the `.bat` launchers and your shell's copy
command. The test prints `PASS`. Enter `Answer` during the run and it prints
`Answer: 42`. End of input prints `42`.

The project includes the native multiplier package, the SUnit library and the
packaged console and value adapter. Keep those folders when editing the files
below. Each download replaces the corresponding file in your project; the
individual source downloads do not include the supporting libraries or JARs.

## Write the application

`Main.vh` receives a multiplier and sends it `multiply(14)`. It has no ambient
kernel, console or filesystem, and does not choose how its multiplier is built.

<!-- example-file: projects/recipe-project/Main.vh -->
```vh
// The application receives its dependency; it does not select a host kernel.
class Main[multiplier] {
    multiplier = multiplier;
    pub answer { multiplier.multiply(14) }
}
```

[Download Main.vh](projects/recipe-project/Main.vh)

## Wire its world

`World.vh` constructs the [native multiplier](16-native-packages.md) with factor
3 and passes it into the application. It loads a console realizer, then supplies
the explicitly granted input and output streams. Sending `run` reads a line and
prints the application's answer. Sending `test` constructs the development suite;
ordinary runs do not import those test dependencies.

<!-- example-file: projects/recipe-project/World.vh -->
```vh
class World[files, importModule, loadAlien, provisions, nullValue, trueValue] {
    reader = files;
    importer = importModule;
    absent = nullValue;
    truth = trueValue;
    multiplier = importModule(files.resolve("packages/multiplier/Multiplier.vh"), 3);
    application = importModule(files.resolve("Main.vh"), multiplier);
    makeConsole = loadAlien("aliens/console");
    console = makeConsole(provisions.input, provisions.output);
    pub run {
        let line = console.readLine;
        absent.equals(line).ifTrue(fun { console.printLine(application.answer.toString) },
            fun { console.printLine(line.concat(": ").concat(application.answer.toString)) })
    }
    // Development dependencies are constructed only for this explicit entry.
    pub test {
        let suiteKernel = importer(reader.resolve("lib/SuiteKernel.vh"));
        let testing = importer(reader.resolve("lib/SUnit.vh"), suiteKernel);
        let tests = importer(reader.resolve("Tests.vh"), application, testing);
        let runner = importer(reader.resolve("SuiteReporter.vh"), console, truth);
        runner.run(tests.tests)
    }
}
```

[Download World.vh](projects/recipe-project/World.vh)

The adjacent-launch fixture evaluates a short expression in its supplied
context. Keep that expression in `Start.vh`. It passes the selected
capabilities to the named world's constructor. The world's methods retain
the reader and importer through private slots for test-time imports.

<!-- example-file: projects/recipe-project/Start.vh -->
```vh
importModule(files.resolve("World.vh"), files, importModule, loadAlienInTheHostProcess, provisions, null, true)
```

[Download Start.vh](projects/recipe-project/Start.vh)

The recipe passes the host loader `loadAlienInTheHostProcess` into the
world's `loadAlien` parameter. The world uses it to construct the console.
The application receives only the multiplier selected by the world.

## Check the result

`Tests.vh` builds one SUnit case. The test receives the same application instance
that the world's `run` method uses, along with the testing capability.

<!-- example-file: projects/recipe-project/Tests.vh -->
```vh
class Tests[application, testing] {
    application = application;
    testing = testing;
    pub tests {
        let suite = testing.suite("My application");
        suite.add("supplied multiplier", fun(assert) { assert.assertEquals(42, application.answer) });
        suite
    }
}
```

[Download Tests.vh](projects/recipe-project/Tests.vh)

`SuiteReporter.vh` runs the cases, prints assertion failures through its console
input and returns whether the suite passed. Its recursion visits each case and
each recorded failure; reporting is ordinary VarioHyve code too.

<!-- example-file: projects/recipe-project/SuiteReporter.vh -->
```vh
// Reporting is native policy. A raised failure aborts; assertions return a Boolean.
class SuiteReporter[console, trueValue] {
    console = console;
    success = trueValue;
    pub run(suite) { runAt(suite, 0) }
    runAt(suite, index) {
        index.lessThan(suite.count).ifTrue(fun {
            let test = suite.caseAt(index);
            let assertions = test.run;
            report(test.name, assertions, 0);
            let passed = assertions.failureCount.equals(0);
            passed.and(runAt(suite, index.plus(1)))
        }, fun { success })
    }
    report(name, assertions, index) {
        index.lessThan(assertions.failureCount).ifTrue(fun {
            console.printLine(name.concat(": ").concat(assertions.failureAt(index)));
            report(name, assertions, index.plus(1))
        })
    }
}
```

[Download SuiteReporter.vh](projects/recipe-project/SuiteReporter.vh)

Change the expected answer in `Tests.vh` from 42 to 41 and run **Test File** on
`Main.vh`, or repeat the command ending in `--test`. You will see the case name
and `Expected 41 but got 42`, followed by `FAIL` and exit status 1. Restore 42.
Assertions return a Boolean; a raised execution failure aborts this native suite.
The earlier starter `variohyve-java-cli starter test` runner has its own richer per-case recovery contract.

## Connect the editor and command line

`Main.vh.launch.json` selects `Start.vh` to construct the world and send `run`, or
`test` for a test launch. Its `packaging` section selects the native policy and
its `build` message. Paths are relative to this sidecar; `alienRoot` selects the
project's own packaged providers.

<!-- example-file: projects/recipe-project/Main.vh.launch.json -->
```json
{
  "format": "variohyve-launch-1",
  "root": ".",
  "recipe": "Start.vh",
  "selector": "run",
  "arguments": [],
  "startup": {
    "valueAdapter": "aliens/starter-values",
    "profile": "host-values",
    "provisioning": "stdio",
    "result": "discard"
  },
  "test": {
    "selector": "test",
    "arguments": []
  },
  "packaging": {
    "policy": "Package.vh",
    "selector": "build"
  },
  "alienRoot": "."
}
```

[Download Main.vh.launch.json](projects/recipe-project/Main.vh.launch.json)

The startup value adapter supplies the selected scalar protocols; changing that
adapter can change which messages integers and strings understand. The
[`.variohyve-project` marker](projects/recipe-project/.variohyve-project) keeps
editor assistance conservative throughout the project, including imported
modules. It does not run or alter the recipe.

## Declare the deployment

`Package.vh` lists the production sources and Alien packages, captures their
bytes and selects the deployed `run` entry. The runtime ingredient comes from
the installed tools. The tests and their runner are deliberately absent from
this inventory because only the development `test` entry imports them.

<!-- example-file: projects/recipe-project/Package.vh -->
```vh
// This ordinary native module owns the deployment inventory and launch policy.
class Package[sources, tools, importModule, output] {
    sources = sources;
    tools = tools;
    output = output;
    runtimeSource = tools.capture("native/RuntimeIngredients.vh");
    runtime = importModule(tools.source(runtimeSource), tools, output);
    source(path) { output.source(path, sources.capture(path)) }
    pub build {
        output.runtime("native/RuntimeIngredients.vh", runtimeSource);
        runtime.write;
        source("Main.vh");
        source("Start.vh");
        source("World.vh");
        source("packages/multiplier/Multiplier.vh");
        output.alien("aliens/starter-values", sources.alien("aliens/starter-values"));
        output.alien("aliens/console", sources.alien("aliens/console"));
        output.startup("aliens/starter-values", "host-values", "stdio", "discard");
        output.launch("Start.vh", "run");
        output.finish()
    }
}
```

[Download Package.vh](projects/recipe-project/Package.vh)

Use **Run File**, **Package Application**, then **Run Deployment** in VS Code.
The equivalent packaging and deployment commands are:

```sh
"$VH/bin/variohyve-java-cli" package "$VH" --launch "$PROJECT/Main.vh.launch.json" /path/to/new-application
/path/to/new-application/bin/variohyve-java-cli launch /path/to/new-application
```

The destination must be new. Move the resulting folder to another Java 23+
machine and run it there. It contains the runtime and pinned production
dependencies. Original sources and tools are no longer required.

Each declared file is checked against its SHA-256 digest. Merely placing a file
next to the package does not make it a dependency. Update the native policy when
adding an import. Development launch configuration and deployment policy may
deliberately choose different entries, but must agree on the capabilities each
entry requires.

Execution is unlimited by default. To opt into a limit, declare
`execution: {"maxSteps": 1000000}` in the launch JSON and
`output.execution(1000000)` in the native policy. Omission or `maxSteps: null`
keeps execution unlimited. Imports and callbacks share any finite remaining
budget of their active entry; neither resets it.

Next: [Publish and consume a tiny native package](16-native-packages.md) ·
[Back to the lessons](README.md).
