# Threat model (draft)

This describes the target design. Nothing here is enforced yet.

## Attacker

A program running as a normal user that can read the user's files and wants to send a secret out. It can start other programs and write files. It is not root and has no kernel exploit.

## Protected

Files the user designates as secret, such as SSH keys, cloud credentials and `.env` files.

## Planned coverage

| Channel | Covered |
|---|---|
| Process reads a secret, then connects out | Yes |
| Child process (fork) or new program (exec) connects out | Yes |
| Marked process writes a file, another process reads it and connects out | Yes |
| Outbound TCP and UDP, including DNS | Yes |

## Excluded for now

| Channel | Reason |
|---|---|
| Unix sockets, pipes and shared memory to an unmarked process | Needs separate tracking. The tests will record what gets through |
| File-descriptor passing and io_uring | Same |
| Existing daemons acting on the attacker's behalf | Same |
| Connections opened before the secret was read | Needs a send-time check, to be decided |
| Root, kernel exploits, timing and other side channels | Out of scope |
