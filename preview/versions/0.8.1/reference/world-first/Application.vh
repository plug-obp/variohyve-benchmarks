class Application[files, importModule] {
    client = importModule(files.resolve("Client.vh"));
    pub run { client.announce({ pub ready { "Station ready" } }) }
}
