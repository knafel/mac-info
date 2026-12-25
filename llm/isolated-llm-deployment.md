----

How to isolate an inference engine on a mac m5 to ensure secure operations?
----

Isolating an inference engine on an Apple M5 Mac requires balancing strict containment with direct hardware access, because standard Linux containers and VMs cannot natively pass through Apple’s GPU Neural Accelerators or unified memory without losing Metal acceleration. [1] (/goto?url=CAESegHEIkXXM9yMHoK_k5VOBk1BZDHm9CG44ujU-c14lQaRV9uPYuGkJ1rEZJVIgAEDJ5CnpWLtBJmUfV4sc1NF16yj2f_5uKNEUWU-uXur9lfkFrOm8H636bZUWX5ETxhKNKPYROnB56oxHoh5Ae6pirLwCz3u1rb136YQ), [2] (/goto?url=CAESfwHEIkXXGAkRRM2w2K6qXZAqLS8D2MnDfOL7sKgjLi2PPRRCVoAPoU4G1_FZ1kSd9uSlOtJ7iDW0fCS0hAvKh-wMyWYY_j_9u-AwV1khvlP8sRWafXU4BerE1C3FGE2SnkGELSqEVPfr081Au09z6imlMgEMN5jvJJWjEkdeNek), [3] (/goto?url=CAESfAHEIkXXEiePH3VWCqbzdTXOeiOVLI3KGcRasROTyChxMBmCxX1y7D-9F3JsiRNL1y57xsKCdurU9VenRf8jUFei_uLG_dW1iLbjTcjKlRs1zaByIGf6qfiTSt38MjvNBXnsesaNJ0CHEigbzBrm1Vx-wVQI44YhiFFzAIs)
For the strongest security without sacrificing M5 speed, run the inference engine natively under a dedicated low-privilege macOS user with a sandbox-exec profile, and isolate any tool-calling agents in a separate VM or container. [1] (/goto?url=CAESfwHEIkXXGAkRRM2w2K6qXZAqLS8D2MnDfOL7sKgjLi2PPRRCVoAPoU4G1_FZ1kSd9uSlOtJ7iDW0fCS0hAvKh-wMyWYY_j_9u-AwV1khvlP8sRWafXU4BerE1C3FGE2SnkGELSqEVPfr081Au09z6imlMgEMN5jvJJWjEkdeNek), [2] (/goto?url=CAESXgHEIkXXX1OtiKrR2JP50qtTwuHx0jt_V08fd_dEK7vbUeRPL20tYpUKUC9KGHaxJFtD2JizjUSRSFIfg-QpIqxK8KGeDAz3WXjsVPbHLgwPb5hgHJk2ML_BqE64FaM), [3] (/goto?url=CAESdQHEIkXXPoAqNtGQNTSbiHe3024U9DgC84s2yckyyPWHP_Ya0rT4jHAWOmEfjfSzcin_aBEJp5z59miZqlyR9yEWE-uTnUA4Cnp7Bdmqs-X_khf51iuhDm5Sz1Wbus0ZrN0-KJs4hcK3YjDHG_lg6ArkBdHXvw)

1. Choose Your Isolation Architecture

Depending on whether you prioritize raw Metal/MLX throughput or strict hypervisor boundaries, choose between two primary setups:

Approach	Isolation Mechanism	M5 Hardware Access	Best For
Native Enclave (Recommended)
	Dedicated standard macOS user + sandbox-exec profile + pf firewall	Full native speed (direct Metal, Neural Accelerators, unified memory)	High-throughput local models (MLX, llama.cpp, Ollama)
Containerized / VM Split
	Inference on native macOS; agents/UIs in Apple Container, OrbStack, or microVMs	Native for inference; sandboxed Linux for execution	Running autonomous coding agents alongside local models
Full Linux VM
	Virtualization.framework (Parallels, UTM) running ARM Linux	CPU only (no native Metal/GPU passthrough)	Maximum kernel-level isolation for small models


2. Step-by-Step Native Hardening (macOS)


Step A: Separate Model Staging from Inference

Never let your inference runtime download files from the internet. [1] (/goto?url=CAESdQHEIkXXPoAqNtGQNTSbiHe3024U9DgC84s2yckyyPWHP_Ya0rT4jHAWOmEfjfSzcin_aBEJp5z59miZqlyR9yEWE-uTnUA4Cnp7Bdmqs-X_khf51iuhDm5Sz1Wbus0ZrN0-KJs4hcK3YjDHG_lg6ArkBdHXvw)
1. Download in a staging directory: Pull model weights (e.g., GGUF or MLX safetensors) using your normal user account.
2. Verify checksums: Verify SHA-256 hashes of the model weights before moving them into a read-only /Users/Shared/models directory. [1] (/goto?url=CAESdQHEIkXXPoAqNtGQNTSbiHe3024U9DgC84s2yckyyPWHP_Ya0rT4jHAWOmEfjfSzcin_aBEJp5z59miZqlyR9yEWE-uTnUA4Cnp7Bdmqs-X_khf51iuhDm5Sz1Wbus0ZrN0-KJs4hcK3YjDHG_lg6ArkBdHXvw), [2] (/goto?url=CAESZQHEIkXXpo5uYX_eZm-tJI-DWKH9TK3KxWbRhnKBzHFsTCq8yFAMsFsrGy_pJirRBxiR77SDRFv8jYA8yqgz816KCh5XxNB4Uy0x6rA3pegNNSSpSd_wLtgbWZ54pSsrGG-vsvju)

