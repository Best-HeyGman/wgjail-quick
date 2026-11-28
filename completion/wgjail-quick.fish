# fish completion for wgjail-quick
# SPDX-License-Identifier: GPL-3.0-or-later
# © 2026 Stephan Hegemann
#
# Install to /usr/share/fish/vendor_completions.d/wgjail-quick.fish

set -l wgj_commands up down exec portforward generate-jail-service generate-cmd-service generate-portforward-service chain-up chain-down generate-chain-service generate-chain-cmd-service generate-chain-portforward-service list

# Complete a [ CONFIG_FILE | INTERFACE ] argument:
# - path-like input: directories and *.conf files below it
# - otherwise: interface names from /etc/wireguard, local directories and *.conf files
function __wgjail_quick_config_arg
	set -l cur (commandline -ct)
	if string match -q -- '*/*' $cur
		set -l dir (string replace -r -- '[^/]*$' '' $cur)
		set -l base (string replace -r -- '.*/' '' $cur)
		for f in $dir$base*
			test -e "$f"; or continue
			if test -d "$f"
				echo "$f/"
			else if string match -qr -- '\.conf$' "$f"
				echo "$f"
			end
		end
	else
		for f in /etc/wireguard/*.conf
			if test -e "$f"
				set -l iface (basename "$f" .conf)
				if string match -q -- "$cur*" "$iface"
					echo "$iface"
				end
			end
		end
		for f in *
			test -e "$f"; or continue
			if test -d "$f"
				if string match -q -- "$cur*" "$f"
					echo "$f/"
				end
			else if string match -q -- '*.conf' "$f"
				if string match -q -- "$cur*" "$f"
					echo "$f"
				end
			end
		end
	end
end

# Complete a [ CONFIG_FILE | INTERFACE | CHAIN_CONFIG_FILE ] argument (for exec and
# portforward): interface names from /etc/wireguard, local directories, *.conf and *.chain files
function __wgjail_quick_config_or_chain_arg
	set -l cur (commandline -ct)
	if string match -q -- '*/*' $cur
		set -l dir (string replace -r -- '[^/]*$' '' $cur)
		set -l base (string replace -r -- '.*/' '' $cur)
		for f in $dir$base*
			test -e "$f"; or continue
			if test -d "$f"
				echo "$f/"
			else if string match -qr -- '\.conf$|\.chain$' "$f"
				echo "$f"
			end
		end
	else
		for f in /etc/wireguard/*.conf
			if test -e "$f"
				set -l iface (basename "$f" .conf)
				if string match -q -- "$cur*" "$iface"
					echo "$iface"
				end
			end
		end
		for f in *
			test -e "$f"; or continue
			if test -d "$f"
				if string match -q -- "$cur*" "$f"
					echo "$f/"
				end
			else if string match -q -- '*.conf' -or string match -q -- '*.chain' "$f"
				if string match -q -- "$cur*" "$f"
					echo "$f"
				end
			end
		end
	end
end

# Complete a CHAIN_CONFIG_FILE argument: directories and *.chain files
function __wgjail_quick_chain_arg
	set -l cur (commandline -ct)
	if string match -q -- '*/*' $cur
		set -l dir (string replace -r -- '[^/]*$' '' $cur)
		set -l base (string replace -r -- '.*/' '' $cur)
		for f in $dir$base*
			test -e "$f"; or continue
			if test -d "$f"
				echo "$f/"
			else if string match -qr -- '\.chain$' "$f"
				echo "$f"
			end
		end
	else
		for f in *
			test -e "$f"; or continue
			if test -d "$f"
				if string match -q -- "$cur*" "$f"
					echo "$f/"
				end
			else if string match -q -- '*.chain' "$f"
				if string match -q -- "$cur*" "$f"
					echo "$f"
				end
			end
		end
	end
end

# Complete a USERNAME argument: all users from /etc/passwd
function __wgjail_quick_user_arg
	set -l cur (commandline -ct)
	for u in (cut -d: -f1 /etc/passwd)
		if string match -q -- "$cur*" "$u"
			echo "$u"
		end
	end
