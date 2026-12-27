export LLAMACPP_API_KEY="$(<~/.secrets/.llama-local-api-key)" && sudo -u llm-runner \
sandbox-exec -f /Users/Shared/models/llama-sandbox.sb \
  -D "LLAMA_BIN_DIR=/opt/homebrew/bin" \
  -D "MODEL_DIR=/Users/Shared/models/Muse-Glimmer-1.5-30B-GGUF-INT4-Q4_K" \
  /opt/homebrew/bin/llama-server \
  -m "/Users/Shared/models/Muse-Glimmer-1.5-30B-GGUF-INT4-Q4_K/Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf" \
  -md /Users/Shared/models/Muse-Glimmer-1.5-30B-GGUF-INT4-Q4_K/dflash-Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf \
  --spec-type draft-dflash2 \
  --spec-draft-n-max 15 \
  --host 127.0.0.1 \
  --port 8080 \
  --api-key "$LLAMACPP_API_KEY" \
  -c 65536 \
  -ctk q8_0 -ctv q8_0 \
  -ngl 999 -ngld 999 -fa on --jinja \
  --reasoning-effort medium \
  --temp 1.0 --top-p 0.95 --top-k 64
