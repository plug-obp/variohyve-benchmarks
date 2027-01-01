// A diagnostic guard plugs into the same Exceptions library as a label guard.
class DiagnosticChecks[files, importModule, diagnosticMirror, ensureMirror] {
    diagnostics = importModule(files.resolve("Diagnostics.vh"), diagnosticMirror);
    exceptions = importModule(files.resolve("Exceptions.vh"), diagnostics, ensureMirror);
    mirror = diagnosticMirror;
    load = importModule;
    callback = files.resolve("Callback.vh");

    var attempts = "none";
    var mark = fun { mark = fun { "replayed" }; "once" };
    var state = "open";
    var saved = {};
    pub status { state }
    pub calls { attempts }
    pub read {
        attempts = mark();
        self.reading("flow")
    }
    pub fallback {
        exceptions.tryCatchFinally(
            fun { read },
            diagnostics.on("messageNotUnderstood", fun(report) {
                saved = report;
                "unavailable"
            }),
            fun { state = "closed" })
    }
    pub kind { saved.kind }
    pub reason { saved.reason }
    pub selector { saved.selector }
    pub arity { saved.arity }
    pub frames { saved.frameCount }
    pub firstRole { saved.frameRole(0) }
    pub firstLabel { saved.frameLabel(0) }
    pub truncated { saved.truncated }
    pub rethrow { saved.rethrow }
    pub cause { saved.causeOr(fun { ^ "none" }).reason }
    pub priorSelector { saved.causeOr(fun { ^ "none" }).selector }
    pub original {
        saved.causeOr(fun { ^ "none" }).causeOr(fun { ^ "none" }).reason
    }
    pub causesTruncated { saved.causesTruncated }

