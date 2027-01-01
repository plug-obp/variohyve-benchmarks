// Forward the supplied grants to the library at construction.
class Checks[files, importModule, guardMirror, ensureMirror] {
    exceptions = importModule(files.resolve("Exceptions.vh"), guardMirror, ensureMirror);
    load = importModule;
    callback = files.resolve("Callback.vh");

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

    pub simple {
        exceptions.tryCatch(fun { self.missing }, fun(problem) { problem })
    }

    // The caller chooses whether supplying a unit or leaving the assessment
    // is appropriate. The decoder only receives permission to ask.
    class MissingUnit[name] {
        pub field = name;
    }
    pub problem = MissingUnit("flow");
    decode(ask) {
        note("missing");
        let unit = ask(problem);
        note("continued");
        unit
    }
    pub supplyUnit {
        events = Start();
        exceptions.tryCatchFinally(
            fun { decode(fun(issue) { note(issue.field); "L/s" }) },
            fun(label) { note("fault"); label },
            fun { note("cleanup") })
    }
    pub deferUnit {
        events = Start();
        exceptions.tryCatchFinally(
            fun { decode(fun(issue) { ^ issue }) },
            fun(label) { note("fault"); label },
            fun { note("cleanup") });
        "continued"
    }
    pub success {
        events = Start();
        exceptions.tryCatchFinally(
            fun { note("body"); "answer" },
            fun(problem) { ? },
            fun { note("cleanup") })
    }
    pub handled {
        events = Start();
        exceptions.tryCatchFinally(
            fun { note("body"); ? },
            fun(problem) { note("handler"); problem },
            fun { note("cleanup") })
    }
    pub handlerFailed {
        events = Start();
        exceptions.tryCatchFinally(
            fun { note("body"); ? },
            fun(problem) { note("handler"); self.missing },
            fun { note("cleanup") })
    }
    pub rejectedHandler {
        events = Start();
        exceptions.tryCatchFinally(fun { note("unexpected") }, 1, fun { note("cleanup") })
    }
    pub cleanupFailed {
        events = Start();
        exceptions.tryCatch(fun {
            exceptions.tryCatchFinally(
                fun { note("body"); ? },
                fun(problem) { note("handler"); ? },
                fun { note("cleanup"); ? })
        }, fun(problem) { note("outer"); problem })
    }
    pub escape {
        events = Start();
        exceptions.tryCatchFinally(
            fun { note("body"); ^ "left" },
            fun(problem) { note("unexpected") },
            fun { note("cleanup") });
        "continued"
    }
    pub handlerExit {
        events = Start();
        exceptions.tryCatchFinally(
            fun { note("body"); ? },
            fun(problem) { ^ note("handler") },
            fun { note("cleanup") });
        "continued"
    }
    pub nested {
        events = Start();
        exceptions.tryFinally(fun {
            exceptions.tryFinally(fun { ^ note("operand") }, fun { note("inner") });
            ?
        }, fun { note("outer") });
        ?
    }
    pub failedNested {
        events = Start();
        exceptions.tryFinally(fun {
            exceptions.tryFinally(fun { note("body"); self.missing }, fun { note("inner") })
        }, fun { note("outer") })
    }
    pub nestedCleanup {
        events = Start();
        exceptions.tryFinally(fun { ^ note("operand") }, fun {
            exceptions.tryFinally(fun { note("closing") }, fun { note("inner") })
        });
        ?
    }
    pub failedOperand {
        events = Start();
        exceptions.tryCatch(fun {
            exceptions.tryFinally(fun { ^ self.missing }, fun { note("cleanup") })
        }, fun(problem) { note("caught"); 7 });
        9
    }
    pub lostReturn {
        events = Start();
        exceptions.tryCatch(fun {
            exceptions.tryFinally(fun { ^ note("pending") }, fun { note("cleanup"); ? })
        }, fun(problem) { note("caught"); problem })
    }

    // The callback's attempted crossing must reach the importer. Neither
    // callback-local action runs. The outer caller sees the import failure.
    pub barrier {
        events = Start();
        exceptions.tryCatchFinally(fun {
            load(callback, exceptions, fun { ^ "escaped" }, fun { note("forbidden") });
            "suppressed"
        }, fun(problem) { note("handler"); problem }, fun { note("outer") })
    }
}
