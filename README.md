# ER AutoChess Fan made

This repository now contains the ER AutoChess Fan made Windows desktop client source.

- Full C# / WebView2 source and Korean instructions: [ERAutoChessFanMade_Source.zip](ERAutoChessFanMade_Source.zip)
- Windows x64 build: GitHub Actions workflow **Build and self-sign ER AutoChess Fan made**
- Trigger: push to `main` or manually run from the **Actions** tab.
- Artifact: `ER-AutoChess-Fan-made-win-x64`

Each workflow run creates a temporary RSA-3072 self-signed Authenticode certificate, signs the EXE with SHA-256, verifies the signature, uploads the public CER and trust helper, then removes the private key and PFX from the disposable runner.

**Important:** a self-signed certificate is not globally trusted. On another PC, only install the matching CER after verifying that the EXE and CER came from the expected successful workflow run. This does not guarantee that Microsoft Defender SmartScreen warnings disappear.

Microsoft Edge WebView2 Runtime is required on the target Windows PC.
