// A mandatory crossing rejection goes directly to the importer.
class Callback[exceptions, exit, cleanup] {
    result = exceptions.tryCatchFinally(exit, fun(problem) { "suppressed" }, cleanup);
}
