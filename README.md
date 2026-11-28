# wgjail-quick
Wgjail-quick gives you the ability to create a "Wireguard jail," i.e., a network namespace where a program running inside that namespace can only see and use the one WireGuard connection you have given it. There are two main reasons you would want to do this:
1. For split tunneling, which means that only some of the programs on your PC shall use the WireGuard VPN, while the rest use your normal network connection.
2. To prevent a program from using your normal internet connection in case the WireGuard VPN connection is shut down or crashes (a killswitch).
  
Wgjail-quick is based on the ideas of wgjailr (https://github.com/moismailzai/wgjailr). Many thanks to Mo Ismailzai for writing wgjailr.  
So, why wgjail-quick then? Because I wanted something that:
1. Has a similar syntax to wg-quick, because people already use wg-quick and are used to that syntax.
2. Can be packaged for a Linux distribution (wgjailr can't really, because it needs some variables to be set in the script file itself).

# Dependencies
TLDR:  
`socat wireguard-tools bubblewrap`
- You need wireguard-tools.  
- If you want to forward a port into the namespace, you also need socat.
- If you want to use the exec command, you also need bubblewrap (bwrap), which is necessary to map the resolv.conf file with the IP of your WireGuard VPN's DNS server to the correct location where programs expect it (/etc/resolv.conf). Bubblewrap is not needed for a cmd-service, as systemd itself can map the resolv.conf file to the correct location. Why this added complexity? Well, I doubt you would want a DNS leak. This is why. I got your back.   
- If you want to use the exec command, you also need sudo (it is used to run the command as USERNAME inside the jail).  
- iproute (the ip command) is needed for all jail commands, but it is part of basically every Linux system.  

# Installing
## Manual Install / Uninstall
Just copy the "`wgjail-quick`" file to `/usr/bin` and make sure it is executable.  
To uninstall, just: `rm /usr/bin/wgjail-quick`

### Shell completion (tab completion)
Completion files for bash, zsh and fish are in the `completion/` directory. Copy them to the standard locations (distribution packages install them automatically):
- `completion/wgjail-quick.bash` → `/usr/share/bash-completion/completions/wgjail-quick`
- `completion/_wgjail-quick` → `/usr/share/zsh/site-functions/_wgjail-quick`
- `completion/wgjail-quick.fish` → `/usr/share/fish/vendor_completions.d/wgjail-quick.fish`

They complete the subcommands, WireGuard config files and interface names from `/etc/wireguard`, chain config files (`*.chain`), and for `exec` the username and the command to run, and for `portforward` the listen address.

## Distribution Packages
I wrote wgjail-quick with packaging for Linux distributions in mind, so please feel free to do so for whatever distribution you would like.  

### Fedora, CentOS Stream, Red Hat Enterprise Linux, AlmaLinux
I have now made a Copr repository:  
https://copr.fedorainfracloud.org/coprs/best-heygman/wgjail-quick/  

In the future, I would like to maintain the package directly in the Fedora / EPEL repositories. No timeframe for that yet.

# Usage
`wgjail-quick [ up | down ] [ CONFIG_FILE | INTERFACE ]`  
`wgjail-quick exec [ CONFIG_FILE | INTERFACE | CHAIN_CONFIG_FILE ] USERNAME CMD_LINE`  
`wgjail-quick portforward [ CONFIG_FILE | INTERFACE | CHAIN_CONFIG_FILE ] LISTEN_ADDRESS FORWARDED_PORT [ DESTINATION_PORT ]`  
`wgjail-quick generate-jail-service [ CONFIG_FILE | INTERFACE ]`  
`wgjail-quick generate-cmd-service [ CONFIG_FILE | INTERFACE ] CMD_LINE`  
`wgjail-quick generate-portforward-service [ CONFIG_FILE | INTERFACE ] LISTEN_ADDRESS FORWARDED_PORT [ DESTINATION_PORT ]`  
`wgjail-quick chain-up CHAIN_CONFIG_FILE`  
`wgjail-quick chain-down CHAIN_CONFIG_FILE`  
`wgjail-quick generate-chain-service CHAIN_CONFIG_FILE`  
`wgjail-quick generate-chain-cmd-service CHAIN_CONFIG_FILE CMD_LINE`  
`wgjail-quick generate-chain-portforward-service CHAIN_CONFIG_FILE LISTEN_ADDRESS FORWARDED_PORT [ DESTINATION_PORT ]`  
`wgjail-quick list`

CONFIG_FILE is a path to a WireGuard configuration file. Using an absolute path is a good idea.  

INTERFACE is a WireGuard config file that is in /etc/wireguard, which means you only have to write, for example, "p2p" to use the WireGuard config file /etc/wireguard/p2p.conf.

The portion of the config file's basename before the .conf is the name that will be given to:
1. the network namespace (the "WireGuard jail") and
2. the WireGuard interface inside the network namespace.

This name must match the regex `^[a-zA-Z0-9_=+.-]{1,15}$` (at most 15 characters, like a Linux interface name).

CMD_LINE is a command with command-line arguments that you want to execute in the namespace.

CHAIN_CONFIG_FILE is a path to a chain config file, e.g., mychain.chain. It is detected by its ".chain" file ending. Every line in a chain config file is the path to a WireGuard config file (or the name of a WireGuard interface in /etc/wireguard) of one hop of the chain; the path may contain spaces. The first line is the entry point (the hop closest to your PC), the last line is the exit point (the namespace your programs run in). Empty lines and comments (#) are ignored. For example:

```
/home/root/hop1.conf
hop2
hop3
```

means: PC -> hop1 -> hop2 -> hop3 -> Internet. Every hop adds another layer of WireGuard encryption, similar to how the TOR network works. The exit point (here: hop3) is the namespace your programs run in, like with any other jail. Every hop needs a unique name.

The exec and portforward commands accept a CHAIN_CONFIG_FILE in addition to CONFIG_FILE and INTERFACE; in that case they work with the exit point of the chain (the last line of the chain config file), i.e. the namespace your programs run in.

# Commands
All commands except the generate-* commands need root permissions, so use sudo for them. The generate-* commands only write a service file to the current directory and work without root.

## up
Creates a new network namespace with a WireGuard interface defined in the given config file.

## down
Removes the given network namespace.

## exec
Executes a command in the given network namespace. The namespace is given either as CONFIG_FILE / INTERFACE (the jail of that config) or as CHAIN_CONFIG_FILE (then the exit point of the chain, i.e. the last hop, is used).  
USERNAME is the username or UID of the user that shall execute the given command.

If CMD_LINE is given as one single argument, it is parsed by the shell, so quoting inside it works, e.g. `sudo wgjail-quick exec p2p myuser "echo 'Hello, World!'"`. Otherwise the arguments are used exactly as they were given.

*Note: Not every GUI program will work inside the jail: there is no connection to D-Bus and no audio. Qbittorrent wil run just fine, but Firefox for example requires D-Bus (last time I checked). If you want most GUI applications like Firefox to work somewhat, prefix the command with `dbus-run-session`, Like this: `sudo wgjail-quick exec p2p myuser dbus-run-session firefox`  
But again, you won't have audio. So, running gui applications needs more work. It's on the TODO list. So, always keep in mind that this is more of a hack and I don't consider running gui applications as "stable" or anything like that yet.*

## portforward
Forwards a port into the network namespace. The namespace is given either as CONFIG_FILE / INTERFACE (the jail of that config) or as CHAIN_CONFIG_FILE (then the port is forwarded into the exit point of the chain, i.e. the last hop). You have to specify which address to listen on and which port to forward. Use 0.0.0.0 to listen everywhere.  
Optionally, you can also define a destination port inside the network namespace that is different from the port on which the host system listens. If not given, the same port is used.

The connection is forwarded to localhost:DESTINATION_PORT inside the namespace. The listener itself runs on the host, so with 0.0.0.0 the forwarded port is reachable from your whole network; use 127.0.0.1 if only programs on your PC shall reach it.

## generate-jail-service
Generates a systemd service that creates a network namespace, like with the up command. Result will be saved to the current directory (`./wgjail-NAMESPACE.service`).  
This service will expect to find the configuration file at the same absolute path on every start. Make sure you generate the service either with the absolute path to where the config file will be permanently, or, if you plan to put the config file into '/etc/wireguard/CONFIG_FILE.conf', it is enough to give the filename before the '.conf' without any path.

## generate-cmd-service
Generates a systemd template service that starts the given command inside the given network namespace, like the exec keyword.  
When you start this service, make sure you append the username that shall run the command after the '@' symbol, e.g. '`systemctl start wgjail-NAMESPACE-CMD@myuser.service`'. Result will be saved to the current directory (`./wgjail-NAMESPACE-CMD@.service`).  
CMD will be substituted by the name of the command. The parameters will not be inserted into the filename. If you want to create multiple services for the same command, you have to rename them manually.  
The network namespace this service references must also be started via a systemd service (e.g., with a service generated by the "generate-jail-service" command), so systemd can make sure the jail already exists before it tries to execute this command inside the jail. This cmd service will bind to the jail service and will automatically be stopped if the jail service is stopped.

## generate-portforward-service
Generates a systemd template service that forwards a port into the network namespace (the WireGuard jail).  
Result will be saved to the current directory ('`wgjail-NAMESPACE-portforward-LISTEN_ADDRESS-FORWARDED_PORT.service`').  
Optionally, you can also define a destination port inside the network namespace that is different from the port on which the host system listens. If not given, the same port is used.  
The network namespace this service references must also be started via a systemd service (e.g., with a service generated by the "generate-jail-service" command), so systemd can make sure the jail already exists before it tries to execute this command inside the jail. This cmd service will bind to the jail service and will automatically be stopped if the jail service is stopped.

## chain-up
Creates the network namespaces for a whole chain of WireGuard jails, one hop per line of the given chain config file. The entry point (first line) is created like with the up command; every further hop is created inside the network namespace of the hop before it, so that the connections are routed through the whole chain, hop by hop. If something goes wrong halfway, the namespaces that were already created are cleaned up automatically, so that no half-built chain is left behind.  
Building these chains is a somewhat new addition that I integratied because I was asked if it was possible (and it is), however, at the moment, I don't use this feature personally, so it is slightly less well tested.

## chain-down
Removes the network namespaces of the whole chain, in reverse order, from the exit point to the entry point.

## generate-chain-service
Generates a systemd service that creates a chain of network namespaces, like with the chain-up command. Result will be saved to the current directory (`./wgjail-chain-CHAIN.service`).  
Like with the "generate-jail-service" command, make sure you give the absolute path to where the chain config file will be permanently.  

## generate-chain-cmd-service
Generates a systemd template service that starts the given command inside the exit point of the given chain (the last hop of the chain config file), like the exec command with a CHAIN_CONFIG_FILE does.  
When you start this service, make sure you append the username that shall run the command after the '@' symbol, e.g. '`systemctl start wgjail-chain-CHAIN-CMD@myuser.service`'. Result will be saved to the current directory (`./wgjail-chain-CHAIN-CMD@.service`).  
CMD is substituted by the name of the command, like with generate-cmd-service.  
This service binds to the chain service (wgjail-chain-CHAIN.service), so the chain must be started via a systemd service (e.g., generated by the "generate-chain-service" command), and this cmd service will automatically be stopped if the chain service is stopped.

## generate-chain-portforward-service
Generates a systemd service that forwards a port into the exit point of the given chain (the last hop of the chain config file), like the portforward command with a CHAIN_CONFIG_FILE does.  
Result will be saved to the current directory ('`wgjail-chain-CHAIN-portforward-LISTEN_ADDRESS-FORWARDED_PORT.service`').  
Optionally, you can also define a destination port inside the network namespace that is different from the port on which the host system listens. If not given, the same port is used.  
Like with generate-chain-cmd-service, this service binds to the chain service (wgjail-chain-CHAIN.service), which must therefore be started via a systemd service.

Note: If you want to generate a cmd-service or portforward-service for a hop of the chain that is not the exit point, generate it with the config file of that hop (generate-cmd-service / generate-portforward-service) and then adjust the After, Requires and BindsTo lines in the generated file so that they point to the chain service (wgjail-chain-CHAIN.service) instead of the jail service (wgjail-NAMESPACE.service).

## list
Lists the currently active wgjails.

# Usage Examples
## Temporary
If you want to, for example, just quickly torrent an ISO of Hannah Montana Linux, which is not a metaphor for something else, and you want to make sure your torrent client only uses a VPN connection and under no circumstances your normal internet connection, while the rest of your system continues as normal, you can do it this way:  
`sudo wgjail-quick up /path/to/<wireguard_config>.conf`  
`sudo wgjail-quick exec /path/to/<wireguard_config>.conf <your_username> qbittorrent`  
When you're done, close the qbittorrent window, then:  
`sudo wgjail-quick down /path/to/<wireguard_config>.conf`  
Done. Very easy.  

## Permanently via systemd services
If you now, for example, have set up a dedicated server to seed your Hannah Montana Linux ISO image, you can, with wgjail-quick, create systemd files that automatically, on boot:
1. create the WireGuard jail, then
2. start qbittorrent-nox (nox means webUI, so you can connect to your server via a web browser and use qbittorrent that way), then
3. forward a port into the WireGuard jail so you can access the web interface of qbittorrent:

`wgjail-quick generate-jail-service /path/to/<wireguard_config>.conf`  
`wgjail-quick generate-cmd-service /path/to/<wireguard_config>.conf /usr/bin/qbittorrent-nox -d --webui-port=6969`  
`wgjail-quick generate-portforward-service /path/to/<wireguard_config>.conf 0.0.0.0 6969`
 
Now you can copy these systemd files to `/etc/systemd/system` and enable them. The filenames are different depending on how you named your WireGuard conf file (just like wg-quick sets the name of the interface it creates according to the filename of the .conf file). If, for example, your WireGuard config file was named "my-wg.conf" and the username with which you want to start the qbittorrent server is "myuser", then you can copy and start the services, for example, like this:  
`sudo cp wgjail-my-wg.service wgjail-my-wg-qbittorrent-nox@.service wgjail-my-wg-portforward-0.0.0.0-6969.service /etc/systemd/system`  
`sudo systemctl enable --now wgjail-my-wg.service wgjail-my-wg-qbittorrent-nox@myuser.service wgjail-my-wg-portforward-0.0.0.0-6969.service`

## Starting a podman container in the namespace
If you want to start a container inside the network namespace, you can do it (with podman) like this:  
`sudo podman run --network ns:/var/run/netns/<NAMESPACE> ...`  
This will also automatically use the correct resolv.conf for the namespace.  

If you write a Quadlet, then adding this option is enough:  
`Network=ns:/var/run/netns/<NAMESPACE>`  
This also uses the correct resolv.conf automatically.

## Multihop (a chain of WireGuard jails)
If you want your traffic to go through two (or more) WireGuard tunnels in a row, PC -> hop1 -> hop2 -> Internet, you can do it this way. First, you create a chain config file, e.g., mychain.chain, where every line is one hop (first line = entry point, last line = exit point):
`/home/root/hop1.conf`  
`hop2`  

Then:
`sudo wgjail-quick chain-up ./mychain.chain`  
`sudo wgjail-quick exec hop2 <your_username> qbittorrent`  

You can also give the chain config file directly to exec and portforward; they detect the ".chain" ending and then work with the exit point of the chain (here: hop2):
`sudo wgjail-quick exec ./mychain.chain <your_username> qbittorrent`  

When you are done:
`sudo wgjail-quick chain-down ./mychain.chain`

For a permanent setup via systemd services, generate a service for the chain itself plus a cmd-service and a portforward-service for the exit point, all bound to the chain service:
`wgjail-quick generate-chain-service /path/to/mychain.chain`  
`wgjail-quick generate-chain-cmd-service /path/to/mychain.chain /usr/bin/qbittorrent-nox -d --webui-port=6969`  
`wgjail-quick generate-chain-portforward-service /path/to/mychain.chain 0.0.0.0 6969`

hop2 (the exit point, i.e., the last line of the chain config file) is the namespace your programs run in, like with any other jail. You can see the names of all currently active jails with `sudo wgjail-quick list`. If you want to see the chain in action, you can open the hops with tcpdump (in two terminal windows):
`sudo wgjail-quick exec hop1 root tcpdump -nn`  
`sudo wgjail-quick exec hop2 root tcpdump -nn`  

and then start a download in the exit point, e.g.:
`sudo wgjail-quick exec hop2 root curl google.com`  

and you should see the traffic flow from one hop to the next.

# Todo
- Maybe make an "exec-gui" command
	+ Some GUI applications will not work or will not work properly when started with the exec command inside a wgjail. The problems for GUI programs are:
		* No connection to D-Bus
		* Audio does not work
	+ Some applications are OK with that, like qbittorrent. Others, like Firefox, won't even start.
	+ So, I would like to keep the "exec" command the way it works right now and not pile a lot of magic on top, but adding an "exec-gui" command that does that magic would probably be a nice thing to have for many users.
- More info on containers and network namespaces, in addition to rootful podman.
	+ Does this also work with Docker?
	+ Is there a way to make it work with a rootless podman container?
	
# Misc
## Create a manpage from this readme
The manpage can be automatically created from this readme file. Just run:

`./generate-manpage.sh`

It needs pandoc installed. The script extracts the intro (as the description) and the "Dependencies," "Usage," "Commands," and "Usage Examples" sections from this readme, adds a NAME section (pandoc does not generate one itself, and without it `whatis wgjail-quick` finds nothing), and runs pandoc with the title and section metadata to create `man/wgjail-quick.8`.

## Licenses
### For the wgjail-quick documentation  
SPDX-License-Identifier: CC0-1.0+  

### For the wgjail-quick code
SPDX-License-Identifier: GPL-3.0-or-later  