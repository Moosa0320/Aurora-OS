# Aurora Navy 1.2 for Polaris

This update gives the installed Polaris LXQt desktop a rounded navy taskbar, cyan active indicator, four quick launches, 14 shortcuts, Security Lab, animated pets and a local AI assistant. It changes the signed-in user's desktop theme, panel, wallpaper, XFWM sync settings and autostart. The original Aurora shell remains available in the application menu.

## Installation

For a new VM start with the [Polaris installer](https://github.com/Moosa0320/Aurora-OS/releases/tag/v1.0.0). In an installed x86-64 Polaris guest, open the LXQt terminal in the folder containing both release downloads. Run these commands as the desktop user.

```bash
sha256sum -c Aurora-Navy-1.2.tar.gz.sha256 &&
tar -xzf Aurora-Navy-1.2.tar.gz &&
cd Aurora-Navy &&
bash install.sh
```

Sign out and back in. Use the desktop icons to open apps directly. Right-click the pet for movement, sleep and character controls. The installer prints the path to a backup of the previous configuration. To return to the previous panel, restore panel.conf and lxqt.conf from that folder to ~/.config/lxqt before signing in again.

## Aurora AI

Existing model installations are reused. For first use run `bash model.sh` from the extracted Aurora-Navy folder with internet access. The script checks the SHA-256 of the 491 MB Qwen2.5 0.5B Instruct Q4_K_M model. For offline installation pass the absolute path of a downloaded GGUF as the first argument. The bundled inference binary requires AVX2. Each question runs locally in a new context. The Security Lab tutor has separate built-in questions and optional Ollama support.

[Model and license](https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF) · [llama.cpp b5046](https://github.com/ggml-org/llama.cpp/tree/b5046)

The runtime uses llama.cpp's simple example with the supplied infer.cpp, a single inference thread, prompt input on stdin and output restricted to generated text. To rebuild, replace examples/simple/simple.cpp in b5046 with infer.cpp. Configure CMake with GGML_NATIVE, GGML_OPENMP, BUILD_SHARED_LIBS and LLAMA_CURL disabled. Build llama-simple and copy it as infer beside the Qt desktop binary named aurora.

## Display testing

The panel uses a gradient and rounded border. XFWM uses vblank off and disables overlay unredirection. Host disk retries and guest stalls were observed during testing. The cause of intermittent flicker remains unconfirmed.
