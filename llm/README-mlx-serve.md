# Hardening of `MLX-Serve` inference engine & models deployment

**Dropped due to settings difficulty of MLX-Server of specific local user**

### Step A: Create a Dedicated Service Account
Run the engine under an unprivileged macOS user so it cannot read your personal
files, Keychain, or SSH keys. 
1. Open `System Settings > Users & Groups` and create a Standard (non-
admin) user named `llm-runner`.
2. Grant `llm-runner` read-only permissions ( chmod 555 / 444 ) to
`/Users/Shared/models`, e.g., using `Finder > Get Info > Sharing & Permissions` or 
   ```bash
   # 1. Create a dedicated runtime directory for llm-runner's logs & KV/prefix caches
   sudo mkdir -p /Users/Shared/models/mlx-serve-state
   sudo chown -R llm-runner:staff /Users/Shared/models/mlx-serve-state
   sudo chmod 750 /Users/Shared/models/mlx-serve-state
   
   # 2. Ensure /Users/Shared/models is readable by llm-runner (owned by your admin user)
   sudo mkdir -p /Users/Shared/models
   sudo chmod -R a+rX /Users/Shared/models
   sudo chown -R root:wheel /Users/Shared/models
   
    # 3. Grant inheritable read & directory traversal ACLs to llm-runner on shared models
    sudo chmod -R +a "llm-runner allow read,execute,file_inherit,directory_inherit" /Users/Shared/models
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
Define the Seatbelt Profile (`/Users/Shared/models/mlx-serve-sandbox.sb`)
Save this profile to `/Users/Shared/models/mlx-serve-sandbox.sb`. It isolates MLX-serve.app to M5 Metal GPU inference, read-only access to the app bundle and /Users/Shared/models, and localhost-only networking.

#### scheme
 ```text 
(version 1)
(deny default)

;; 1. Base macOS system rules (dyld, /usr/lib, basic sysctls)
(import "/System/Library/Sandbox/Profiles/system.sb")

;; 2. Process execution & dynamic memory (required by Zig/Swift runtime & Metal JIT)
(allow process-exec)
(allow process-fork)
(allow signal (target self))
(allow process-info* (target self))
(allow mach-priv-task-port)
(allow sysctl-read)

;; 3. Apple Silicon (M5) Metal GPU & Neural Accelerator Access
(allow iokit-open
  (iokit-user-client-class "AGXDeviceUserClient")
  (iokit-user-client-class "IOSurfaceSendRight")
  (iokit-registry-entry-class "IOSurfaceRootUserClient")
  (iokit-registry-entry-class "RootDomainUserClient")
  (iokit-registry-entry-class "AppleKeyStoreUserClient"))

(allow mach-lookup
  (global-name "com.apple.Metal.CompilerService")
  (global-name "com.apple.cvmsServ")
  (global-name "com.apple.system.opendirectoryd.libinfo")
  (global-name "com.apple.SecurityServer"))

;; 4. Read-only access to the /Applications bundle, system libraries, and shared models
(allow file-read* file-map-executable
  (subpath "/Applications/MLX-Serve.app")
  (subpath "/Users/Shared/models")
  (subpath "/usr")
  (subpath "/bin")
  (subpath "/sbin")
  (subpath "/Library")
  (subpath "/System")
  (subpath "/private/var/db/timezone")
  (literal "/dev/urandom")
  (literal "/dev/random")
  (literal "/dev/null"))

;; 5. Read/Write access strictly to llm-runner's state folder and temp directories
(allow file-read* file-write*
  (subpath "/Users/Shared/models/mlx-serve-state")
  (subpath (param "TMPDIR"))
  (subpath "/private/tmp")
  (subpath "/private/var/folders"))

;; 6. Localhost-only networking (blocks all outbound internet & LAN access)
(allow network-bind (local ip "localhost:*"))
(allow network-inbound (local ip "localhost:*"))
(allow network-outbound (remote ip "localhost:*"))
(allow system-socket)
```

3. Launch the /Applications Binary as llm-runner

Run the executable inside /Applications/MLX-serve.app/Contents/MacOS/ in headless serve mode under llm-runner:
```bash
sudo -u llm-runner HOME=/Users/Shared/models/mlx-serve-state \
  sandbox-exec -f /Users/Shared/models/mlx-serve-sandbox.sb \
  -D TMPDIR="$(sudo -u llm-runner getconf DARWIN_USER_TEMP_DIR)" \
  /Applications/MLX-Serve.app/Contents/MacOS/mlx-serve serve \
    --host 127.0.0.1 \
    --port 11234 \
    --model-dir /Users/Shared/models \
    --ctx-size 65536 \
    --log-file /Users/Shared/models/mlx-serve-state/mlx-serve.log
```

### Step F: Secure the Zed Agent Boundary

Connect Zed's Agent Panel to your sandboxed 127.0.0.1:11234 endpoint:

1. Confirm the exact model ID served by mlx-serve:bash
```bash
curl -s http://127.0.0
```

2. Add the provider to Zed's settings.json 
```json
{
  "language_models": {
    "openai_compatible": {
      "mlx-serve": {
        "api_url": "http://127.0.0",
        "available_models": [
          {
            "name": "qwen3.6-27b-4bit",
            "display_name": "Qwen 3.6 27B (M5 Sandboxed)",
            "max_tokens": 32768,
            "max_output_tokens": 8192,
            "capabilities": {
              "tools": true,
              "images": false,
              "parallel_tool_calls": false,
              "prompt_cache_key": false,
              "chat_completions": true,
              "interleaved_reasoning": false,
              "max_tokens_parameter": false
            }
          }
        ]
      }
    }
  },
  "agent": {
    "default_model": {
      "provider": "mlx-serve",
      "model": "qwen3.6-27b-4bit"
    }
  }
}
```
