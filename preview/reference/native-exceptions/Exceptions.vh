// The guard handles only the body. The ensure surrounds body and handler.
class Exceptions[guardMirror, ensureMirror] {
    guard = guardMirror;
    ensure = ensureMirror;

    pub tryCatch(body, failed) {
        guard.run(body, failed)
    }

    pub tryFinally(body, cleanup) {
        ensure.run(body, cleanup)
    }

    pub tryCatchFinally(body, failed, cleanup) {
        ensure.run(fun { guard.run(body, failed) }, cleanup)
    }

    // The raise function leaves protect. Success leaves its caller instead.
    // Neither path has to inspect or wrap the value supplied by the body.
    protect(body, done) {
        let value = body(fun(issue) { ^ issue });
        done(value)
    }

    pub attempt(body, raised) {
        let issue = protect(body, fun(value) { ^ value });
        raised(issue)
    }

    // Both handlers run after the guard and the raise home have gone away.
    pub tryCatch(body, raised, failed) {
        let issue = guard.run(
            fun { protect(body, fun(value) { ^ value }) },
            fun(label) { ^ failed(label) });
        raised(issue)
    }

    pub tryCatchFinally(body, raised, failed, cleanup) {
        ensure.run(fun { tryCatch(body, raised, failed) }, cleanup)
    }
}
