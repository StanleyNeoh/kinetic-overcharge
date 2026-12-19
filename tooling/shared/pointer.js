// A remote match can begin without a user gesture. Keep the first click
// for capture in that case, and after Escape or switching browser tabs.
(() => {
    const canvas = () => document.getElementById("canvas");
    const locked = () => !!document.pointerLockElement && document.pointerLockElement === canvas();
    let wanted = false;
    let report;
    let consumeRelease = false;

    function update() {
        if (!wanted && locked()) document.exitPointerLock();
        if (report) report(wanted && !locked());
    }

    function capture() {
        canvas().focus();
        // Older browsers return void and only dispatch pointerlockerror.
        const request = canvas().requestPointerLock?.();
        if (request) request.catch(update);
    }

    window.koPointer = {
        setCapture(active, callback) {
            wanted = active;
            report = callback;
            update();
            if (wanted && !locked() && navigator.userActivation?.isActive) capture();
        }
    };
    document.addEventListener("pointerlockchange", update);
    document.addEventListener("pointerlockerror", update);
    window.addEventListener("blur", () => {
        consumeRelease = false;
        if (locked()) document.exitPointerLock();
    });
    window.addEventListener("mousedown", event => {
        if (!wanted || locked() || event.target !== canvas()) return;
        event.stopImmediatePropagation();
        event.preventDefault();
        if (event.button === 0) {
            consumeRelease = true;
            capture();
        }
    }, true);
    window.addEventListener("mouseup", event => {
        if (event.button !== 0 || !consumeRelease) return;
        consumeRelease = false;
        event.stopImmediatePropagation();
    }, true);
})();