Step B: Create a Dedicated Service Account

Run the engine under an unprivileged macOS user so it cannot read your personal files, Keychain, or SSH keys. [1] (/goto?url=CAESXgHEIkXXX1OtiKrR2JP50qtTwuHx0jt_V08fd_dEK7vbUeRPL20tYpUKUC9KGHaxJFtD2JizjUSRSFIfg-QpIqxK8KGeDAz3WXjsVPbHLgwPb5hgHJk2ML_BqE64FaM), [2] (/goto?url=CAESdQHEIkXXPoAqNtGQNTSbiHe3024U9DgC84s2yckyyPWHP_Ya0rT4jHAWOmEfjfSzcin_aBEJp5z59miZqlyR9yEWE-uTnUA4Cnp7Bdmqs-X_khf51iuhDm5Sz1Wbus0ZrN0-KJs4hcK3YjDHG_lg6ArkBdHXvw)
1. Open System Settings > Users & Groups and create a Standard (non-admin) user named llm-runner (or create a headless daemon user via dscl).
2. Grant llm-runner read-only permissions (chmod 555 / 444) to /Users/Shared/models. [1] (/goto?url=CAESdQHEIkXXPoAqNtGQNTSbiHe3024U9DgC84s2yckyyPWHP_Ya0rT4jHAWOmEfjfSzcin_aBEJp5z59miZqlyR9yEWE-uTnUA4Cnp7Bdmqs-X_khf51iuhDm5Sz1Wbus0ZrN0-KJs4hcK3YjDHG_lg6ArkBdHXvw)

Step C: Lock Down Loopback & Network Egress

Bind the server strictly to 127.0.0.1 (or a Unix domain socket if supported, such as llama-server --socket) so it is never exposed to your local network. [1] (/goto?url=CAEShwEBxCJF1yekd-55uVXe1MpS6-LpZdwFrpco39NuMjajp_3-wviDjxbbgyfDvEWIoWnXlQTo9HoHUvz6ewRDZEz8iTJQBoHa8jHclOfhdBApqZQVfUyonWdPYxnOIC2TgwpLVCSXZNVjzlUIBySyaTZpxN-lOtep1JSPgMb6lm0CDm4QcTlxylY), [2] (/goto?url=CAESfwHEIkXX6Ny2ymtpg7Kpo0WG8syY3gQu5wVIeojYmR09dgQf0KHKKJDS_0fyo36dMzAID-6jhwn0LVaYpq_YqktLJp-nKIYNx1bHKHWbX-uxMUxu_zT6Emfkd9pRwAT02bYmUvTbi9AZF6uvuv2MNEwCl9py6ux-xKckW7Zyt5Q)
• Start on localhost only:bash
sudo -u llm-runner llama-server --host 127.0.0.1 --port 8080 -m /Users/Shared/models/model.gguf
Use code with caution.
• Block outbound traffic (pf firewall): Add a rule to /etc/pf.conf to drop all outbound packets from the llm-runner UID (replace 502 with id -u llm-runner), preventing data exfiltration or telemetry:text
block drop out quick proto { tcp udp } all user 502
Use code with caution.
Reload the firewall with sudo pfctl -ef /etc/pf.conf. [1] (/goto?url=CAEShwEBxCJF1yekd-55uVXe1MpS6-LpZdwFrpco39NuMjajp_3-wviDjxbbgyfDvEWIoWnXlQTo9HoHUvz6ewRDZEz8iTJQBoHa8jHclOfhdBApqZQVfUyonWdPYxnOIC2TgwpLVCSXZNVjzlUIBySyaTZpxN-lOtep1JSPgMb6lm0CDm4QcTlxylY), [2] (/goto?url=CAESdQHEIkXXPoAqNtGQNTSbiHe3024U9DgC84s2yckyyPWHP_Ya0rT4jHAWOmEfjfSzcin_aBEJp5z59miZqlyR9yEWE-uTnUA4Cnp7Bdmqs-X_khf51iuhDm5Sz1Wbus0ZrN0-KJs4hcK3YjDHG_lg6ArkBdHXvw)

Step D: Apply a Seatbelt (sandbox-exec) Profile

Wrap the inference binary in a custom macOS sandbox profile (inference.sb) that denies all file and network operations by default, allowing only Metal GPU access, model reads, and local socket binding: [1] (/goto?url=CAESgwEBxCJF1-1tgh4HZLs5N9rVEJCxT_7liCC8nxut_gTdONCS95pSNGu-gD5PpLRc90Jd7CV7BN3pXjqzk5cs3mnNe9JN03LdB-bjrT76mmrMZNhZlbVb4gBr9LExqQI62NZTtj8neC2TD-z_L9NlKhkoASNgEEetsJJbfG7ExrLLtH15XQ), [2] (/goto?url=CAESfwHEIkXXow17ho83HLsJVQkmC5oMgvR_H4DMSk9IfzF3AcKoF59lmncO9c2XvfJn4h9vFlTpEt_v37he8qIZVkh8ap5eQecsILwF2bjYVQ_rl7I2FbmZ0nvwJPuN51ZewXsZQNslyZjd_jxkI88ELp75IFOBrIc7trBYq5yVimU)
scheme
(version 1)
(deny default)
(import "system.sb")

