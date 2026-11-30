Name:       wgjail-quick
Version:    1.2.2
Release:    1%{?dist}
Summary:    A tool to create a Wireguard jail for split tunneling and killswitch
License:    GPL-3.0-or-later
URL:        https://github.com/Best-HeyGman/wgjail-quick
Source:     https://github.com/Best-HeyGman/wgjail-quick/archive/refs/tags/v%{version}.tar.gz
BuildArch:  noarch

Requires:   wireguard-tools
Requires:   socat
Requires:   bubblewrap
Requires:   iproute
Requires:   sudo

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
%license LICENSE
%{_bindir}/wgjail-quick
%{_mandir}/man8/wgjail-quick.8*
%{_datadir}/bash-completion/completions/wgjail-quick
%{_datadir}/zsh/site-functions/_wgjail-quick
%{_datadir}/fish/vendor_completions.d/wgjail-quick.fish

%changelog
* Mon Nov 30 2026 Stephan Hegemann <stephanhegemann@pm.me> - 1.2.2-1
- Transitioned spec file to BuildArch: noarch
- Removed the need to create a temporary file in /tmp
- Now single hop gets cleaned up correctly if the up command fails
- Chain names are now validated (the basename before the .chain ending must match ^[a-zA-Z0-9_.-]+$) so the generated systemd service file names are always valid unit names
* Sun Nov 29 2026 Stephan Hegemann <stephanhegemann@pm.me> - 1.2.1-1
- Added default route for ipv6
* Sun Nov 29 2026 Stephan Hegemann <stephanhegemann@pm.me> - 1.2.0-1
- All commands except list now accept a CHAIN_CONFIG_FILE (detected by its .chain file ending) in addition to CONFIG_FILE/INTERFACE, up/down operate on the whole chain, exec/portforward and generate-cmd-service/generate-portforward-service work with the exit point of the chain (the last hop), and generate-jail-service generates the chain service (wgjail-chain-CHAIN.service, calling up/down with the chain config file)
- Manpage now has a NAME section (so whatis/apropos find it) and includes the Description and Dependencies sections; it is generated from the README by the new generate-manpage.sh script
- Spec file: added Requires: iproute and Requires: sudo
- Added shell completion (tab completion) for bash, zsh and fish in completion/
- Fixed exec command on systems where /etc/resolv.conf is a symlink (e.g. systemd-resolved on Fedora): bubblewrap cannot mount onto a symlink, so the jail's resolv.conf is now mapped onto the symlink's target
- Fixed exec command losing quoting of command-line arguments and added support for numeric UIDs (sudo needs "#<uid>")
- Fixed generate-cmd-service losing quoting of arguments in the generated ExecStart line
- The namespace resolv.conf is now always created (empty if the config has no DNS= line)
* Wed Apr 22 2026 Stephan Hegemann <stephanhegemann@pm.me> - 1.1.1-1
- Added instructions for usage with Quadlets
- Fixed typos
* Thu Aug 21 2025 Stephan Hegemann <stephanhegemann@pm.me> - 1.1.0-1
- Resolved rpmlint warning (description-line-too-long)
- Made improvements to resolve "shellcheck -s sh" warnings
* Sat Aug 16 2025 Stephan Hegemann <stephanhegemann@pm.me> - 1.0.0-1
- Now ready for RPM packaging
* Sat Jan 11 2025 Stephan Hegemann <stephanhegemann@pm.me> - 0.1.1-1
- Initial package
