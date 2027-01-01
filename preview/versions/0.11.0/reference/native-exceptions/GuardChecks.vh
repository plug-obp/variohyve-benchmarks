// Direct mirror observations, independent of any exception library.
class GuardChecks[guardMirror] {
    guard = guardMirror;
    pub token = fun { "kept" };
    pub same { guard.run(fun { token }, fun(problem) { ? }) }
    pub lookalike { guard.run(fun { "languageFailure" }, fun(problem) { ? }) }
    pub miss { guard.run(fun { self.missing }, fun(problem) { problem }) }
    pub wrongArity { guard.run(fun { self.token(1) }, fun(problem) { problem }) }
    pub earlyRead {
        guard.run(fun { let first = later; let later = token; first }, fun(problem) { problem })
    }
    class Cycle < Cycle {}
    pub cycle { guard.run(fun { Cycle }, fun(problem) { problem }) }
    pub badBody { guard.run({}, fun(problem) { problem }) }
    pub unusedHandler { guard.run(fun { "ok" }, {}) }
    pub badHandler {
        guard.run(fun { guard.run(fun { ? }, {}) }, fun(problem) { problem })
    }
    var started = "untouched";
    pub badInput {
        guard.run(fun { guard.run(fun { started = "ran" }, 1) },
            fun(problem) { problem })
    }
    pub notRun { started }

    var status = "idle";
    pub state { status }
    pub continued {
        let value = guard.run(
            fun { status = "before"; ?; status = "after" },
            fun(problem) { status });
        status = "continued";
        value
    }
    makeExit { fun { ^ status!("operand") } }
    pub stale {
        let exit = makeExit;
        guard.run(exit, fun(problem) { problem })
    }
    failWithExit { status = fun { ^ "leaked" }; ? }
    pub staleBody { guard.run(fun { failWithExit }, fun(problem) { "caught" }) }
    pub savedExit { guard.run(status, fun(problem) { problem }) }

    test(f) {
        guard.run(fun { ^ f() }, fun(problem) { 7 });
        9
    }
    pub returned { test(fun { 3 }) }
    pub failedOperand { test(fun { ? }) }
    pub directFailure {
        guard.run(fun { ^ ? }, fun(problem) { 7 });
        9
    }
    pub returnedGuard { ^ guard.run(fun { ? }, fun(problem) { 7 }) }
    class Initializer {
        pub answer = guard.run(fun { ^ 3 }, fun(problem) { 7 });
    }
    pub premature { Initializer().answer }

    var mark = fun { mark = fun { "again" }; "once" };
    var attempts = "none";
    badBase { attempts = mark(); ? }
    class Broken < badBase {}
    pub broken { guard.run(fun { Broken }, fun(problem) { problem }) }
    pub realizations { attempts }

    // Each run concerns one operation. Use fresh instances for the two histories.
    var written = "absent";
    var action = fun { "waiting" };
    record(writeFirst) {
        action = fun { "pending confirmation" };
        writeFirst();
        ?
    }
    run() {
        let reply = guard.run(fun { action() }, fun(problem) { "pending confirmation" });
        status = "continued";
        reply
    }
    pub beforeWrite { action = fun { record(fun { "skip" }) }; run() }
    pub afterWrite { action = fun { record(fun { written = "committed" }) }; run() }
    pub proceed { action() }
    pub audit { written }
}