;; Allow basic process execution and Metal GPU / Mach lookups
(allow process-exec)
(allow sysctl-read)
(allow mach-lookup)
(allow iokit-open)

;; Read-only access to binaries and approved models
(allow file-read*
  (subpath "/usr")
  (subpath "/System")
  (subpath "/opt/homebrew")
  (subpath "/Users/Shared/models"))

;; Bind strictly to localhost port 8080
(allow network-bind (local ip "localhost:8080"))
(deny network-outbound)

Use code with caution.
Launch the server inside the sandbox: [1] (/goto?url=CAESfwHEIkXXow17ho83HLsJVQkmC5oMgvR_H4DMSk9IfzF3AcKoF59lmncO9c2XvfJn4h9vFlTpEt_v37he8qIZVkh8ap5eQecsILwF2bjYVQ_rl7I2FbmZ0nvwJPuN51ZewXsZQNslyZjd_jxkI88ELp75IFOBrIc7trBYq5yVimU)
bash
sudo -u llm-runner sandbox-exec -f inference.sb /opt/homebrew/bin/llama-server --host 127.0.0.1 --port 8080 -m /Users/Shared/models/model.gguf
Use code with caution.
(Note: While Apple has marked sandbox-exec as deprecated for third-party App Store apps, it remains built into macOS and is widely used by tools like Sandvault and Agent Safehouse to confine local AI processes.) [1] (/goto?url=CAESfQHEIkXXlJ2l-Muo0LSv504xNjY9QIldqorVxkxmnpCI3VYFhvRecwApTTsf31XrvZf2G0OnSWvp81Vc9VkQz2LBiguSGgFwt3YVZ7RPc27NACgg0fz9VcevPqqvAsHTBNc6NgL-g3EZT6QDrFpoDz1cg_xrbhMKdLmqF2aL), [2] (/goto?url=CAESXgHEIkXXX1OtiKrR2JP50qtTwuHx0jt_V08fd_dEK7vbUeRPL20tYpUKUC9KGHaxJFtD2JizjUSRSFIfg-QpIqxK8KGeDAz3WXjsVPbHLgwPb5hgHJk2ML_BqE64FaM)

3. Additional Safeguards for Multi-Tenant or Agentic Use

• Isolate tool execution separately: If you connect the M5 inference server to an AI coding agent or MCP server, run the agent inside a microVM or container (e.g., Docker Sandboxes or Apple Container) with --network none or a bridge restricted solely to host.docker.internal:8080. [1] (/goto?url=CAESWwHEIkXX8vpgaqEi3iuMEk-xMkiZ8r9Wfnf1vJvN_uuszlI1XkskU-HoadDWIIq4oFtTziebc_tCyVUIUv5KAjbqS-l_gdfttfQwhqGsY8cPIRKOI_2mp9JL1EE), [2] (/goto?url=CAESfwHEIkXXGAkRRM2w2K6qXZAqLS8D2MnDfOL7sKgjLi2PPRRCVoAPoU4G1_FZ1kSd9uSlOtJ7iDW0fCS0hAvKh-wMyWYY_j_9u-AwV1khvlP8sRWafXU4BerE1C3FGE2SnkGELSqEVPfr081Au09z6imlMgEMN5jvJJWjEkdeNek), [3] (/goto?url=CAESfwHEIkXX6eLqytdq_njwpURmrvBcVlF5Xzwf4ym-kKvVmD5f4KF_aG5ptm3S2jgcS68Q6CBFHeQYK1OKiJdWT4rTl1D3Mv2fy9z9gYUl5sv2rIG-SLfteVrF1eIvAH3fSWv-49_N9Ag0IXJXkkhShTu8LmUReSPwuO1_UaR7aLE)
• Cap memory allocation: On M5 Macs, leave 35%–40% of unified memory free for macOS to prevent swap thrashing or denial-of-service freezes from oversized context windows; tune sysctl iogpu.wired_limit_mb if running large models. [1] (/goto?url=CAESZQHEIkXXpo5uYX_eZm-tJI-DWKH9TK3KxWbRhnKBzHFsTCq8yFAMsFsrGy_pJirRBxiR77SDRFv8jYA8yqgz816KCh5XxNB4Uy0x6rA3pegNNSSpSd_wLtgbWZ54pSsrGG-vsvju)
• Disable prompt logging: Pass flags to disable request/response disk logging so sensitive prompts remain strictly in unified RAM. [1] (/goto?url=CAEShwEBxCJF1yekd-55uVXe1MpS6-LpZdwFrpco39NuMjajp_3-wviDjxbbgyfDvEWIoWnXlQTo9HoHUvz6ewRDZEz8iTJQBoHa8jHclOfhdBApqZQVfUyonWdPYxnOIC2TgwpLVCSXZNVjzlUIBySyaTZpxN-lOtep1JSPgMb6lm0CDm4QcTlxylY)
If you'd like to tailor this configuration, let me know:
• Which inference engine you are using (e.g., llama.cpp, MLX, Ollama, LM Studio)
• Your M5 chip and unified memory tier (base M5, M5 Pro, M5 Max, or M5 Ultra)
• Whether autonomous agents or external LAN clients will connect to it
I can provide exact launch flags, launchd plist files, or firewall rules for your setup.


