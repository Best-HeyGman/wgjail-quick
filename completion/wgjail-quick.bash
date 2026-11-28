# bash completion for wgjail-quick
# SPDX-License-Identifier: GPL-3.0-or-later
# © 2026 Stephan Hegemann
#
# Install to /usr/share/bash-completion/completions/wgjail-quick
# (bash-completion loads every file in that directory automatically for the
# command named like the file). The script also works when sourced manually.

_wgjail_quick_commands='up down exec portforward generate-jail-service generate-cmd-service generate-portforward-service chain-up chain-down generate-chain-service generate-chain-cmd-service generate-chain-portforward-service list'

# Complete a [ CONFIG_FILE | INTERFACE ] argument:
# - if the current word looks like a path, offer directories and *.conf files below it
# - otherwise also offer the interface names from /etc/wireguard (basename without .conf)
_wgjail_quick_config_arg () {
	local cur=$1 f name
	local -a entries
	while IFS= read -r f
	do
		entries+=("$f")
	done < <(compgen -f -- "$cur")

	COMPREPLY=()
	for f in "${entries[@]}"
	do
		if [ -d "$f" ] || [ "${f##*.}" = conf ]
		then
			COMPREPLY+=("$f")
		fi
	done

	if [[ $cur != */* ]]
	then
		for f in /etc/wireguard/*.conf
		do
			if [ -e "$f" ]
			then
				name=${f##*/}
				name=${name%.conf}
				if [[ $name == "$cur"* ]]
				then
					COMPREPLY+=("$name")
				fi
			fi
		done
	fi
}

# Complete a [ CONFIG_FILE | INTERFACE | CHAIN_CONFIG_FILE ] argument (for exec and
# portforward): directories, *.conf and *.chain files below the path, plus the interface
# names from /etc/wireguard
_wgjail_quick_config_or_chain_arg () {
	local cur=$1 f name
	local -a entries
	while IFS= read -r f
	do
		entries+=("$f")
	done < <(compgen -f -- "$cur")

	COMPREPLY=()
	for f in "${entries[@]}"
	do
		if [ -d "$f" ] || [ "${f##*.}" = conf ] || [ "${f##*.}" = chain ]
		then
			COMPREPLY+=("$f")
		fi
	done

	if [[ $cur != */* ]]
	then
		for f in /etc/wireguard/*.conf
		do
			if [ -e "$f" ]
			then
				name=${f##*/}
				name=${name%.conf}
				if [[ $name == "$cur"* ]]
				then
					COMPREPLY+=("$name")
				fi
			fi
		done
	fi
}

# Complete a CHAIN_CONFIG_FILE argument: directories and *.chain files
_wgjail_quick_chain_arg () {
	local cur=$1 f
	local -a entries
	while IFS= read -r f
	do
		entries+=("$f")
	done < <(compgen -f -- "$cur")

	COMPREPLY=()
	for f in "${entries[@]}"
	do
		if [ -d "$f" ] || [ "${f##*.}" = chain ]
		then
			COMPREPLY+=("$f")
		fi
	done
}

# Complete a USERNAME argument: all users from /etc/passwd
_wgjail_quick_user_arg () {
	local cur=$1 user
	local -a users
	while IFS=: read -r user _
	do
		users+=("$user")
	done < /etc/passwd

	COMPREPLY=( $(compgen -W "${users[*]}" -- "$cur") )
}

# Complete a LISTEN_ADDRESS argument: common wildcard/loopback addresses plus
# the host's own IP addresses
_wgjail_quick_address_arg () {
	local cur=$1 addr
	local -a addrs=(0.0.0.0 127.0.0.1 :: ::1)
	while IFS= read -r addr
	do
		addrs+=("$addr")
	done < <(ip -o addr show 2> /dev/null | awk '{print $4}' | cut -d/ -f1)

	COMPREPLY=( $(compgen -W "${addrs[*]}" -- "$cur") )
}

# Complete a CMD argument: executable command names
_wgjail_quick_cmd_arg () {
	local cur=$1
	COMPREPLY=( $(compgen -c -- "$cur") )
}

_wgjail_quick () {
	local cur cmd
	cur=${COMP_WORDS[COMP_CWORD]}
	cmd=${COMP_WORDS[1]}

	if [ "$COMP_CWORD" -eq 1 ]
	then
		COMPREPLY=( $(compgen -W "$_wgjail_quick_commands" -- "$cur") )
		return 0
	fi

	case "$cmd" in
		up|down|generate-jail-service)
			if [ "$COMP_CWORD" -eq 2 ]
			then
				_wgjail_quick_config_arg "$cur"
			fi
			;;
		exec)
			case "$COMP_CWORD" in
				2) _wgjail_quick_config_or_chain_arg "$cur" ;;
				3) _wgjail_quick_user_arg "$cur" ;;
				4) _wgjail_quick_cmd_arg "$cur" ;;
			esac
			;;
		portforward)
			case "$COMP_CWORD" in
				2) _wgjail_quick_config_or_chain_arg "$cur" ;;
				3) _wgjail_quick_address_arg "$cur" ;;
			esac
			;;
		generate-portforward-service)
			case "$COMP_CWORD" in
				2) _wgjail_quick_config_arg "$cur" ;;
				3) _wgjail_quick_address_arg "$cur" ;;
			esac
			;;
		generate-cmd-service)
			case "$COMP_CWORD" in
				2) _wgjail_quick_config_arg "$cur" ;;
				3) _wgjail_quick_cmd_arg "$cur" ;;
			esac
			;;
		generate-chain-cmd-service)
			case "$COMP_CWORD" in
				2) _wgjail_quick_chain_arg "$cur" ;;
				3) _wgjail_quick_cmd_arg "$cur" ;;
			esac
			;;
		generate-chain-portforward-service)
			case "$COMP_CWORD" in
				2) _wgjail_quick_chain_arg "$cur" ;;
				3) _wgjail_quick_address_arg "$cur" ;;
			esac
			;;
		chain-up|chain-down|generate-chain-service)
			if [ "$COMP_CWORD" -eq 2 ]
			then
				_wgjail_quick_chain_arg "$cur"
			fi
			;;
		list)
			# takes no arguments
			;;
	esac
	return 0
}

complete -F _wgjail_quick wgjail-quick
