// Two providers can run the same model. The budget permits one booking.
class Simulation[files, importModule, guardMirror, ensureMirror] {
    exceptions = importModule(files.resolve("native-exceptions/Exceptions.vh"), guardMirror, ensureMirror);
    recovery = importModule(files.resolve("native-recovery/Recovery.vh"), exceptions);

    model = { pub revision { "pump B" } };
    firstRequest = { pub input = model; };
    secondRequest = { pub input = model; };
    var answer = recovery.unknown;
    primary = recovery.open(firstRequest,
        fun(job) { recovery.unknown },
        fun(job) { answer });

    booking = { pub provider { "standby" } };
    standby = recovery.open(secondRequest,
        fun(job) { recovery.committed(booking) },
        fun(job) { recovery.unknown });

    // The integrator alone holds the backup choice. The worker may ask
    // to proceed at any time, including before a choice has been made.
    policy = {
        pub waiting { "submit first" }
        pub pending { "wait for evidence" }
        pub committed { "primary booked" }
        pub notCommitted { standby.choice.authorize; "standby authorized" }
    };
    pub decideBackup { primary.view.status.visit(policy) }
    pub runBackup {
        standby.work.proceed.visit({
            pub waiting { "no mandate" }
            pub committed { "standby booked" }
            pub pending { "check standby" }
        })
    }

    // A normal submission reply leaves the booking undecided.
    pub submit {
        primary.choice.authorize;
        primary.work.proceed;
        primary.writeFailureOr(fun { "normal reply" })
    }
    pub inquire {
        primary.inquiry.check;
        primary.receiptOr(fun { "no booking receipt" })
    }

    // Choose one authoritative response per run. Learning the answer still
    // requires an inquiry. A booking leaves the simulation report outstanding.
    pub declined { answer = recovery.notCommitted; "primary declined" }
    pub accepted { answer = recovery.committed("primary receipt"); "primary accepted" }
    pub bookedBy { standby.receiptOr(fun { ^ "no standby receipt" }).provider }
}