----

Please tailor the previous proposal for Splash inference engine for a mac M5 32 GB for use with agents like Zed internal agent.
----

Running Splash on a 32 GB Apple M5 Mac for Zed requires two specific adjustments beyond generic isolation: selecting a 32 GB-safe model variant with a DFlash2 draft (since Splash's standard 4-bit models target 36 GB–48 GB Macs) and securing the local HTTP boundary between Splash and Zed's agent tool-execution loop. [1] (/goto?url=CAESVAHEIkXXMICDhYF8zr7hcBMqHRQqg5YTDTcCgYJjd16SjU9276s5O3VleNR7juNYNd2kCYWSPKvDaW2B_qSh6LhsVZnPHu74G-CYFagpzB6gjfqtYQ), [2] (/goto?url=CAEShgEBxCJF1x-omf-AAueF_3PNV8SbLRwEwYJcImMYD4v9vwy9JCnzvyzv9pgBO7aSAENxNQyLY7UDnMMrNpcslb4DUVob-NuvSRVCn_iF5mr_Z1Kl5WI4sWsvVNVWtWo8DPRHotMHVAzcZo27aKuZ1H3L8SVs5V4vcQzrtv_OTIk79j3G-yz1Ng)
Because Zed’s internal agent executes shell commands, edits files, and runs MCP servers directly under your main macOS user account, isolating Splash prevents a compromised model weight or prompt-injection payload from using the inference engine itself to read your SSH keys, browser cookies, or codebase directly—while API authentication and Zed's tool-approval rules govern what the agent can execute.

1. Memory & Model Sizing on a 32 GB M5

Splash pre-allocates KV cache and compiles shape-specialized Metal kernels for both the target model and its DFlash2 speculative draft model. [1] (/goto?url=CAESWAHEIkXXn_yXguOaoKV3rqGJpG9ZxcNNg_8eHyLZd7dV9yrJLLSnT-2_CrfOZLMSOrMORE8Z_uthIMUA-O8ydBHGlOK5S7sq-ftNqj3Hk5TLjGVNT_tUZXc), [2] (/goto?url=CAESYwHEIkXXRPStk32U8u2q7DL8xbmMSKWLakDs2YjDr-dURnXTLfNbPf8L6a0h4ei2-TWV65Vm-K1KtLU3iQIDEOhARCZdnoarAhDnVFy2knpjp5kDU3tToP1Rwcu2_4vdjW9w7Q)
• Stay under ~22 GB total model footprint: Leaving ~10 GB free for macOS, Metal kernel compilation, and Zed prevents swap thrashing on a 32 GB machine.
• Recommended Models for 32 GB:
	• High-speed coding (MoE): mlx-community/Qwen4-35B-A3B-4bit or unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_M (only 3B active parameters per token; ~19–20 GB footprint).
	• Lighter / Larger Context Headroom: unsloth/Qwen3.8-Flash-Next-GGUF:Q2_0 or unsloth/Inkling-2-Mini-GGUF:UD-Q4_K_M.
	• (Avoid Qwen3.8-27B 4-bit + DFlash2 with large 32K+ context windows on 32 GB, as Splash notes 36 GB+ as the floor for full 4-bit dense models.) [1] (/goto?url=CAESVAHEIkXXMICDhYF8zr7hcBMqHRQqg5YTDTcCgYJjd16SjU9276s5O3VleNR7juNYNd2kCYWSPKvDaW2B_qSh6LhsVZnPHu74G-CYFagpzB6gjfqtYQ), [2] (/goto?url=CAESWAHEIkXXn_yXguOaoKV3rqGJpG9ZxcNNg_8eHyLZd7dV9yrJLLSnT-2_CrfOZLMSOrMORE8Z_uthIMUA-O8ydBHGlOK5S7sq-ftNqj3Hk5TLjGVNT_tUZXc), [3] (/goto?url=CAEShgEBxCJF1x-omf-AAueF_3PNV8SbLRwEwYJcImMYD4v9vwy9JCnzvyzv9pgBO7aSAENxNQyLY7UDnMMrNpcslb4DUVob-NuvSRVCn_iF5mr_Z1Kl5WI4sWsvVNVWtWo8DPRHotMHVAzcZo27aKuZ1H3L8SVs5V4vcQzrtv_OTIk79j3G-yz1Ng)

2. Step-by-Step Isolated Splash Setup


Step A: Offline Model & Draft Staging

Splash normally downloads models and DFlash2 drafts on first launch. To keep the inference runtime completely offline: [1] (/goto?url=CAESWAHEIkXXn_yXguOaoKV3rqGJpG9ZxcNNg_8eHyLZd7dV9yrJLLSnT-2_CrfOZLMSOrMORE8Z_uthIMUA-O8ydBHGlOK5S7sq-ftNqj3Hk5TLjGVNT_tUZXc)
1. Download under your primary user account into a staging folder, then move both the target weights and DFlash2 draft directory into /Users/Shared/splash-models/.
2. Lock permissions so the inference user has read-only access: [1] (/goto?url=CAESWAHEIkXXn_yXguOaoKV3rqGJpG9ZxcNNg_8eHyLZd7dV9yrJLLSnT-2_CrfOZLMSOrMORE8Z_uthIMUA-O8ydBHGlOK5S7sq-ftNqj3Hk5TLjGVNT_tUZXc)
bash
sudo chown -R root:wheel /Users/Shared/splash-models
sudo chmod -R 555 /Users/Shared/splash-models
Use code with caution.

Step B: Dedicated Service User & API Key

Splash runs on 127.0.0.1:8000 with authentication disabled by default unless SPLASH_API_KEY is set. Setting a local key prevents any random browser tab or untrusted local process on your Mac from querying Splash. [1] (/goto?url=CAEShgEBxCJF1x-omf-AAueF_3PNV8SbLRwEwYJcImMYD4v9vwy9JCnzvyzv9pgBO7aSAENxNQyLY7UDnMMrNpcslb4DUVob-NuvSRVCn_iF5mr_Z1Kl5WI4sWsvVNVWtWo8DPRHotMHVAzcZo27aKuZ1H3L8SVs5V4vcQzrtv_OTIk79j3G-yz1Ng)
1. Create a Standard (non-admin) macOS user named splash-svc (note its UID via id -u splash-svc, e.g., 503).
2. Generate a local bearer token and save it to your macOS Keychain for Zed.

Step C: Block All Outbound Traffic for splash-svc

Add a rule to /etc/pf.conf so splash-svc cannot make outbound network connections (blocking telemetry, Hugging Face calls, or data exfiltration):
text
block drop out quick proto { tcp udp } all user 503
Use code with caution.
Reload the packet filter:
bash
sudo pfctl -ef /etc/pf.conf
Use code with caution.

Step D: Seatbelt (sandbox-exec) Profile for Splash

Splash uses Python, C++, Objective-C++, and Metal shaders, and writes compiled Metal/cache artifacts. Create /Users/Shared/splash-models/splash.sb granting read-only access to Homebrew and model weights, write access only to a dedicated scratch folder (/var/tmp/splash-cache), and local port 8000 binding: [1] (/goto?url=CAEShgEBxCJF1x-omf-AAueF_3PNV8SbLRwEwYJcImMYD4v9vwy9JCnzvyzv9pgBO7aSAENxNQyLY7UDnMMrNpcslb4DUVob-NuvSRVCn_iF5mr_Z1Kl5WI4sWsvVNVWtWo8DPRHotMHVAzcZo27aKuZ1H3L8SVs5V4vcQzrtv_OTIk79j3G-yz1Ng)
scheme
(version 1)
(deny default)
(import "system.sb")

;; Process execution, sysctl, and Apple M5 Metal / GPU access
(allow process-exec)
(allow process-fork)
(allow sysctl-read)
(allow mach-lookup)
(allow iokit-open)

;; Read-only access to OS, Homebrew (Splash + Python), and staged models
(allow file-read*
  (subpath "/usr")
  (subpath "/System")
  (subpath "/Library")
  (subpath "/opt/homebrew")
  (subpath "/Users/Shared/splash-models"))

;; Isolated scratch space for Metal shader / runtime cache
(allow file-read* file-write*
  (subpath "/var/tmp/splash-cache"))

;; Bind strictly to loopback port 8000; block all outbound network
(allow network-bind (local ip "localhost:8000"))
(deny network-outbound)
Use code with caution.
Create the cache folder and launch Splash offline using --model-dir and --draft-model: [1] (/goto?url=CAESWAHEIkXXn_yXguOaoKV3rqGJpG9ZxcNNg_8eHyLZd7dV9yrJLLSnT-2_CrfOZLMSOrMORE8Z_uthIMUA-O8ydBHGlOK5S7sq-ftNqj3Hk5TLjGVNT_tUZXc)
bash
sudo mkdir -p /var/tmp/splash-cache && sudo chown splash-svc /var/tmp/splash-cache

sudo -u splash-svc \
  TMPDIR=/var/tmp/splash-cache \
  SPLASH_API_KEY="your-local-secret-key" \
  sandbox-exec -f /Users/Shared/splash-models/splash.sb \
  /opt/homebrew/bin/splash serve \
    --model local/qwen4-35b \
    --model-dir /Users/Shared/splash-models/Qwen4-35B-A3B-4bit \
    --draft-model /Users/Shared/splash-models/Qwen4-35B-A3B-DFlash2
Use code with caution.

3. Configuring & Hardening Zed’s Internal Agent


Connect Zed to Splash

Splash exposes an OpenAI-compatible endpoint at http://127.0.0.1:8000/v1 with native tool-calling support. Add it to your Zed settings.json (Cmd+, → Open Settings (JSON)): [1] (/goto?url=CAEShgEBxCJF1x-omf-AAueF_3PNV8SbLRwEwYJcImMYD4v9vwy9JCnzvyzv9pgBO7aSAENxNQyLY7UDnMMrNpcslb4DUVob-NuvSRVCn_iF5mr_Z1Kl5WI4sWsvVNVWtWo8DPRHotMHVAzcZo27aKuZ1H3L8SVs5V4vcQzrtv_OTIk79j3G-yz1Ng), [2] (/goto?url=CAESdAHEIkXXDWnA7yiMqr-1tFAK1BCCPJyDy3plscGrPUdw4w8TrV7V0uOscYMOp9PY59N41fvr7SUjofYug7BInzqYil3qg1Uu980SuChHGw21KWdx_PpsBK6CcmeZ5KnKrGnz9TOwy8tH0HKH5bfrzVnQp3Wf), [3] (/goto?url=CAESegHEIkXXUnNk77hAC9Yy5d0X09IKfSiJ_XWukbQkUKCudFMyIcXzDVcR443P9puWW9cRKs7B4u01rLgVbM5I8LM1_nh9gk85ChJs91195LutHxf9piFKoI3fZ88hkb4NpBT0TYaDdgCPhd_ZthTQOLuiSXUrt6WGzMh3)
json
{
  "language_models": {
    "openai_compatible": {
      "Splash Local": {
        "api_url": "http://127.0.0.1:8000/v1",
        "available_models": [
          {
            "name": "local/qwen4-35b",
            "display_name": "Qwen4-35B-A3B (Splash M5)",
            "max_tokens": 32768,
            "supports_tools": true,
            "supports_thinking": true
          }
        ]
      }
    }
  },
  "agent": {
    "default_model": {
      "provider": "Splash Local",
      "model": "local/qwen4-35b"
    },
    "always_allow_tool_actions": false
  }
}
Use code with caution.
When prompted in Zed’s Agent Panel (Cmd+Shift+A), paste your SPLASH_API_KEY so Zed stores it in your macOS Keychain. [1] (/goto?url=CAESdAHEIkXXDWnA7yiMqr-1tFAK1BCCPJyDy3plscGrPUdw4w8TrV7V0uOscYMOp9PY59N41fvr7SUjofYug7BInzqYil3qg1Uu980SuChHGw21KWdx_PpsBK6CcmeZ5KnKrGnz9TOwy8tH0HKH5bfrzVnQp3Wf), [2] (/goto?url=CAESegHEIkXXUnNk77hAC9Yy5d0X09IKfSiJ_XWukbQkUKCudFMyIcXzDVcR443P9puWW9cRKs7B4u01rLgVbM5I8LM1_nh9gk85ChJs91195LutHxf9piFKoI3fZ88hkb4NpBT0TYaDdgCPhd_ZthTQOLuiSXUrt6WGzMh3)

Close the Agent Execution Gap

Because Zed's internal agent runs with your user permissions (not splash-svc's), enforce two boundaries on the Zed side:
1. Keep always_allow_tool_actions: false: Local quantized models are more susceptible to indirect prompt injection from untrusted files, READMEs, or MCP outputs. Require manual approval before Zed runs terminal commands or modifies files outside your active repo.
2. Isolate Zed workspaces for untrusted repos: When letting Zed's agent work on third-party codebases, open Zed inside a dedicated standard macOS user account or sandboxed directory so the agent cannot access your personal ~/.ssh, ~/.aws, or browser profiles.
If you'd like to finalize this setup, let me know:
• Which specific model (e.g., Qwen4-35B-A3B MLX or GGUF) you plan to stage
• Whether you want a launchd plist to auto-start Splash cleanly in the background at login
• If you use any MCP servers with Zed that also need network or filesystem restrictions


