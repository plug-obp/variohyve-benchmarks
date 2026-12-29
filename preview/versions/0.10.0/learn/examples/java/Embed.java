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