end

# Complete a LISTEN_ADDRESS argument: wildcard/loopback plus the host's own IP addresses
function __wgjail_quick_address_arg
	set -l cur (commandline -ct)
	for a in 0.0.0.0 127.0.0.1 :: ::1
		if string match -q -- "$cur*" "$a"
			echo "$a"
		end
	end
	for a in (ip -o addr show 2>/dev/null | awk '{print $4}' | cut -d/ -f1)
		if string match -q -- "$cur*" "$a"
			echo "$a"
		end
	end
end

# Complete a CMD argument: executable command names found in PATH
function __wgjail_quick_cmd_arg
	set -l cur (commandline -ct)
	for dir in $PATH
		for f in $dir/*
			if test -x "$f"; and not test -d "$f"
				set -l b (basename "$f")
				if string match -q -- "$cur*" "$b"
					echo "$b"
				end
			end
		end
	end | sort -u
end

complete -c wgjail-quick -f -n '__fish_use_subcommand' -a "$wgj_commands"

# Once a subcommand is present, never fall back to file completion
# (ports, list, and extra arguments get no completion instead of random files).
# __fish_is_nth_token N is true when completing word N+1 (the current token is not counted).
complete -c wgjail-quick -f -n '__fish_seen_subcommand_from up down exec portforward generate-jail-service generate-cmd-service generate-portforward-service chain-up chain-down generate-chain-service generate-chain-cmd-service generate-chain-portforward-service list'

complete -c wgjail-quick -f -n '__fish_seen_subcommand_from up down generate-jail-service; and __fish_is_nth_token 2' -a '(__wgjail_quick_config_arg)'
complete -c wgjail-quick -f -n '__fish_seen_subcommand_from chain-up chain-down generate-chain-service generate-chain-cmd-service generate-chain-portforward-service; and __fish_is_nth_token 2' -a '(__wgjail_quick_chain_arg)'

complete -c wgjail-quick -f -n '__fish_seen_subcommand_from exec; and __fish_is_nth_token 2' -a '(__wgjail_quick_config_or_chain_arg)'
complete -c wgjail-quick -f -n '__fish_seen_subcommand_from exec; and __fish_is_nth_token 3' -a '(__wgjail_quick_user_arg)'
complete -c wgjail-quick -f -n '__fish_seen_subcommand_from exec; and __fish_is_nth_token 4' -a '(__wgjail_quick_cmd_arg)'

complete -c wgjail-quick -f -n '__fish_seen_subcommand_from portforward; and __fish_is_nth_token 2' -a '(__wgjail_quick_config_or_chain_arg)'
complete -c wgjail-quick -f -n '__fish_seen_subcommand_from portforward; and __fish_is_nth_token 3' -a '(__wgjail_quick_address_arg)'
complete -c wgjail-quick -f -n '__fish_seen_subcommand_from generate-portforward-service; and __fish_is_nth_token 2' -a '(__wgjail_quick_config_arg)'
complete -c wgjail-quick -f -n '__fish_seen_subcommand_from generate-portforward-service; and __fish_is_nth_token 3' -a '(__wgjail_quick_address_arg)'

complete -c wgjail-quick -f -n '__fish_seen_subcommand_from generate-cmd-service; and __fish_is_nth_token 2' -a '(__wgjail_quick_config_arg)'
complete -c wgjail-quick -f -n '__fish_seen_subcommand_from generate-cmd-service; and __fish_is_nth_token 3' -a '(__wgjail_quick_cmd_arg)'

complete -c wgjail-quick -f -n '__fish_seen_subcommand_from generate-chain-cmd-service; and __fish_is_nth_token 3' -a '(__wgjail_quick_cmd_arg)'
complete -c wgjail-quick -f -n '__fish_seen_subcommand_from generate-chain-portforward-service; and __fish_is_nth_token 3' -a '(__wgjail_quick_address_arg)'
