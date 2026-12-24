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
