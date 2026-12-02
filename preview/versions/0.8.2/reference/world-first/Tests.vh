class Tests[files, importModule, frameworkSource, outputSource] {
    client = importModule(files.resolve("Client.vh"));
    framework = importModule(files.resolve(frameworkSource));
    output = importModule(files.resolve(outputSource));
    pub check { framework.check(client, output) }
}