    // The unmatched inner catch must leave the original diagnostic intact.
    remember(body) {
        exceptions.tryCatch(body, fun(report) { saved = report; report.reason })
    }
    pub unmatched {
        remember(fun {
            exceptions.tryCatchFinally(
                fun { read },
                diagnostics.on("hole", fun(report) { "wrong handler" }),
                fun { state = "closed" })
        })
    }
    pub again { remember(fun { saved.rethrow }) }
    pub unrelated {
        let original = saved;
        remember(fun { exceptions.tryCatch(fun { ? }, fun(other) { original.rethrow }) })
    }
    pub ordered {
        exceptions.tryCatch(fun { ? },
            diagnostics.on("deadContext", fun(report) { "wrong handler" },
                diagnostics.on("hole", fun(report) { "second" })))
    }
    pub success { exceptions.tryCatch(fun { "hole" }, fun(report) { ? }) }
    pub early {
        exceptions.tryCatchFinally(fun { ^ "left" }, fun(report) { ? }, fun { state = "early" });
        ?
    }
    pub domain {
        exceptions.tryCatch(fun(raise) { raise("domain") }, fun(issue) { issue }, fun(report) { ? })
    }
    pub mixed {
        exceptions.tryCatch(fun(raise) { ? }, fun(issue) { ? },
            diagnostics.on("hole", fun(report) { "caught" }))
    }
    pub earlyRead { remember(fun { let first = later; let later = {}; first }) }
    makeExit { fun { ^ "escaped" } }
    pub stale { remember(makeExit) }
    class Cycle < Cycle {}
    pub cycle { remember(fun { Cycle }) }
    invoke(f) { f() }
    class Initializer { pub answer = invoke(fun { ^ 3 }); }
    pub premature { remember(fun { Initializer().answer }) }
    pub conversion { remember(fun { mirror.rethrow({}) }) }
    pub badBody { remember({}) }
    pub badHandler {
        remember(fun { exceptions.tryCatch(fun { self.reading("flow") }, fun(report) { ? }) })
    }
    pub badCleanup {
        remember(fun { exceptions.tryFinally(fun { self.reading("flow") }, fun { ? }) })
    }
    pub chain {
        remember(fun {
            exceptions.tryCatchFinally(
                fun { self.reading("flow") },
                fun(report) { ? },
                fun { self.closeReader })
        })
    }
    pub cleanAfterRecovery {
        remember(fun {
            exceptions.tryCatchFinally(
                fun { ? }, fun(report) { "handled" }, fun { self.closeReader })
        })
    }
    pub sameReason {
        remember(fun { exceptions.tryCatch(fun { self.first }, fun(report) { self.second }) })
    }
    pub rethrowCause {
        remember(fun { saved.causeOr(fun { ? }).rethrow })
    }
    wrap(action) { fun { exceptions.tryCatch(action, fun(report) { ? }) } }
    pub longChain {
        let four = wrap(wrap(wrap(wrap(fun { self.start }))));
        remember(wrap(wrap(wrap(wrap(four)))))
    }
    pub eighth {
        let next = fun(report) { report.causeOr(fun { ^ "short" }) };
        let fourth = next(next(next(saved)));
        let eighthReport = next(next(next(next(fourth))));
        eighthReport.causeOr(fun { ^ "end" });
        "too long"
    }
    // Keep each caller live even with compact execution.
    layer(task) { fun { let answer = task(); answer } }
    fourLayers(task) { layer(layer(layer(layer(task)))) }
    pub deep {
        let sixteen = fourLayers(fourLayers(fourLayers(fourLayers(fun { ? }))));
        remember(fourLayers(fourLayers(fourLayers(fourLayers(sixteen)))))
    }
    pub nested {
        exceptions.tryCatch(fun { self.reading("flow") },
            fun(report) { remember(fun { ? }) })
    }
    pub replacedReturn {
        remember(fun { exceptions.tryFinally(fun { ^ "discarded" }, fun { ? }) })
    }
    pub rethrowDuringCleanup {
        let earlier = saved;
        remember(fun { exceptions.tryFinally(fun { ? }, fun { earlier.rethrow }) })
    }
    pub noCause { mirror.run(fun { ? }, fun(t) { mirror.cause(t) }) }
    pub wrongAlternative {
        mirror.run(fun { ? }, fun(t) { mirror.selectReason(t, "hole", fun { "selected" }, "unused") })
    }
    pub wrongCauseAlternative {
        mirror.run(fun { ? }, fun(t) { mirror.selectCause(t, "unused", fun { "selected" }) })
    }
    pub tokenAsBody { mirror.run(fun { ? }, fun(t) { mirror.run(t, fun(other) { "misused" }) }) }
    pub tokenAsBranch { mirror.run(fun { ? }, fun(t) { mirror.selectCause(t, t, fun { "ok" }) }) }
    // The first diagnostic guard runs while an independent ensure is
    // propagating a failure. The old work is outside its stack window.
    pub duringCleanup {
        exceptions.tryFinally(fun { self.beforeCleanup }, fun { remember(fun { ? }) })
    }
    pub priorFrames { saved.causeOr(fun { ^ "none" }).frameCount }
    pub duringRethrow {
        let earlier = saved;
        exceptions.tryFinally(fun { earlier.rethrow }, fun { remember(fun { ? }) })
    }
    pub wrongArity { remember(fun { self.read("arg") }) }
    // The failed realization is cached. Later reads cannot acquire a
    // different origin, broaden stack visibility or repeat its effects.
    var started = fun { started = fun { "twice" }; "once" };
    var hit = "never";
    badBase { hit = started(); self.missingBase(1, 2) }
    class Broken < badBase {}
    pub cached { remember(fun { Broken }) }
    pub cachedInHandler {
        remember(fun { exceptions.tryCatch(fun { ? }, fun(other) { Broken }) })
    }
    pub unguarded { Broken }
    pub realizations { hit }
    pub invalidIndex { saved.frameRole(999) }
    pub forged { mirror.rethrow({}) }
    pub invalidName { exceptions.tryCatch(fun { ? }, diagnostics.on({}, fun(report) { ? })) }
    var local = "skipped";
    pub inside { local }
    pub barrier {
        exceptions.tryCatchFinally(fun {
            load(callback, exceptions, fun { ^ "escaped" }, fun { local = "forbidden" });
            "suppressed"
        }, fun(report) { report.kind }, fun { state = "outside" })
    }
}