----

Please finalize your proposal for using Duckets/Muse-Glimmer-1.5-30B-Splash (4 bit).
----

Because Duckets/Muse-Glimmer-1.5-30B-Splash is a pre-packed 4-bit Splash bundle (~16–18 GB total including its paired DFlash2 drafter), it fits cleanly inside a 32 GB Apple M5 Mac while leaving ~10–14 GB for KV cache, macOS, and Zed. Unlike raw GGUF/MLX weights, pre-built -Splash packages bundle fixed-layout binaries, the DFlash2 drafter, and a manifest.json whose SHA-256 hashes Splash verifies on every startup. [1] (/goto?url=CAESWAHEIkXX_WFkR6MlTu4HnvowDgigSgvFrIY4MxtUtTshAHi7u8wtiIi44bfxTFIbLfEWYgzdXIdyc7dlr5qI-oC8VyNCwwCdbc6unC8Cu_UUFbyJlzW4XtI), [2] (/goto?url=CAEScAHEIkXXqJskrIMOxP7L9mKEiSGwdKjaH9fmmhBe7Fq_A1C7u37zRcJrNLPIlfZWlJ8bh3OALTsGunMBgAc9vG06MUMOu0LgHsnWDj7D9XqBWBkHBIvHwYrgl9pA8swgN2WTkbOOby0uaDMcK9DyER0), [3] (/goto?url=CAESfwHEIkXXwiKROrTRP7MKQeZTwJJ3hcWFTSkr_l_Zfhx2IhRmB8JFjTB4UZadOBJslGJAaB1rbXg3rQto5mNCY4Q-GO9KfgDQ5KWk6Bl3yKAaqwR5qI4c9P3AhE-pooEdEaQH0aojjYby99cQcyHTuNBR1fBFJoWcunJU4seyvSA), [4] (/goto?url=CAESaAHEIkXXsxFW6Cb8DlTuSNovXUwMYnfFvQyG_ZfkaGykUhFdVeqKeI4OC2HoJ_EJqEC0AZt_YnsiQDi4udnDeAkljq7GfZSEmHdzysAwJULuBlVaQgCREQzmBJmKD1ZmcTUqnZWPb3EE), [5] (/goto?url=CAESZQHEIkXXFCNlQrQNrVjZaFdY_VrbfNk2W8XTqgjq-8cPwbSzk3YCSh4NnFzO3HEVEK0CCOkbcHpJK7FdSAIHOpIi_AchdmMlxhigWI3DUwtITvLf8C1uleQ0UhxCchI6oUzRLWrC)
The finalized configuration below sets up offline staging, OS-level sandboxing (splash-svc + sandbox-exec + pf), auto-start via launchd, and Zed integration tailored to Muse-Glimmer-1.5-30B-Splash.

