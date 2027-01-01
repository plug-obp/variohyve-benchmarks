// Supply this object as the guard in Exceptions.vh. Only this adapter
// needs the VM grant. A handler receives authority over one failure.
class Diagnostics[diagnosticMirror] {
    mirror = diagnosticMirror;

    pub run(body, failed) {
        mirror.run(body, fun(token) { failed(Report(token)) })
    }

    // Build an ordinary one-argument handler. The final unmatched branch
    // propagates the actual failure, without executing the body again.
    pub on(reason, handler) {
        on(reason, handler, fun(report) { report.rethrow })
    }
    pub on(reason, handler, otherwise) {
        fun(report) { report.whenReason(reason, handler, otherwise) }
    }

    class Report[evidence] {
        token = evidence;
        pub kind { mirror.kind(token) }
        pub reason { mirror.reason(token) }
        pub selector { mirror.selector(token) }
        pub arity { mirror.arity(token) }
        pub rethrow { mirror.rethrow(token) }
        pub whenReason(expected, yes, no) {
            mirror.selectReason(token, expected, yes, no).apply(self)
        }
        pub causeOr(absent) {
            mirror.selectCause(token, fun { Report(mirror.cause(token)) }, absent).apply
        }
        pub causesTruncated { mirror.causesTruncated(token) }
        pub frameCount { mirror.frameCount(token) }
        pub frameRole(index) { mirror.frameRole(token, index) }
        pub frameLabel(index) { mirror.frameLabel(token, index) }
        pub truncated { mirror.truncated(token) }
    }
}
