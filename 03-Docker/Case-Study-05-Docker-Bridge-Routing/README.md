# Advanced Docker Case Study 05: Routing Between Two Docker Bridge Networks

This case study demonstrates how to route traffic between two isolated Docker bridge networks through a dedicated Linux router container.

## Topology

![Docker bridge network routing topology](Screenshots/network-topology.png)

| Component | Docker network | IPv4 address | Role |
|---|---|---:|---|
| c01 | network1 | 172.20.0.10/24 | Client A |
| c02 | network2 | 172.30.0.10/24 | Client B |
| router1 (eth0) | network1 | 172.20.0.254/24 | Router interface 1 |
| router1 (eth1) | network2 | 172.30.0.254/24 | Router interface 2 |

| Network | Driver | Subnet |
|---|---|---|
| network1 | bridge | 172.20.0.0/24 |
| network2 | bridge | 172.30.0.0/24 |

The client containers are attached to only one network each. The router is the only container attached to both networks.

## Prerequisites

- Linux VM with Docker installed
- sudo/root access
- Basic Docker commands
- IPv4 addressing and subnetting
- Linux routing and iptables basics

## Part 1: Create the Bridge Networks

~~~bash
docker network create --driver bridge --subnet 172.20.0.0/24 network1
docker network create --driver bridge --subnet 172.30.0.0/24 network2
~~~

Verify the network names and subnet configuration:

~~~bash
docker network inspect -f '{{.Name}} | {{range .IPAM.Config}}{{.Subnet}}{{end}}' network1 network2
~~~

**Result:** Both bridge networks were created with the expected /24 subnets.


## Part 2: Deploy the Client Containers

Create one Alpine client on each network and assign the requested static IP addresses:

~~~bash
docker run -d --name c01 --network network1 --cap-add NET_ADMIN --ip 172.20.0.10 alpine sleep infinity
docker run -d --name c02 --network network2 --cap-add NET_ADMIN --ip 172.30.0.10 alpine sleep infinity
~~~

The names c01 and c02 are used for the containers called container1 and container2 in the assignment.

**Result:** c01 received 172.20.0.10 on network1, and c02 received 172.30.0.10 on network2.


## Part 3: Deploy and Connect the Router

Create the router on network1 with its first static address, NET_ADMIN capability, and IPv4 forwarding enabled:

~~~bash
docker run -itd --name router1 --network network1 --ip 172.20.0.254 --cap-add NET_ADMIN --sysctl net.ipv4.ip_forward=1 alpine
~~~

Connect the same router to network2 with its second static address:

~~~bash
docker network connect --ip 172.30.0.254 network2 router1
~~~

Check the router interfaces:

~~~bash
docker exec router1 ip addr show
~~~

The router should have 172.20.0.254/24 on eth0 and 172.30.0.254/24 on eth1.

**Result:** router1 is attached to both bridge networks, using 172.20.0.254 on network1 and 172.30.0.254 on network2.


## Part 4: Configure Static Routes on Both Clients

On c01, route the network2 subnet through the router's network1 interface:

~~~bash
docker exec c01 ip route add 172.30.0.0/24 via 172.20.0.254
~~~

On c02, route the network1 subnet through the router's network2 interface:

~~~bash
docker exec c02 ip route add 172.20.0.0/24 via 172.30.0.254
~~~

Review the routing tables:

~~~bash
docker exec c01 ip route
docker exec c02 ip route
docker exec router1 ip route
~~~

**Result:** c01 routes network2 through 172.20.0.254, c02 routes network1 through 172.30.0.254, and router1 has connected routes for both networks.


## Part 5: Enable Forwarding and Configure Firewall Rules

IPv4 forwarding is enabled when router1 is created. Verify the current value:

~~~bash
docker exec router1 sysctl net.ipv4.ip_forward
~~~

The expected value is 1.

The Alpine router image did not initially contain iptables, so install it inside the router container:

~~~bash
docker exec router1 apk add --no-cache iptables
~~~

Allow forwarding from network1 to network2 and the reverse direction:

~~~bash
docker exec router1 iptables -A FORWARD -s 172.20.0.0/24 -d 172.30.0.0/24 -j ACCEPT
docker exec router1 iptables -A FORWARD -s 172.30.0.0/24 -d 172.20.0.0/24 -j ACCEPT
~~~

Inspect the rules and chain policy:

~~~bash
docker exec router1 iptables -L FORWARD -n -v
~~~

These rules explicitly allow routed traffic between the two lab subnets. Review the displayed FORWARD chain policy as part of the isolation check; the two ACCEPT rules alone do not prove that all other forwarded traffic is denied.

**Result:** IPv4 forwarding is set to 1. The FORWARD chain shows a DROP policy and the two ACCEPT rules configured for traffic between the lab subnets.

![Static route and firewall configuration](Screenshots/static-route-and-firewall-configuration.webp)

![Routing and firewall verification](Screenshots/routing-and-firewall-verification.webp)


## Part 6: Verify Connectivity

First verify that each client can reach its local router interface:

~~~bash
docker exec c01 ping -c 4 172.20.0.254
docker exec c02 ping -c 4 172.30.0.254
~~~

**Result:** Both clients reached their local router interface successfully, with 0% packet loss.

![c02 to its local router interface](Screenshots/c02-to-router-connectivity.webp)


Before the routes were configured, c01 could not reach c02; the ping test showed 100% packet loss, confirming that the two bridge networks were initially isolated.

![Initial cross-network isolation check](Screenshots/initial-cross-network-isolation.webp)

Then test communication between the two clients in both directions:

~~~bash
docker exec c01 ping -c 4 172.30.0.10
docker exec c02 ping -c 4 172.20.0.10
~~~

**Result:** Both clients communicated across the routed networks in both directions, with 0% packet loss. The observed TTL of 63 is consistent with packets crossing one routed hop.

![Successful ping from c01 to c02](Screenshots/c01-to-c02-connectivity.webp)

![Successful ping from c02 to c01](Screenshots/c02-to-c01-connectivity.webp)


## Important Notes

- The static routes and iptables rules configured with these commands are runtime configuration inside the containers. They are not automatically persisted if the client or router containers are removed and recreated.
- The router container is dual-homed; neither client container is attached directly to both Docker networks.
- The firewall rules permit forwarding between the two specified subnets. Confirm the FORWARD chain policy and any other existing rules before claiming strict isolation from all other traffic.

## Cleanup

Remove only the containers and networks created for this case study:

~~~bash
docker rm -f c01 c02 router1
docker network rm network1 network2
~~~

This cleanup does not remove other Docker containers, networks, images, or volumes.

## What I Learned

- Creating custom Docker bridge networks with explicit subnets.
- Assigning static IP addresses to containers.
- Connecting a router container to two isolated networks.
- Enabling IPv4 forwarding inside a Linux container.
- Configuring static routes on client containers.
- Using iptables FORWARD rules to permit routed traffic.
- Verifying bidirectional connectivity across a routed path.