1. Stage the Pre-Packed Model Offline

Download the Hugging Face package under your normal user account so the runtime service account never touches the network:
bash
# 1. Install Hugging Face CLI if needed and download the Splash package
hf download Duckets/Muse-Glimmer-1.5-30B-Splash \
  --local-dir /tmp/Muse-Glimmer-1.5-30B-Splash

# 2. Move to shared read-only storage and lock ownership
sudo mkdir -p /Users/Shared/splash-models
sudo mv /tmp/Muse-Glimmer-1.5-30B-Splash /Users/Shared/splash-models/
sudo chown -R root:wheel /Users/Shared/splash-models
sudo chmod -R 555 /Users/Shared/splash-models
Use code with caution.
(Note: Splash validates manifest.json sizes, alignment, and SHA-256 hashes automatically at boot, which protects you from tampered weights.) [1] (/goto?url=CAESaAHEIkXXsxFW6Cb8DlTuSNovXUwMYnfFvQyG_ZfkaGykUhFdVeqKeI4OC2HoJ_EJqEC0AZt_YnsiQDi4udnDeAkljq7GfZSEmHdzysAwJULuBlVaQgCREQzmBJmKD1ZmcTUqnZWPb3EE)

2. Create the Service User & Network Firewall (pf)

1. Create a Standard (non-admin) macOS user named splash-svc in System Settings > Users & Groups, then fetch its UID:bash
id -u splash-svc
Use code with caution.
2. Block all outbound traffic for splash-svc (assuming UID 503; replace if different) by adding this line to /etc/pf.conf:text
block drop out quick proto { tcp udp } all user 503
Use code with caution.
Apply immediately:bash
sudo pfctl -ef /etc/pf.conf
Use code with caution.

