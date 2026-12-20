async function readGameAsset(file) {
    const element = document.getElementById(file);
    if (!element) throw new Error('Missing embedded game file ' + file);
    const bytes = Uint8Array.fromBase64
        ? Uint8Array.fromBase64(element.textContent)
        : Uint8Array.from(atob(element.textContent), c => c.charCodeAt(0));
    const type = file.endsWith('.wasm') ? 'application/wasm' : 'application/octet-stream';
    return new Response(bytes, { headers: { 'Content-Type': type } });
}
