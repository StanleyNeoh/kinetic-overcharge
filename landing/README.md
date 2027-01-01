# Kinetic Overcharge V2 website

Run these commands from the repository root with Node.js 22.12 or newer.

```sh
npm --prefix landing ci
npm --prefix landing run dev
```

Build with `npm --prefix landing run build`. The contents of `landing/dist/` work on a static host, including in a subdirectory. The browser refreshes the V2 release and tag history from GitHub.

For [Coolify](../v2/docs/landing.md#deploy-on-coolify), use the repository root as the build context, [the landing Dockerfile](Dockerfile) and port `8080`. The build reads artwork outside this directory.

See [website maintenance](../v2/docs/landing.md) for browser tests, release discovery, deployment and gameplay capture.
