class Welcome[loadAlien, provider] {
    labels = loadAlien(provider);

    pub greet(name) {
        labels.label(name)
    }
}
