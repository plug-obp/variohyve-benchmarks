class Board[load] {
    screen = {
        var line = "Platform 3";
        pub show(text) { line = text; 0 }
        pub read { line }
    };
    station = load("station").apply(screen);

    pub announce(platform) {
        station.change(platform);
        screen.read
    }
}
