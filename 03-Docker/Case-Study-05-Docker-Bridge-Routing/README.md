# Advanced Docker Case Study 05: Routing Between Two Docker Bridge Networks

This case study demonstrates how to route traffic between two isolated Docker bridge networks through a dedicated Linux router container.

## Topology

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

## Part 2: Deploy the Client Containers

Create one Alpine client on each network and assign the requested static IP addresses:

~~~bash
docker run -d --name c01 --network network1 --cap-add NET_ADMIN --ip 172.20.0.10 alpine sleep infinity
docker run -d --name c02 --network network2 --cap-add NET_ADMIN --ip 172.30.0.10 alpine sleep infinity
~~~

The names c01 and c02 are used for the containers called container1 and container2 in the assignment.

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

## Part 6: Verify Connectivity

First verify that each client can reach its local router interface:

~~~bash
docker exec c01 ping -c 4 172.20.0.254
docker exec c02 ping -c 4 172.30.0.254
~~~

Then test communication between the two clients in both directions:

~~~bash
docker exec c01 ping -c 4 172.30.0.10
docker exec c02 ping -c 4 172.20.0.10
~~~

The submitted execution log showed successful replies in both directions with 0% packet loss. The observed TTL of 63 is consistent with the packets crossing one routed hop.

## Execution Evidence

The screenshot below records the three running containers and their assigned IP addresses, IPv4 forwarding, client and router routing tables, FORWARD firewall policy and rules, client-to-router reachability, and successful bidirectional communication between the two client networks. All four ping tests show 0% packet loss.

![Case Study 05 execution evidence](Screenshots/execution-evidence.jpg)

## Verification Commands for Evidence

Run the following commands after the containers and networks are up. Capture the terminal output for the Screenshots folder.

### 1. Networks and IP addressing

~~~bash
docker network inspect -f '{{.Name}} | {{range .IPAM.Config}}{{.Subnet}}{{end}}' network1 network2
docker inspect -f '{{.Name}}{{range $name, $net := .NetworkSettings.Networks}} | {{$name}}={{$net.IPAddress}}{{end}}' c01 c02 router1
docker exec router1 ip -br addr
~~~

### 2. Forwarding, routes, and firewall

~~~bash
echo "=== IPv4 forwarding ==="
docker exec router1 sysctl net.ipv4.ip_forward
echo "=== c01 route table ==="
docker exec c01 ip route
echo "=== c02 route table ==="
docker exec c02 ip route
echo "=== router route table ==="
docker exec router1 ip route
echo "=== FORWARD firewall rules ==="
docker exec router1 iptables -L FORWARD -n -v
~~~

### 3. Connectivity in both directions

~~~bash
echo "=== c01 to router1 ==="
docker exec c01 ping -c 4 172.20.0.254
echo "=== c02 to router1 ==="
docker exec c02 ping -c 4 172.30.0.254
echo "=== c01 to c02 through router1 ==="
docker exec c01 ping -c 4 172.30.0.10
echo "=== c02 to c01 through router1 ==="
docker exec c02 ping -c 4 172.20.0.10
~~~

## Important Notes

- The static routes and iptables rules configured with these commands are runtime configuration inside the containers. They are not automatically persisted if the client or router containers are removed and recreated.
- The router container is dual-homed; neither client container is attached directly to both Docker networks.
- The firewall rules permit forwarding between the two specified subnets. Confirm the FORWARD chain policy and any other existing rules before claiming strict isolation from all other traffic.
- Evidence screenshots will be added to the Screenshots directory after the final verification commands are captured.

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
