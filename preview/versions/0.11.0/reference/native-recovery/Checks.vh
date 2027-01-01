class Checks[files, importModule, guardMirror, ensureMirror] {
    exceptions = importModule(files.resolve("native-exceptions/Exceptions.vh"), guardMirror, ensureMirror);
    recovery = importModule(files.resolve("native-recovery/Recovery.vh"), exceptions);
    names = {
        pub waiting { "waiting" }
        pub authorized { "authorized" }
        pub withheld { "withheld" }
        pub pending { "pending" }
        pub committed { "committed" }
        pub notCommitted { "not committed" }
    };

    // Neither a worker nor a reconciler should be able to start a second
    // request during either call. Count entries even if a nested send fails.
    var mark = fun { mark = fun { "repeated" }; "once" };
    var sends = "none";
    var polls = "none";
    var poll = fun { polls = "unexpected"; recovery.notCommitted };
    var fromWork = "none";
    var fromInquiry = "none";
    reenter() {
        fromWork = a.work.proceed.visit(names);
        fromInquiry = a.inquiry.check.visit(names);
        ?
    }
    a = recovery.open({}, fun(key) { sends = mark(); reenter() }, fun(key) { poll() });
    oldChoice = a.choice;
    pub start { oldChoice.authorize; a.work.proceed.visit(names) }
    pub duringWork { fromWork }
    pub duringInquiry { fromInquiry }
    pub writes { sends }
    pub queries { polls }
    pub writeFailure { a.writeFailureOr(fun { "none" }) }
    pub inquiryFailure { a.inquiryFailureOr(fun { "none" }) }
    pub reentrantQuery {
        poll = fun {
            polls = "once";
            poll = fun { polls = "repeated"; recovery.notCommitted };
            reenter()
        };
        a.inquiry.check.visit(names)
    }
    pub failedQuery {
        poll = fun { exceptions.tryCatch(fun { ? }, 1) };
        a.inquiry.check.visit(names)
    }
    pub unknown {
        poll = fun { recovery.unknown };
        a.inquiry.check.visit(names)
    }
    pub settle {
        poll = fun { recovery.committed("receipt") };
        a.inquiry.check.visit(names)
    }
    pub receipt { a.receiptOr(fun { "none" }) }
    pub reconsider { oldChoice.withhold.visit(names) }

    // A second assessment is independent, even when A's choice is retained.
    b = recovery.open({}, fun(key) { recovery.committed("languageFailure") },
        fun(key) { polls = "unexpected"; recovery.notCommitted });
    pub other { b.view.status.visit(names) }
    pub accept { b.choice.authorize; b.work.proceed.visit(names) }
    pub otherCheck { b.inquiry.check.visit(names) }
    pub otherReceipt { b.receiptOr(fun { "none" }) }
    pub otherFailure { b.writeFailureOr(fun { "none" }) }

    // A valid lexical return leaves a pending operation open to later inquiry.
    var active = {};
    pub exitWrite {
        active = recovery.open({}, fun(key) { ^ "left write" },
            fun(key) { recovery.notCommitted });
        active.choice.authorize;
        active.work.proceed;
        ?
    }
    pub exitQuery {
        poll = fun { ^ "left inquiry" };
        a.inquiry.check;
        ?
    }
    pub activeStatus { active.view.status.visit(names) }
    pub activeCheck { active.inquiry.check.visit(names) }

    // A malformed reply and a retained callback cannot install a receipt.
    var saved = fun(value) { ? };
    pub malformed {
        poll = fun { {} };
        a.inquiry.check.visit(names)
    }
    pub silent {
        poll = fun {
            { pub match(yes, no, unsure) { saved = yes; recovery.committed("forged") } }
        };
        a.inquiry.check.visit(names)
    }
    pub late { saved("late") }

    pub viewCannotAct { a.view.proceed }
    pub workerCannotDecide { a.work.authorize }
    pub decisionCannotInquire { a.choice.check }
    pub inquiryCannotAct { a.inquiry.proceed }
    pub viewCannotReadReceipt { a.view.receiptOr(fun { ? }) }
}