3. Seatbelt (sandbox-exec) Profile for Muse-Glimmer-1.5-30B-Splash

Create /Users/Shared/splash-models/splash.sb. Because -Splash packages memory-map fixed-layout weights directly from disk (mmap) and use Metal 4 kernels, the profile grants read-only access to the package and Homebrew, scratch access only to /var/tmp/splash-cache, and localhost port 8000 binding: [1] (/goto?url=CAEScQHEIkXX-UOrWIxD3TC6SGi9D1xoIQhxiAMTDZon4901GCeOE6FovjegltmtoR_J68p2FKZKemijVBXvw9sQ0XVq0rDnmNo0MeoytfqouSuHPVLkNtYgml4quXQyYRtuFSHJ5jVvK_uJq5ohDR9gZfAr), [2] (/goto?url=CAESaAHEIkXXsxFW6Cb8DlTuSNovXUwMYnfFvQyG_ZfkaGykUhFdVeqKeI4OC2HoJ_EJqEC0AZt_YnsiQDi4udnDeAkljq7GfZSEmHdzysAwJULuBlVaQgCREQzmBJmKD1ZmcTUqnZWPb3EE)
scheme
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
  (subpath "/Users/Shared/splash-models"))

;; Isolated scratch directory for runtime/Metal cache
(allow file-read* file-write*
  (subpath "/var/tmp/splash-cache"))

;; Loopback API server only; deny all outbound connections
(allow network-bind (local ip "localhost:8000"))
(deny network-outbound)
Use code with caution.
Lock the profile permissions and create the cache folder:
bash
sudo chown root:wheel /Users/Shared/splash-models/splash.sb
sudo chmod 444 /Users/Shared/splash-models/splash.sb
sudo mkdir -p /var/tmp/splash-cache && sudo chown splash-svc /var/tmp/splash-cache
Use code with caution.

4. Auto-Start Splash via launchd (32 GB M5 Tuned)

