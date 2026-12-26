# Eye on U 👁️

**Eye on U** is a small educational demo for understanding browser camera-permission prompts. It is designed for demonstrations on your own device or in an explicitly authorized lab.

The camera preview starts only after the visitor presses **Start camera** and grants permission. The stream stays in the browser: this project does not take snapshots, record video, upload media, or save camera data. The visitor can stop the camera at any time.

## Run locally

Requires Python 3. From the project directory:

```bash
sh start.sh
```

Then open <http://127.0.0.1:8080> in your browser. You can also run `python3 -m http.server 8080 --bind 127.0.0.1` directly.

Camera access is limited to secure contexts such as `localhost` or HTTPS. This project intentionally does not create a public tunnel or expose the demo to the internet.

## What the demo shows

1. `index.html` explains the permission request and links to the demo.
2. `camera.html` requests camera access only after a clear user action, displays a live preview, and stops all camera tracks when requested or when leaving the page.

## Safety

Use only with informed participants on devices and environments you are authorized to test. Permission must be voluntary and revocable. This is an awareness demo, not a monitoring tool.

## Creator

**ishan58775**
