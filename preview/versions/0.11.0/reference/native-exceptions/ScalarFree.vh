class ScalarFree[guardMirror, ensureMirror] {
    guard = guardMirror;
    ensure = ensureMirror;
    pub token = {};
    pub success { guard.run(fun { token }, fun(problem) { ? }) }
    pub recover { guard.run(fun { ? }, fun(problem) { token }) }
    var seen = {};
    pub cleaned { seen }
    pub escape {
        ensure.run(fun { ^ token }, fun { seen = token });
        ?
    }
}
