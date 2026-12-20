// Keep paste permission tied to the user's native paste gesture. Embedded
// pages may not have permission to read or write the system clipboard.
window.koRoomCode = {
    onPaste: null,
    async copy(code, report) {
        try {
            await navigator.clipboard.writeText(code);
        } catch {
            report(false);
            const dialog = document.createElement("dialog");
            const field = document.createElement("input");
            field.readOnly = true;
            field.value = code;
            const close = document.createElement("button");
            close.textContent = "Done";
            close.onclick = () => dialog.close();
            dialog.onclose = () => dialog.remove();
            dialog.append("Copy this room code with Ctrl+C or Cmd+C ", field, close);
            document.body.append(dialog);
            dialog.showModal();
            field.select();
            return;
        }
        report(true);
    }
};

window.addEventListener("keydown", event => {
    if (!window.koRoomCode.onPaste) return;
    if (((event.ctrlKey || event.metaKey) && event.code === "KeyV") ||
        (event.shiftKey && event.key === "Insert")) {
        // Let the browser dispatch paste before Godot can consume the shortcut.
        event.stopImmediatePropagation();
    }
}, true);

window.addEventListener("paste", event => {
    const paste = window.koRoomCode.onPaste;
    if (!paste || !event.clipboardData) return;
    event.preventDefault();
    event.stopImmediatePropagation();
    paste(event.clipboardData.getData("text/plain"));
}, true);
