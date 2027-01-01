class RaiseChecks[files, importModule, guardMirror, ensureMirror] {
    exceptions = importModule(files.resolve("Exceptions.vh"), guardMirror, ensureMirror);

    class MissingUnit[name] {
        pub field = name;
        pub whenMissingUnit(supply, forward) { supply(field) }
    }
    class InvalidReading[text] {
        pub raw = text;
        pub whenMissingUnit(supply, forward) { forward(self) }
    }
    pub badReading = InvalidReading("overflow");

    // The decoder can abandon its read. Only the outer owner handles
    // bad readings. Its handler runs after both cleanups.
    read(decode) {
        events = Start();
        exceptions.attempt(fun(forward) {
            exceptions.tryCatchFinally(
                fun(raise) {
                    exceptions.tryFinally(fun { decode(raise) }, fun { note("close") })
                },
                fun(issue) {
                    issue.whenMissingUnit(
                        fun(field) { note(field); "L/s" },
                        fun(other) { note("forward"); forward(other) })
                },
                fun(label) { note("fault"); label },
                fun { note("finish") })
        }, fun(issue) { note("owner"); issue })
    }
    pub missingUnit { read(fun(raise) { raise(MissingUnit("flow")); ? }) }
    pub forwardReading { read(fun(raise) { raise(badReading); ? }) }
    pub asValue { read(fun(raise) { badReading }) }
    pub fault { read(fun(raise) { self.missing }) }
    pub escape { read(fun(raise) { ^ "left" }); ? }
    pub lambda {
        let answer = read(fun(raise) { fun { "kept" } });
        answer()
    }

    // A failure in cleanup replaces the pending raise before delivery.
    pub replaced {
        read(fun(raise) {
            exceptions.tryFinally(fun { raise(badReading) }, fun { note("broken"); ? })
        })
    }
    pub raisedHandlerFailed {
        events = Start();
        exceptions.tryCatchFinally(
            fun(raise) { raise(badReading) },
            fun(issue) { note("raised"); self.missing },
            fun(label) { note("unexpected") },
            fun { note("finish") })
    }
    pub faultHandlerFailed {
        events = Start();
        exceptions.tryCatchFinally(
            fun(raise) { ? },
            fun(issue) { note("unexpected") },
            fun(label) { note("fault"); self.missing },
            fun { note("finish") })
    }

    var saved = fun(issue) { ? };
    pub keep {
        exceptions.attempt(fun(raise) { saved = raise; "finished" }, fun(issue) { ? })
    }
    pub late { saved(badReading) }
    pub duringHandler {
        exceptions.tryCatch(
            fun(raise) { saved = raise; raise(badReading) },
            fun(issue) { saved(issue) },
            fun(label) { "unexpected" })
    }
    pub unguarded {
        exceptions.attempt(fun(raise) { self.missing }, fun(issue) { "unexpected" })
    }

    class Start {
        pub name { "start" }
        pub prior { self }
    }
    class Event[action, earlier] {
        pub name = action;
        pub prior = earlier;
    }
    var events = Start();
    note(action) { events = Event(action, events); action }
    pub last { events.name }
    pub previous { events.prior.name }
    pub earlier { events.prior.prior.name }
    pub first { events.prior.prior.prior.name }
    pub beforeFirst { events.prior.prior.prior.prior.name }
}
