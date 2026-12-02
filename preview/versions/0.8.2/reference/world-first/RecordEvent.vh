class RecordEvent {
    pub check(client, output) {
        client.announce({ pub ready { output.recorded } pub offline { output.recorded } })
    }
}
