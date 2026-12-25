# Hardening of Splash inference engine & models deployment

**UNFORTUNATELY PERMISSION PROBLEMS**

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
Wrap the inference binary in a custom macOS sandbox profile ( `inference.sb` )
that denies all file and network operations by default, allowing only Metal GPU
access, model reads, and local socket binding.
Create `/Users/Shared/models/inference.sb`. Because `Splash` packages
memory-map fixed-layout weights directly from disk ( mmap ) and use Metal 4
kernels, the profile grants read-only access to the package and Homebrew,
scratch access only to `/var/tmp/inference-cache`, and localhost port 8000
binding: 
#### scheme

```text
(version 1)
(deny default)
(import "system.sb")
;; Execution, sysctl, and Apple M5 Metal / GPU access
(allow process-exec)
(allow process-fork)
(allow sysctl-read)
(allow mach-lookup)
(allow iokit-open)

;; Read-only access to OS, Homebrew Splash, and pre-packed model directory
(allow file-read*
  (subpath "/usr")
  (subpath "/System")
  (subpath "/Library")
  (subpath "/opt/homebrew")
  (subpath "/Users/Shared/models"))

;; Isolated scratch directory for runtime/Metal cache
(allow file-read* file-write*
  (subpath "/var/tmp/inference-cache"))

;; Loopback API server only; deny all outbound connections
(allow network-bind (local ip "localhost:8000"))
(deny network-outbound)
```

Lock the profile permissions and create the cache folder:
```bash
sudo chown root:wheel /Users/Shared/models/inference.sb
sudo chmod 444 /Users/Shared/models/inference.sb
sudo mkdir -p /var/tmp/inference-cache && sudo chown llm-runner /var/tmp/inference-cache
```

### Step E: Start 
This step assumes use of *Splash* inference engine from the terminal CLI. 

```bash
sudo -u llm-runner \
  TMPDIR=/var/tmp/inference-cache \
  SPLASH_API_KEY="5a2c431294f443f08a8de6ac20277695cc14251f268b1440b07acca5d2151743" \
  sandbox-exec -f /Users/Shared/models/inference.sb \
  /opt/homebrew/bin/splash serve \
    --model meta-models/Muse-Glimmer-1.5-30B-GGUF \
    --model-dir /Users/Shared/models/Muse-Glimmer-1.5-30B-GGUF-INT4-Q4_K \
    --draft-model /Users/Shared/models/Muse-Glimmer-1.5-30B-GGUF-INT4-Q4_K/dflash-Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf
```

### Step F: Auto-Start Splash via launchd (32 GB M5 Tuned)
This step assumes use of *Splash* inference engine as daemon.

Generate a strong local API key (e.g., `openssl rand -hex 32` ) and save
`/Library/LaunchDaemons/com.local.splash.plist`.
For a 32 GB M5 Mac, explicitly cap memory ( --max-memory 24G ) and context (-
) so Zed, macOS, and compilation tasks never trigger swap
65536 thrashing:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.local.splash</string>
    <key>UserName</key>
    <string>llm-runner</string>
    <key>EnvironmentVariables</key>
    <dict>
        <key>TMPDIR</key>
        <string>/var/tmp/inference-cache</string>
        <key>SPLASH_API_KEY</key>
        <string>5a2c431294f443f08a8de6ac20277695cc14251f268b1440b07acca5d2151743</string>
    </dict>
    <key>ProgramArguments</key>
    <array>
        <string>/usr/bin/sandbox-exec</string>
        <string>-f</string>
        <string>/Users/Shared/models/inference.sb</string>
        <string>/opt/homebrew/bin/splash</string>
        <string>serve</string>
        <string>--offline</string>
        <string>--host</string>
        <string>127.0.0.1</string>
        <string>--port</string>
        <string>8000</string>
        <string>--model</string>
        <!-- <string>mlx-community/Muse-Glimmer-1.5-30B-MLX-4bit</string> -->
        <string>meta-models/Muse-Glimmer-1.5-30B-GGUF</string>
        <string>--model-dir</string>
        <string>/Users/Shared/models/Muse-Glimmer-1.5-30B-GGUF-INT4-Q4_K</string>
        <string>--draft-model</string>
        <string>/Users/Shared/models/Muse-Glimmer-1.5-30B-GGUF-INT4-Q4_K/dflash-Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf</string>
        <string>--max-memory</string>
        <string>24G</string>
        <string>--max-context</string>
        <string>65536</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/var/tmp/inference-cache/splash.out.log</string>
    <key>StandardErrorPath</key>
    <string>/var/tmp/inference-cache/splash.err.log</string>
</dict>
</plist>
```
