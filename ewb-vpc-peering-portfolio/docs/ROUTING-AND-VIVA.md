# Routing logic and viva preparation

## Packet path: App-A to App-B

1. App-A (`10.10.2.10`) sends traffic to `10.20.1.10`.
2. App-A's subnet is associated with `ewb-rt-a-private`.
3. That route table has `10.20.0.0/16` targeting the active VPC peering connection.
4. App-B's security group permits ICMP Echo Request from `10.10.2.10/32`.
5. App-B replies to `10.10.2.10`.
6. App-B's subnet route table has `10.10.0.0/16` targeting the same peering connection.
7. App-A's security group permits the Echo Request from App-B; stateful security groups allow response traffic for an allowed flow.

## Packet path: laptop to App-B SSH

1. Laptop connects to the bastion's public IPv4 over TCP 22.
2. Bastion security group allows TCP 22 only from the student's current public IPv4 `/32`.
3. SSH ProxyJump opens a second SSH connection from the bastion to `10.20.1.10`.
4. The public subnet route table has `10.20.0.0/16` via peering.
5. App-B permits TCP 22 from bastion private IP `10.10.1.10/32`.
6. VPC B's return route to `10.10.0.0/16` sends response traffic over peering.

## Viva questions and concise answers

**Why must VPC CIDRs not overlap?**  
Peering needs unambiguous destination ranges. Overlapping VPC CIDRs prevent a valid peering route design.

**Why is a return route required?**  
IP communication is bidirectional. The destination must know how to route response packets back to the source VPC.

**Why does App-B see the bastion private IP as the SSH source?**  
ProxyJump makes the bastion initiate a separate TCP connection to App-B. App-B sees the source address of that connection: `10.10.1.10`.

**Does Active peering guarantee ping?**  
No. Both route tables, subnet associations, security groups, NACLs and host-level firewalls must also allow the traffic.

**Can VPC B use VPC A's Internet Gateway through peering?**  
No. VPC peering does not provide transitive routing or shared Internet Gateway access.

**Is peering transitive?**  
No. A-B and A-C do not create B-C connectivity.

**Why is there a peering route in the public subnet route table?**  
The bastion lives in the public subnet. When it initiates SSH to App-B, that subnet's route table must direct VPC B traffic to the peering connection.

**Why use `/32` security-group sources?**  
A `/32` limits the rule to one IPv4 host instead of a broad subnet or the entire Internet.
