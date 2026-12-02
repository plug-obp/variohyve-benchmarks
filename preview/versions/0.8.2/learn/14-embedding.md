# Use a VarioHyve calculator from Java

A Java program needs to double a quantity. Give the calculation to a VarioHyve
object and let Java print its answer. The starter includes both files for this
lesson in `learn/examples/java`.

## Write the calculator in VarioHyve

`Calculator` declares a public message, `twice(value)`. Its body sends
`times(2)` to the supplied number. The class needs no constructor inputs.

<!-- example-file: examples/java/calculator.vh -->
```vh
class Calculator {
    pub twice(value) {
        value.times(2)
    }
}
```

[Download calculator.vh](examples/java/calculator.vh)

## Call it from Java

`Embed.java` reads the file and gives its name and contents to the starter
runtime. Calling `instantiateModule(source)` constructs the calculator.
Java can then send it `twice` with a number and use the returned `Long`.

<!-- example-file: examples/java/Embed.java -->
```java
import java.nio.file.Files;
import java.nio.file.Path;
import vh.host.JavaHostKernel;
import vh.vm.bootstrap.SourceSnapshot;

public final class Embed {
    public static void main(String[] arguments) throws Exception {
        var file = Path.of(arguments[0]);
        var source = new SourceSnapshot(file.toString(), Files.readString(file));
        var runtime = new JavaHostKernel(System.in, System.out).newRuntime();

        try (var calculator = runtime.instantiateModule(source)) {
            long input = 21L;
            long answer = (Long) calculator.send("twice", input);
            System.out.println("twice(" + input + ") = " + answer);
        }
    }
}
```

[Download Embed.java](examples/java/Embed.java)

The runtime supplies the number operations used by `value.times(2)`. The
`calculator` variable holds a receipt for the VarioHyve object, called an
**Expat** when Java calls it. The `try` block keeps the calculator available
for the call and closes the receipt when Java finishes.

## Run it

From the extracted starter’s `learn` directory, compile the Java caller and
give it the calculator source file.

```sh
mkdir -p out
javac -cp '../tools/starter/lib/*' -d out examples/java/Embed.java
java -cp 'out:../tools/starter/lib/*' Embed examples/java/calculator.vh
```

In Windows PowerShell, create `out` with `New-Item -ItemType Directory -Force out`
and use `"out;../tools/starter/lib/*"` for the `java` classpath.

```text
twice(21) = 42
```

**Make it yours.** In `Embed.java`, change `21L` to `7L`. Repeat the
`javac` and `java` commands. The same VarioHyve method now returns `14`,
and Java prints `twice(7) = 14`.

[Next: From starter to your own world](15-worlds.md)

[Starter reference](reference.md) · [Back to the lessons](README.md)
