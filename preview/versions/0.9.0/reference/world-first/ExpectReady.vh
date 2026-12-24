// The interaction assertion accepts exactly the expected notification.
class ExpectReady {
    pub check(client, output) {
        client.announce({ pub ready { output.passed } })
    }
}
