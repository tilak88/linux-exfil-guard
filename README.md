# Linux Exfiltration Guard

A Linux guard in C and eBPF that stops a program from sending data out once it has read a secret file. It is meant for programs you cannot fully trust: install scripts, downloaded tools, or an AI agent that has been tricked by a malicious page.

**Status:** in development. The enforcement code is not written yet, and there are no results. Do not rely on this for protection.

## Example

A build script reads `~/.ssh/id_ed25519` and then opens a connection to an unknown server. A file permission check allows the read, and a firewall sees an ordinary connection. The guard links the two: the read marks the process, and the kernel then refuses its outbound connections.

## Design

1. **Mark.** Reading a designated secret file marks the process.
2. **Follow.** The mark is carried across fork, exec and files written by a marked process.
3. **Block.** Outbound network access from a marked process is refused in the kernel.
4. **Explain.** Each block is logged with the secret and the path that led to it.

What is covered and what is not is written down in [docs/THREAT_MODEL.md](docs/THREAT_MODEL.md).

## Evaluation plan

- **Exfiltration tests:** direct TCP/UDP, DNS, child processes, file hand-off and local helper processes, also run against an existing open-source sandbox.
- **False blocks:** normal developer workflows such as git, pip and compiler runs.
- **Overhead:** added cost of the affected system calls.

## Roadmap

- [x] Threat model and environment check
- [ ] Mark a process on secret read and block its network access
- [ ] Follow the mark across fork, exec and file writes
- [ ] Developer workflow tests
- [ ] Exfiltration test suite, comparison and overhead measurements

## Check your machine

```
sh scripts/check_env.sh
```

## Related work

[ActPlane](https://github.com/eunomia-bpf/ActPlane), [narc](https://github.com/victortrac/narc), [Telos](https://github.com/nevinshine/telos-runtime), [Sandlock](https://arxiv.org/abs/2605.26298), [Flowsh](https://arxiv.org/abs/2611.41839) and [Living-off-the-Agent](https://arxiv.org/abs/2612.03557). This project's focus is measuring which deliberate evasion attempts get through.
