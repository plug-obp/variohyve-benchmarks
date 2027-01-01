class Pump[document] {
    stationName = document.get("station").text;
    pumps = document.get("pumps");
    pub station { stationName }
    pub validate { pumps.at(0).get("capacity").integer }
}
