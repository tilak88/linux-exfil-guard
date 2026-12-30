#!/bin/sh
# Report whether this machine has what the guard needs. Changes nothing.
missing=0
report() { # name, 0 if present, hint
    if [ "$2" -eq 0 ]; then echo "ok       $1"; else echo "missing  $1 ($3)"; missing=$((missing + 1)); fi
}
echo "kernel   $(uname -r)"
[ -r /sys/kernel/btf/vmlinux ]; report "kernel type information (BTF)" $? "needs CONFIG_DEBUG_INFO_BTF"
[ -r /sys/fs/cgroup/cgroup.controllers ]; report "cgroup v2" $? "mount cgroup2"
if [ -r /sys/kernel/security/lsm ]; then
    grep -q bpf /sys/kernel/security/lsm; report "BPF LSM active" $? "add bpf to the lsm= boot option"
else
    echo "unknown  BPF LSM active (securityfs is not mounted)"; missing=$((missing + 1))
fi
for tool in clang bpftool make; do
    command -v "$tool" >/dev/null 2>&1; report "$tool" $? "install it"
done
[ "$missing" -eq 0 ]
