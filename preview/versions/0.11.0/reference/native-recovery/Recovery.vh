// One live owner per operation. Give each collaborator just its facet.
class Recovery[exceptions] {
    protect = exceptions;

    // Both adapters answer with one of these three kinds of evidence.
    pub committed(receipt) {
        { pub match(yes, no, unsure) { yes(receipt) } }
    }
    pub notCommitted = { pub match(yes, no, unsure) { no() } };
    pub unknown = { pub match(yes, no, unsure) { unsure() } };

    // Status can be shared without the receipt, diagnostic or operation key.
    waiting = { pub visit(v) { v.waiting } };
    authorized = { pub visit(v) { v.authorized } };
    withheld = { pub visit(v) { v.withheld } };
    pending = { pub visit(v) { v.pending } };
    confirmed = { pub visit(v) { v.committed } };
    excluded = { pub visit(v) { v.notCommitted } };

    pub open(operation, perform, lookup) { Case(operation, perform, lookup) }

    class Case[operation, perform, lookup] {
        key = operation;
        write = perform;
        inspect = lookup;
        var current = waiting;
        idle = fun { current };
        var workNow = idle;
        var checkNow = idle;
        var afterCall = fun { inquire() };

        var decide = fun(decision, action) {
            decide = fun(ignored, unused) { decision };
            current = decision;
            workNow = action;
            decision
        };
        pub choice = {
            pub authorize { decide(authorized, fun { issue() }) }
            pub withhold { decide(withheld, idle) }
        };
        pub work = { pub proceed { workNow() } };
        pub inquiry = { pub check { checkNow() } };
        pub view = { pub status { current } };

        // Only the owner sees the evidence. Keep the two failure sites distinct.
        missing = fun(absent) { absent() };
        var receipt = missing;
        var writeFailure = missing;
        var inquiryFailure = missing;
        pub receiptOr(absent) { receipt(absent) }
        pub writeFailureOr(absent) { writeFailure(absent) }
        pub inquiryFailureOr(absent) { inquiryFailure(absent) }

        issue() {
            observe(write, fun(label) { writeFailure = fun(absent) { label } })
        }
        inquire() {
            observe(inspect, fun(label) { inquiryFailure = fun(absent) { label } })
        }
        observe(request, failed) {
            current = pending;
            workNow = idle;
            checkNow = idle;
            protect.tryCatchFinally(
                fun {
                    let update = interpret(request(key));
                    update()
                },
                failed,
                fun { checkNow = afterCall });
            current
        }

        // Only local code may update the case. A retained matcher callback
        // loses its return home, and a reply that selects nothing stays pending.
        interpret(reply) {
            reply.match(
                fun(value) { ^ fun { receipt = fun(absent) { value }; finish(confirmed) } },
                fun { ^ fun { finish(excluded) } },
                fun { ^ idle });
            idle
        }
        finish(result) {
            afterCall = idle;
            current = result
        }
    }
}
