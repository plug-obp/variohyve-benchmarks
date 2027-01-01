// A caller can arrange cleanup without authority to catch any failure.
class EnsureChecks[ensureMirror] {
    ensure = ensureMirror;
    var status = "idle";
    pub state { status }
    pub token = {};

    pub same { ensure.run(fun { token }, fun { status = "value" }) }
    pub escape {
        ensure.run(fun { ^ token }, fun { status = "return" });
        ?
    }
    localExit { ^ status!("local") }
    pub innerHome {
        ensure.run(fun { localExit; status }, fun { status = "closed" })
    }
    pub fail { ensure.run(fun { self.missing }, fun { status = "failure" }) }
    pub badBody { ensure.run({}, fun { status = "no body" }) }
    pub badCleanup { ensure.run(fun { status = "body" }, {}) }
    pub badInput {
        status = "untouched";
        ensure.run(fun { status = "unexpected" }, 1)
    }
    pub cleanupFailed { ensure.run(fun { self.missing }, fun { ? }) }
    pub cleanupReturned { ensure.run(fun { ? }, fun { ^ "replacement" }) }

    // Only the prefix above the cleanup has been retired. The helper's
    // own home must still be live when its cleanup redirects the return.
    redirect(exit) {
        ensure.run(exit, fun { ^ "new" });
        ?
    }
    pub changeHome {
        let reply = redirect(fun { ^ "old" });
        status = "continued";
        reply
    }

    // The helper above the cleanup, by contrast, must already be dead.
    var saved = fun { ? };
    leave(exit) { saved = fun { ^ "stale" }; exit() }
    pub retired {
        ensure.run(fun { leave(fun { ^ "left" }) }, fun { saved() })
    }

    makeExit { fun { ^ "old" } }
    pub stale { ensure.run(makeExit, fun { status = "dead" }) }
    class Partial {
        pub field = ensure.run(fun { ^ 8 }, fun { status = "premature" });
    }
    class Ready {
        pub field = "built";
        |
        ensure.run(fun { ^ "ignored" }, fun { status = "initialized" });
        ?
    }
    pub premature { Partial().field }
    pub initialized { Ready().field }
}
