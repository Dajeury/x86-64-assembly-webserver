.intel_syntax noprefix
.global _start

_start:

created_socket:
        mov rdi, 2              # AF_INET
        mov rsi, 1              # SOCK_STREAM
        mov rdx, 0              # DEFAULT PROTOCOL
        mov rax, 41             # SOCKET SYSCALL
        syscall

        mov r15, rax            # save main socket FD

bind_socket:
        mov rdi, rax            # FD from created socket
        push 0                  # zero padding - 8 bytes of cero padding
        push 0x0000000050000002 # IP 0.0.0.0 - puerto 80 (50 00) - AF_INET (00 02)
        mov rsi, rsp            # stack pointer
        mov rdx, 16             # 2 byte - address len
        mov rax, 49             # BIND SYSCALL
        syscall

listen:
                                # FD is still the same on rdi
        mov rsi, 0              # backlog connections
        mov rax, 50             # LISTEN SYSCALL
        syscall

accept:
        mov rdi, r15
        mov rsi, 0              # 16 byte address contr NULLABLE
        mov rdx, 0              # addr len NULLABLE
        mov rax, 43             # ACCEPT SYSCALL
        syscall

        mov rbx, rax            # Saving client FD for later (POST)
        mov r12, rax            # Saving client FD for later (GET / parent close)

        mov rax, 57             # FORK SYSCALL
        syscall

        cmp rax, 0
        je child_process

parent_process:
        mov rdi, r12
        mov rax, 3              # CLOSE SYSCALL
        syscall
        jmp accept

child_process:
        mov rdi, r15
        mov rax, 3
        syscall

read_request:
        mov rdi, r12
        sub rsp, 512            # Reserved stack 512 bytes
        mov rsi, rsp            # stack pointer
        mov rdx, 512            # byte to read
        mov rax, 0              # READ SYSCALL
        syscall

        mov r13, rax            # total bytes read (needed by POST)

validate_method:
        cmp dword ptr [rsp], 0x20544547 # "GET " in little-endian
        je get_request
        jne post_request

# ==========================================
# GET REQUEST HANDLER
# ==========================================
get_request:
extract_file_path_get:
        lea rdi, [rsp + 4]      # right after GET
        mov rcx, rdi            # address scanner

find_space_get:
        cmp byte ptr [rcx], 0x20
        je replace_space_get
        inc rcx
        jmp find_space_get

replace_space_get:
        mov byte ptr [rcx], 0

open_requested_file_get:
                                # rdi already effective address at rsp + 4
        mov rsi, 0
        mov rdx, 0
        mov rax, 2              # OPEN SYSCALL
        syscall
        mov r13, rax            # Save opened file FD

read_file_content_get:
        sub rsp, 512            # reserve 512 bytes more
        mov rdi, r13
        mov rsi, rsp
        mov rdx, 512
        mov rax, 0
        syscall
        mov r14, rax            # exact count of bytes read

close_opened_file_get:
        mov rdi, r13
        mov rax, 3              # CLOSE SYSCALL
        syscall

send_http_header_get:
        mov rdi, r12                    # Client FD
        lea rsi, [rip + response]       # HTTP Header
        mov rdx, 19             # Length - Could be entered manually
        mov rax, 1              # WRITE SYSCALL
        syscall

send_file_content_get:
                                # FD already on rdi
        mov rsi, rsp
        mov rdx, r14
        mov rax, 1
        syscall

        jmp exit

# ==========================================
# POST REQUEST HANDLER
# ==========================================
post_request:
extract_file_path_post:
        lea rdi, [rsp + 5]      # right after POST
        mov rcx, rdi            # address scanner

find_space_post:
        cmp byte ptr [rcx], 0x20
        je found_space_post
        inc rcx
        jmp find_space_post

found_space_post:
        mov byte ptr [rcx], 0   # End of file path = 0
        inc rcx

        lea r12, [rsp + r13]    # End of received request

find_separator_post:
        cmp dword ptr [rcx], 0x0a0d0a0d # "\r\n\r\n" in little endian
        je found_separator_post
        inc rcx
        cmp rcx, r12            # safety check against buffer end
        jl find_separator_post

found_separator_post:
        add rcx, 4
        mov r14, rcx            # body-start pointer saved
        mov r15, r12            # end of received data
        sub r15, r14            # body length

open_or_create_requested_file_post:
                                # rdi already effective address at rsp + 5
        mov rsi, 0x41           # O_WRONLY | O_CREAT 0x01 or 0x40
        mov rdx, 0777           # mode
        mov rax, 2              # OPEN SYSCALL
        syscall
        mov r13, rax            # Save opened file FD

write_post_content_post:
        mov rdi, r13            # opened file FD
        mov rsi, r14            # pointer to post body start
        mov rdx, r15            # Post body length
        mov rax, 1
        syscall

close_file_post:
                                # rdi already on FD opened file
        mov rax, 3
        syscall

send_http_header_post:
        mov rdi, rbx                    # Client FD
        lea rsi, [rip + response]       # HTTP Header
        mov rdx, 19             # Length - Could be entered manually
        mov rax, 1              # WRITE SYSCALL
        syscall

exit:
        mov rdi, 0
        mov rax, 60
        syscall

response:
        .ascii "HTTP/1.0 200 OK\r\n\r\n"


