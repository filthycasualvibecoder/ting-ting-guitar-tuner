/// The current tuning status of the detected pitch.
enum TuneStatus {
  flat,    // too low  → yellow
  sharp,   // too high → red
  inTune,  // perfect  → green
  idle,    // no input → gray
}
