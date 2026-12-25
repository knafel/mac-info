# Hardening of `llama.cpp` inference engine & models deployment

### Step A: Create a Dedicated Service Account
Run the engine under an unprivileged macOS user so it cannot read your personal
files, Keychain, or SSH keys. 
1. Open `System Settings > Users & Groups` and create a Standard (non-
admin) user named `llm-runner`.
2. Grant `llm-runner` read-only permissions ( chmod 555 / 444 ) to
`/Users/Shared/models`, e.g., using `Finder > Get Info > Sharing & Permissions` or 
   ```bash
   sudo mkdir -p /Users/Shared/models
   sudo chown -R root:wheel /Users/Shared/models
   sudo chmod +a "llm-runner allow read" /Users/Shared/models
   ```
3. Verify the user access, e.g.: 
   ```bash
   sudo su - llm-runner -c 'test -r /Users/Shared/models && echo R; test -w /Users/Shared/models && echo W; test -x /Users/Shared/models && echo X'
   ```

### Step B: Separate Model Staging from Inference
1. Download a model to `/Users/Shared/models`, e.g.:
   ```bash
   git clone git@hf.co:mlx-community/Muse-Glimmer-1.5-30B-MLX-4bit`
   ```
2. Verify checksums: *If downloaded using `hf`*, verify SHA-256 hashes of the model weights.

### Step C: Create the Service User & Network Firewall ( pf )
1. Fetch `llm-runner` UID:
```bash
id -u llm-runner
```
2. Block all outbound traffic for `llm-runner` (assuming UID 502 ; replace if
different) by adding this line to `/etc/pf.conf` :
```text
block drop out quick proto { tcp udp } all user 502
```
Apply immediately:
```bash
sudo pfctl -ef /etc/pf.conf
```

### Step D: Apply Seatbelt ( sandbox-exec ) Profile
Wrap the inference binary in a custom macOS sandbox profile ( `llama-sandbox.sb` )
that denies all file and network operations by default, allowing only Metal GPU
access, model reads, and local socket binding.
Create `/Users/Shared/models/llama-sandbox.sb`. 

#### scheme

```text
(version 1)
(deny default)
(import "system.sb")
;; Execution, sysctl, and Apple M5 Metal / GPU access
(allow process-exec*)
(allow process-fork)
(allow sysctl-read)
(allow mach-lookup)
(allow iokit-open)

;; Read-only access to OS, Homebrew, and pre-packed model directory
(allow file-read*
  (subpath "/opt/homebrew")
  (subpath "/Users/Shared/models")
  (subpath "/System")
  (subpath "/usr/lib")
  (subpath "/usr/share")
  (subpath "/Library/Preferences")
  (subpath "/private/var/db/timezone")
  (literal "/dev/urandom")
  (literal "/dev/random")
  (literal "/dev/null")
)

;; Allow read/write to Metal shader cache in /private/var/folders
(allow file-read* file-write*
  (subpath "/private/var/folders")
  (subpath "/tmp"))

;; Allow read-only access ONLY to the llama.cpp binary and your specific model directory
(allow file-read*
  (subpath (param "LLAMA_BIN_DIR"))
  (subpath (param "MODEL_DIR")))

;; Restrict networking strictly to localhost TCP (blocks all outbound internet)
(allow network-bind (local ip "localhost:*"))
(allow network-inbound (local ip "localhost:*"))
(deny network-outbound)

;; Loopback API server only; deny all outbound connections
(allow network-bind (local ip "localhost:8000"))
(deny network-outbound)
```

### Step E: Launch the Sandboxed Server 
This step assumes use of *llama.cpp* inference engine installed by Homebrew from the terminal CLI. 


```bash
openssl rand -hex 32 > ~/.secrets/.llama-local-api-key
```

```bash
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
```

#### Running vision through llama.cpp

Download one projector from the same repository. Restart the server with these flags added to the command:
`--mmproj mmproj-Muse-Glimmer-1.5-30B-INT4.gguf --image-max-tokens 4096`

### Step F: Secure the Zed Agent Boundary

Isolating llama.cpp protects your host from the inference engine, while Zed's internal agent still executes tools and edits files on your machine. Apply these safeguards on the Zed side:
• Configure llama.cpp in Zed's settings.json. Point Zed to the authenticated local server and explicitly enable tool support:json
{
  "language_models": {
    "llama.cpp": {
      "api_url": "http://127.0.0.1:8080",
      "auto_discover": false,
      "available_models": [
        {
          "name": "Muse-Glimmer-1.5-30B-Q4_K.gguf",
          "display_name": "Muse Glimmer 1.5 30B (Sandboxed)",
          "max_tokens": 65536,
          "supports_tools": true,
          "supports_thinking": true,
          "supports_images": false
        }
      ]
    }
  }, 
  "agent": {
    "sandbox": {
      "allow_unsandboxed": false,
      "allow_fs_write_all": false,
      "allow_all_hosts": false,
      "network_hosts": [],
      "write_paths": []
    }
  }
}
