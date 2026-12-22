markdown
# Concurrent HTTP Web Server in x86-64 Assembly

A lightweight, concurrent HTTP/1.0 web server built entirely from scratch in **x86-64 Assembly (Intel syntax)** using raw Linux system calls, with zero external libraries or `libc` dependencies.

Developed as the final capstone challenge for the **Computing 101** dojo on [pwn.college](https://pwn.college) [0.1.11].

---

## Features

- **Pure Syscall Architecture:** Directly invokes the Linux kernel (`socket`, `bind`, `listen`, `accept`, `fork`, `read`, `write`, `open`, `close`, `exit`).
- **Concurrency:** Spawns child processes via `fork()` to handle multiple simultaneous client connections without blocking the main listening socket.
- **HTTP `GET` Support:** Parses incoming request paths in memory, reads target files from disk, and serves them with an `HTTP/1.0 200 OK` header.
- **HTTP `POST` Support:** Parses request paths, locates the payload delimiter (`\r\n\r\n`), calculates exact body byte length, writes incoming data to disk, and returns `HTTP/1.0 200 OK`.

---

## Project Structure

```text
x86-64-assembly-webserver/
├── src/
│   └── server.s          # x86-64 Assembly source code (Intel syntax)
├── Makefile              # Build automation (as + ld)
├── .gitignore            # Excludes compiled object files and binaries
└── README.md             # Project documentation
Usa el código con precaución.

Prerequisites & Dependencies

Because this server relies directly on Linux x86-64 ABI syscall numbers and network structures, it requires a specific environment to assemble and run:
1. Operating System: Linux (x86-64 / AMD64) or WSL2 on Windows. (Will not run natively on macOS or ARM architectures without an x86-64 Linux VM/container).
2. GNU Binutils: Provides the GNU Assembler (as) and GNU Linker (ld).
3. Make (optional, for automated builds).
4. Root / sudo Privileges: Required at runtime because the server binds to privileged port 80.

Installing Dependencies (Debian/Ubuntu/WSL)

bash
sudo apt update && sudo apt install -y binutils make curl
Usa el código con precaución.

Building and Running


1. Clone the repository

bash
git clone https://github.com
cd x86-64-assembly-webserver
Usa el código con precaución.

2. Assemble and link the binary

Using make:
bash
make
Usa el código con precaución.
(Alternatively, build manually without make:)
bash
as src/server.s -o server.o
ld server.o -o server
Usa el código con precaución.

3. Run the server

bash
sudo ./server
Usa el código con precaución.
Port Conflict Note: If port 80 is already in use on your machine (EADDRINUSE), update sin_port in src/server.s from 0x5000 (port 80) to 0x901f (port 8080), recompile with make, and run ./server.

Testing the Server

Open a second terminal while the server is running to test both POST and GET endpoints using curl:

1. Create a file via POST

bash
curl -X POST http://localhost:80/tmp/hello.txt -d "Hello from x86-64 Assembly!"
Usa el código con precaución.

2. Retrieve the file via GET

bash
curl http://localhost:80/tmp/hello.txt
Usa el código con precaución.
Expected Output:
text
Hello from x86-64 Assembly!
Usa el código con precaución.

Disclaimers & Limitations

• Educational Purpose Only: This project was built to explore low-level systems programming, memory management, and Linux syscalls from first principles.
• No Security Sanitization: It intentionally omits production safeguards—such as path traversal filtering (../), strict buffer bounds checking, and HTTP header validation—and must not be exposed to untrusted networks or the public internet.
• Minimal Process Management: Child processes exit cleanly upon completing a request, but the parent loop omits waitpid signal handling for zombie process reaping under heavy load.
