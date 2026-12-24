// Embedded by the Web export. Godot supplies callbacks only while the UI needs them.
(() => {
  const room = window.koRoomCode = {
    onPaste: null,
    async copy(code, done) {
      try {
        await navigator.clipboard.writeText(code);
      } catch {
        done(false);
        return;
      }
      done(true);
    }
  };
  window.addEventListener("paste", event => {
    if (!room.onPaste || !event.clipboardData) return;
    event.preventDefault();
    room.onPaste(event.clipboardData.getData("text/plain"));
  }, true);

  let playing = false;
  let report;
  const canvas = () => document.getElementById("canvas");
  const locked = () => document.pointerLockElement === canvas();
  function sync() {
    if (!playing && locked()) document.exitPointerLock();
    report?.(playing && !locked());
  }
  async function capture() {
    try {
      await canvas().requestPointerLock();
    } catch {
      sync();
    }
  }
  window.koPointer = {
    setCapture(active, callback) {
      playing = active;
      report = callback;
      sync();
      if (playing && !locked()) capture();
    }
  };
  document.addEventListener("pointerlockchange", sync);
  // A menu transition can outlive the browser's user gesture. Retry on the
  // next click without firing the pilot's weapon.
  window.addEventListener("mousedown", event => {
    if (!playing || locked() || event.target !== canvas()) return;
    event.stopImmediatePropagation();
    capture();
  }, true);
})();
