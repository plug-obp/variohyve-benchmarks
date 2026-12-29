class Build[packages] {
    writer = packages;

    pub build {
        writer.module("Station.vh")
            .callback("board", "show", 1)
            .java("station");
        writer.finish
    }
}
