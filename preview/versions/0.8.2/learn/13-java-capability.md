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

Give `Welcome.vh` a loader and the folder name `labels` when it starts.
It calls the loader once and keeps the Java object in a slot. When
the desk receives `greet(name)`, it asks that object to format the name.

<!-- example-file: projects/label-maker/Welcome.vh -->
```vh
class Welcome[loadAlien, provider] {
    labels = loadAlien(provider);

    pub greet(name) {
        labels.label(name)
    }
}
```

[Download Welcome.vh](projects/label-maker/Welcome.vh)

Run this command from the same `learn/projects/label-maker` directory.

```sh
../../../bin/variohyve-java-cli run --alien-root . Welcome.vh --loadAlien=cap:loadAlien --provider=labels --send greet Ada
```

```text
"Hello, Ada!"
```

`--alien-root .` limits the loader to packages under the current directory.
`--loadAlien=cap:loadAlien` gives the desk that loader, and `--provider=labels`
names the package. Finally, `--send greet Ada` calls the desk with the text
`Ada`. In Windows PowerShell use `..\..\..\bin\variohyve-java-cli.bat` with
the same arguments.

**Make it yours.** Replace the final `Ada` with `"Grace Hopper"` and run
the command again. The CLI displays `"Hello, Grace Hopper!"`. The quotes
keep the name together as one argument.

For the label maker’s VarioHyve API description, open
[LabelMaker.vh](examples/java/LabelMaker.vh). For a provider with a separate
dependency JAR or a deployable application, see the
[custom Alien guide](https://obpcdl.org/variohyve-benchmarks/preview/versions/0.8.2/reference/custom-aliens.html).

[Next: Use a VarioHyve calculator from Java](14-embedding.md)
