# A.HamOS firejail profile for Legacy (Windows) applications
# Wine/Proton - restricted filesystem, no raw sockets, network namespace isolation
# Use with: firejail --profile=legacy-app.profile --net=none -- wine program.exe
# Standalone profile - no includes (portable across systems)

# No network by default
net none

# Restrict filesystem
private-home .wine
private-etc locale,alternatives

# No shell
shell none

# Allow Wine prefixes and temp
whitelist /tmp
whitelist ${HOME}/.wine
