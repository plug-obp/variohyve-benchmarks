# Use a Java Alien from VarioHyve

A welcome desk needs a badge for Ada. The desk is a VarioHyve application,
and the label maker is written in Java. Package the Java class and give it
to the application. When the application asks for Ada’s label, the CLI
displays `"Hello, Ada!"`.

## Write the Java label maker

A Java object that accepts VarioHyve messages is an **Alien**. Implement
`ForeignObject` and use `resolve` to say which messages the object understands.
Here `label/1` means the message `label` with one argument. Follow that
branch of `resolve` to the Java method `label`. That method checks the name
and builds the greeting on its last line. Returning `null` from `resolve`
for any other request tells the caller that operation is absent.

<!-- example-file: examples/java/LabelMaker.java -->
```java
import vh.vm.boundary.BoundaryException;
import vh.vm.boundary.Diagnostic;
import vh.vm.boundary.ForeignObject;
import vh.vm.boundary.ForeignOperation;

/** A deliberately small Java capability: format one nonblank name. */
public final class LabelMaker implements ForeignObject {
    @Override
    public ForeignOperation resolve(String selector, int arity) {
        if (selector.equals("label") && arity == 1) {
            return arguments -> label(arguments.get(0));
        }
        return null;
    }

    public String label(Object value) {
        if (!(value instanceof String name)) {
            throw new BoundaryException(new Diagnostic(
                    BoundaryException.Kind.CONVERSION,
                    Diagnostic.Reason.CONVERSION_FAILED,
                    "label needs a String", null));
        }
        if (name.isBlank()) {
            throw new BoundaryException(new Diagnostic(
                    BoundaryException.Kind.FOREIGN_FAILURE,
                    Diagnostic.Reason.FOREIGN_REJECTION,
                    "label needs a nonblank name", null));
        }
        return "Hello, " + name.trim() + "!";
    }
}
```

[Download LabelMaker.java](examples/java/LabelMaker.java)

## Package the class

Start in the extracted starter’s `learn/projects/label-maker` folder. Keep
that working directory for every command below. With JDK 23 or newer on
your path, build the JAR using the boundary API shipped with the starter:

```sh
javac --release 23 -cp "../../../lib/*" -d classes ../../examples/java/LabelMaker.java
jar --create --file labels/provider.jar -C classes LabelMaker.class
```

The `labels` folder is the package. Its manifest names the Java class to
load and records the exact JAR it belongs to. Get your JAR’s SHA-256 digest
with the command for your terminal.

| Terminal | Command |
|---|---|
| macOS | `shasum -a 256 labels/provider.jar` |
| Linux | `sha256sum labels/provider.jar` |
| Windows PowerShell | `(Get-FileHash labels/provider.jar -Algorithm SHA256).Hash.ToLowerInvariant()` |

In the supplied `labels/alien.json`, replace `<JAR-SHA256>` with the
64 lowercase hex digits from that command. Save the file. If you later
rebuild the JAR, update its digest here.

<!-- example-file: projects/label-maker/labels/alien.json -->
```json
{
  "format": "variohyve-java-alien-1",
  "boundary": "variohyve-java-boundary-1",
  "java": 23,
  "entry": "LabelMaker",
  "jars": [{"path": "provider.jar", "sha256": "<JAR-SHA256>"}],
  "deployment": {"provisioning": "none", "resources": []}
}
```

[Download alien.json](projects/label-maker/labels/alien.json)

## Use it from VarioHyve

`Welcome.vh` receives a label maker, keeps it in a slot, and sends it the
ordinary message `label("Ada")`.

<!-- example-file: projects/label-maker/Welcome.vh -->
```vh
class Welcome[labels] {
    labels = labels;

    pub greet {
        labels.label("Ada")
    }
}
```

[Download Welcome.vh](projects/label-maker/Welcome.vh)

In the startup recipe, `loadAlien("labels")` opens the package, constructs
its `LabelMaker` entry and returns that Java object. `importModule` reads
the captured `Welcome.vh` source and constructs `Welcome` with the object
as its `labels` argument.

<!-- example-file: projects/label-maker/Start.vh -->
```vh
importModule(files.resolve("Welcome.vh"), loadAlien("labels"))
```

[Download Start.vh](projects/label-maker/Start.vh)

The included launch file selects this directory for sources and Alien
packages, starts with `Start.vh`, then sends `greet` to the application.

<!-- example-file: projects/label-maker/Welcome.vh.launch.json -->
```json
{
  "format": "variohyve-launch-1",
  "root": ".",
  "alienRoot": ".",
  "recipe": "Start.vh",
  "selector": "greet",
  "arguments": []
}
```

[Download Welcome.vh.launch.json](projects/label-maker/Welcome.vh.launch.json)

Run the application from the same `learn/projects/label-maker` directory:

```sh
../../../bin/variohyve-java-cli world ../../.. Welcome.vh.launch.json
```

On Windows PowerShell use `..\..\..\bin\variohyve-java-cli.bat world ..\..\.. Welcome.vh.launch.json`.

```text
"Hello, Ada!"
```

**Make it yours.** Change `"Ada"` to `"Grace Hopper"` in `Welcome.vh`.
Run the same command again. It prints `"Hello, Grace Hopper!"` using the
Java package you already built.

For the label maker’s VarioHyve API description, open
[LabelMaker.vh](examples/java/LabelMaker.vh). For a provider with a separate
dependency JAR or a deployable application, see the
[custom Alien guide](https://obpcdl.org/variohyve-benchmarks/preview/versions/0.8.1/reference/custom-aliens.html).

[Next: Use a VarioHyve calculator from Java](14-embedding.md)
