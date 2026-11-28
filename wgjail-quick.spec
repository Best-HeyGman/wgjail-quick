Name:       wgjail-quick
Version:    1.2.3
Release:    1%{?dist}
Summary:    A tool to create a Wireguard jail for split tunneling and killswitch
License:    GPL-3.0-or-later
URL:        https://github.com/Best-HeyGman/wgjail-quick
Source:     https://github.com/Best-HeyGman/wgjail-quick/archive/refs/tags/v%{version}.tar.gz

Requires:   wireguard-tools
Requires:   socat
Requires:   bubblewrap
Requires:   iproute
Requires:   sudo
Supplements: (wgjail-quick and bash-completion)
Supplements: (wgjail-quick and zsh)
Supplements: (wgjail-quick and fish)

%description
Wgjail-quick gives you the ability to create a "Wireguard jail", i.e. a network
namespace where a program that is running inside that namespace can only see
and use the one wireguard connection you have given it. There are two main
reasons why you would want to do this:
1. For split tunneling, which means that only some of the programs on your pc
   shall use the wireguard vpn, while the rest just uses your normal network
   connection
2. To prevent a program from using your normal internet connection in case the
   wireguard vpn connection is shut down / crashes (a killswitch).

%global debug_package %{nil}

%prep
%setup -q

%build

%install
mkdir -p %{buildroot}/%{_bindir}
mkdir -p %{buildroot}/%{_mandir}/man8
mkdir -p %{buildroot}/%{_datadir}/bash-completion/completions
mkdir -p %{buildroot}/%{_datadir}/zsh/site-functions
mkdir -p %{buildroot}/%{_datadir}/fish/vendor_completions.d
install -m 0755 wgjail-quick %{buildroot}/%{_bindir}
install -m 0644 man/wgjail-quick.8 %{buildroot}/%{_mandir}/man8
install -m 0644 completion/wgjail-quick.bash %{buildroot}/%{_datadir}/bash-completion/completions/wgjail-quick
install -m 0644 completion/_wgjail-quick %{buildroot}/%{_datadir}/zsh/site-functions/_wgjail-quick
install -m 0644 completion/wgjail-quick.fish %{buildroot}/%{_datadir}/fish/vendor_completions.d/wgjail-quick.fish

%files
%{_bindir}/wgjail-quick
%{_mandir}/man8/wgjail-quick.8*
%{_datadir}/bash-completion/completions/wgjail-quick
%{_datadir}/zsh/site-functions/_wgjail-quick
%{_datadir}/fish/vendor_completions.d/wgjail-quick.fish

%changelog
* Fri Nov 28 2026 Stephan Hegemann <stephanhegemann@pm.me> - 1.2.3
- The exec and portforward commands now also accept a CHAIN_CONFIG_FILE (detected by its .chain file ending) in addition to CONFIG_FILE/INTERFACE; with a chain config file they work with the exit point of the chain (the last hop), i.e. the namespace your programs run in
- Added generate-chain-cmd-service and generate-chain-portforward-service commands, which generate a cmd-service/portforward-service for the exit point of a chain, bound to the chain service (wgjail-chain-CHAIN.service) instead of a single jail service
- Shell completions updated for the new commands and for chain config files as argument of exec and portforward
* Fri Nov 27 2026 Stephan Hegemann <stephanhegemann@pm.me> - 1.2.2
- Fixed chain-up/chain-down failing when a hop path in the chain config file contains spaces (the hop list is now newline-separated and read line by line instead of with a word-splitting for-loop)
- The config file path in the generated jail and chain service files is now quoted, so paths with spaces work there too
- README now documents the full dependency list (sudo, iproute), the naming rules for config and chain files, the config file requirements (Address=, DNS=, file permissions), which commands need root, the exec command's single-argument shell parsing and GUI caveats, and that the portforward listener runs on the host
- Manpage now has a NAME section (so whatis/apropos find it) and includes the Description and Dependencies sections; it is generated from the README by the new generate-manpage.sh script
- Spec file: added Requires: iproute and Requires: sudo
* Fri Nov 27 2026 Stephan Hegemann <stephanhegemann@pm.me> - 1.2.1
- Added shell completion (tab completion) for bash, zsh and fish in completion/
- Fixed exec command on systems where /etc/resolv.conf is a symlink (e.g. systemd-resolved on Fedora): bubblewrap cannot mount onto a symlink, so the jail's resolv.conf is now mapped onto the symlink's target
- Fixed exec command losing quoting of command-line arguments and added support for numeric UIDs (sudo needs "#<uid>")
- Fixed generate-cmd-service losing quoting of arguments in the generated ExecStart line
- Fixed chain-down aborting when one hop's namespace is already gone; it now cleans up the remaining hops
- The namespace resolv.conf is now always created (empty if the config has no DNS= line)
- Clearer error messages
* Thu Oct 15 2026 Stephan Hegemann <stephanhegemann@pm.me> - 1.2.0
- Added chain-up, chain-down, generate-chain-service and list commands for multihop WireGuard chains
* Wed Apr 22 2026 Stephan Hegemann <stephanhegemann@pm.me> - 1.1.1
- Added instructions for usage with Quadlets
- Fixed typos
* Thu Aug 21 2025 Stephan Hegemann <stephanhegemann@pm.me> - 1.1.0
- Resolved rpmlint warning (description-line-too-long)
- Made improvements to resolve "shellcheck -s sh" warnings
* Sat Aug 16 2025 Stephan Hegemann <stephanhegemann@pm.me> - 1.0.0
- Now ready for RPM packaging
* Sat Jan 11 2025 Stephan Hegemann <stephanhegemann@pm.me> - 0.1.1
- Initial package
