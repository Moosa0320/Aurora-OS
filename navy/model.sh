#!/bin/bash
set -eu
folder="$HOME/.local/share/aurora-lx"
mkdir -p "$folder"
cd "$folder"
url=https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/qwen2.5-0.5b-instruct-q4_k_m.gguf
if [ "$#" -gt 0 ]; then
    cp "$1" model.partial
else
    python3 -c 'import sys,urllib.request; urllib.request.urlretrieve(sys.argv[1],"model.partial")' "$url"
fi
echo "74a4da8c9fdbcd15bd1f6d01d621410d31c6fc00986f5eb687824e7b93d7a9db  model.partial" | sha256sum -c -
mv model.partial model.gguf
