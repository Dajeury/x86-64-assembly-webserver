# Concurrent HTTP Web Server in x86-64 Assembly

A lightweight, concurrent HTTP/1.0 web server built entirely from scratch in **x86-64 Assembly (Intel syntax)** using raw Linux system calls, with zero external libraries or `libc` dependencies.

Developed as the final capstone challenge for the **Computing 101** dojo on [pwn.college](https://pwn.college).

---

## Features

- **Pure Syscall Architecture:** Directly invokes the Linux kernel (`socket`, `bind`, `listen`, `accept`, `fork`, `read`, `write`, `open`, `close`, `exit`).
- **Concurrency:** Spawns child processes via `fork()` to handle multiple simultaneous client connections without blocking the main listening socket.
- **HTTP `GET` Support:** Parses incoming request paths in memory, reads target files from disk, and serves them with an `HTTP/1.0 200 OK` header.
- **HTTP `POST` Support:** Parses request paths, locates the payload delimiter (`\r\n\r\n`), calculates exact body byte length, writes incoming data to disk, and returns `HTTP/1.0 200 OK`.

---

## Prerequisites & Dependencies

1. **Operating System:** Linux (x86-64 / AMD64) or WSL2 on Windows.
2. **GNU Binutils:** Provides the GNU Assembler (`as`) and GNU Linker (`ld`).
3. **Make** *(optional, for automated builds)*.
4. **Root / `sudo` Privileges:** Required at runtime because the server binds to privileged port **80**.

### Installing Dependencies (Debian/Ubuntu)

```bash
sudo apt update && sudo apt install -y binutils make curl