Generate a strong local API key (e.g., openssl rand -hex 32) and save /Library/LaunchDaemons/com.local.splash.plist.
For a 32 GB M5 Mac, explicitly cap memory (--max-memory 24G) and context (--max-context 65536) so Zed, macOS, and compilation tasks never trigger swap thrashing: [1] (/goto?url=CAESaAHEIkXXsxFW6Cb8DlTuSNovXUwMYnfFvQyG_ZfkaGykUhFdVeqKeI4OC2HoJ_EJqEC0AZt_YnsiQDi4udnDeAkljq7GfZSEmHdzysAwJULuBlVaQgCREQzmBJmKD1ZmcTUqnZWPb3EE)
xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.local.splash</string>
    <key>UserName</key>
    <string>splash-svc</string>
    <key>EnvironmentVariables</key>
    <dict>
        <key>TMPDIR</key>
        <string>/var/tmp/splash-cache</string>
        <key>SPLASH_API_KEY</key>
        <string>REPLACE_WITH_YOUR_GENERATED_HEX_KEY</string>
    </dict>
    <key>ProgramArguments</key>
    <array>
        <string>/usr/bin/sandbox-exec</string>
        <string>-f</string>
        <string>/Users/Shared/splash-models/splash.sb</string>
        <string>/opt/homebrew/bin/splash</string>
        <string>serve</string>
        <string>--offline</string>
        <string>--host</string>
        <string>127.0.0.1</string>
        <string>--port</string>
        <string>8000</string>
        <string>--model</string>
        <string>Duckets/Muse-Glimmer-1.5-30B-Splash</string>
        <string>--model-dir</string>
        <string>/Users/Shared/splash-models/Muse-Glimmer-1.5-30B-Splash</string>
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
    <string>/var/tmp/splash-cache/splash.out.log</string>
    <key>StandardErrorPath</key>
    <string>/var/tmp/splash-cache/splash.err.log</string>
</dict>
</plist>
Use code with caution.
(Note: Because Muse-Glimmer-1.5-30B-Splash bundles its DFlash2 drafter inside the package directory, --model-dir loads both target and draft automatically.) [1] (/goto?url=CAESWAHEIkXX_WFkR6MlTu4HnvowDgigSgvFrIY4MxtUtTshAHi7u8wtiIi44bfxTFIbLfEWYgzdXIdyc7dlr5qI-oC8VyNCwwCdbc6unC8Cu_UUFbyJlzW4XtI), [2] (/goto?url=CAESaAHEIkXXsxFW6Cb8DlTuSNovXUwMYnfFvQyG_ZfkaGykUhFdVeqKeI4OC2HoJ_EJqEC0AZt_YnsiQDi4udnDeAkljq7GfZSEmHdzysAwJULuBlVaQgCREQzmBJmKD1ZmcTUqnZWPb3EE)
Load and start the daemon:
bash
sudo chown root:wheel /Library/LaunchDaemons/com.local.splash.plist
sudo chmod 600 /Library/LaunchDaemons/com.local.splash.plist
sudo launchctl bootstrap system /Library/LaunchDaemons/com.local.splash.plist
Use code with caution.

5. Zed Configuration for Muse Glimmer 1.5

Muse Glimmer 1.5 supports reasoning_effort (low, medium, high, xhigh) and native tool calls. Add the model to Zed’s settings.json (Cmd+, → Open Settings (JSON)): [1] (/goto?url=CAESbgHEIkXXCXQAXikk8hJSw7DqsShNsRAxsVwXWNSLQ_6xH-lH4lv7BxA_d6cyyoAkWHROGud4e98jCKZsHB9VHo_LVZ-aj4JRzyuwJqKbPqVtV3MeImyhIofqj3lKGAV4Qqf8s1EI3miotbbuR0Jo), [2] (/goto?url=CAEScAHEIkXXqJskrIMOxP7L9mKEiSGwdKjaH9fmmhBe7Fq_A1C7u37zRcJrNLPIlfZWlJ8bh3OALTsGunMBgAc9vG06MUMOu0LgHsnWDj7D9XqBWBkHBIvHwYrgl9pA8swgN2WTkbOOby0uaDMcK9DyER0)
json
{
  "language_models": {
    "openai_compatible": {
      "Splash Local": {
        "api_url": "http://127.0.0.1:8000/v1",
        "available_models": [
          {
            "name": "Duckets/Muse-Glimmer-1.5-30B-Splash",
            "display_name": "Muse Glimmer 1.5 30B (Splash M5)",
            "max_tokens": 65536,
            "supports_tools": true,
            "supports_thinking": true,
            "supports_images": true
          }
        ]
      }
    }
  },
  "agent": {
    "default_model": {
      "provider": "Splash Local",
      "model": "Duckets/Muse-Glimmer-1.5-30B-Splash"
    },
    "always_allow_tool_actions": false
  }
}
Use code with caution.

Final Security Checklist

• Authenticate Zed once: Open Zed’s Agent Panel (Cmd+Shift+A) and enter your SPLASH_API_KEY when prompted so it is stored in your macOS Keychain.
• Verify isolation: Run lsof -i :8000 (confirm it binds strictly to localhost:8000 under splash-svc) and check /var/tmp/splash-cache/splash.err.log to ensure no sandbox denials block Metal initialization.
• Keep tool confirmation enabled: Leave "always_allow_tool_actions": false in Zed so untrusted files or prompt injections cannot execute terminal commands without your explicit approval.
If you run into any issues during first boot, let me know:
• Any denial messages from /var/tmp/splash-cache/splash.err.log or macOS Console (sandboxd)
• Whether you want to persist the pf rule across reboots via a dedicated anchor file in /etc/pf.anchors/
