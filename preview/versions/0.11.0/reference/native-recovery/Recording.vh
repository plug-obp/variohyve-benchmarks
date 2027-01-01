// The driver plays all roles so we can compare two histories of one gap report.
class Recording[files, importModule, guardMirror, ensureMirror] {
    exceptions = importModule(files.resolve("native-exceptions/Exceptions.vh"), guardMirror, ensureMirror);
    recovery = importModule(files.resolve("native-recovery/Recovery.vh"), exceptions);

    // The recorder knows whether the write took effect. Here a failed
    // synchronous write cannot commit later. Only an inquiry reveals this.
    pub operation = { pub field { "flow" } };
    pub originalReceipt = {};
    var evidence = recovery.notCommitted;
    var write = fun { ? };
    var issued = "never";
    var count = fun { count = fun { "repeated" }; "once" };
    var queried = "never";
    var countQuery = fun { countQuery = fun { "repeated" }; "once" };
    var writtenKey = {};
    var queriedKey = {};
    record(key) {
        writtenKey = key;
        issued = count();
        write()
    }
    lookup(key) {
        queriedKey = key;
        queried = countQuery();
        evidence
    }

    assessment = recovery.open(operation, fun(key) { record(key) }, fun(key) { lookup(key) });
    integrator = assessment.choice;
    worker = assessment.work;
    display = assessment.view;
    reconciler = assessment.inquiry;
    names = {
        pub waiting { "waiting" }
        pub authorized { "authorized" }
        pub withheld { "withheld" }
        pub pending { "pending confirmation" }
        pub committed { "committed" }
        pub notCommitted { "not committed" }
    };

    pub authorize { integrator.authorize.visit(names) }
    pub withhold { integrator.withhold.visit(names) }
    pub proceed { worker.proceed.visit(names) }
    pub status { display.status.visit(names) }
    pub check { reconciler.check.visit(names) }

    // Choose one failure point per run. Both supervisors can keep going.
    var suffix = "not reached";
    simulate(action) {
        write = action;
        let reply = proceed;
        suffix = "continued";
        reply
    }
    pub beforeWrite { simulate(fun { ? }) }
    pub afterWrite {
        simulate(fun { evidence = recovery.committed(originalReceipt); ? })
    }

    // Owner and test observations. The worker gets none of these methods.
    pub caller { suffix }
    pub failure { assessment.writeFailureOr(fun { "none" }) }
    pub receipt { assessment.receiptOr(fun { "none" }) }
    pub attempts { issued }
    pub inquiries { queried }
    pub writeKey { writtenKey }
    pub inquiryKey { queriedKey }
}
