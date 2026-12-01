# AWS VPC Peering — Project Report

**Student:** Anshul Pandey  
**Institution:** KCC Institute of Technology and Management  
**Course / Program:** EWB Cloud Labs — AWS Networking  
**Region:** [actual AWS Region]  
**Execution date:** [date]

## 1. Abstract
[Explain the goal: private communication between two VPC workloads using VPC peering, with a bastion for administration.]

## 2. Architecture and IP plan
[Insert architecture diagram and actual CIDR plan.]

## 3. AWS resource inventory
| Resource | Name | Actual AWS ID | CIDR / private IP |
|---|---|---|---|
| VPC A | ewb-vpc-a | [ID] | 10.10.0.0/16 |
| VPC B | ewb-vpc-b | [ID] | 10.20.0.0/16 |
| Peering | ewb-a-b-peer | [pcx-ID] | Active |
| Bastion | ewb-bastion | [i-ID] | 10.10.1.10 / [public IP] |
| App-A | ewb-app-a | [i-ID] | 10.10.2.10 |
| App-B | ewb-app-b | [i-ID] | 10.20.1.10 |

## 4. Route tables and security
[Insert route table associations, routes and inbound security-group rules. Explain forward and return paths.]

## 5. Validation results
| Test | Expected | Actual result | Evidence |
|---|---|---|---|
| Baseline ping before peering | Fail / no replies | [record actual] | [filename] |
| App-A → App-B ping | Success | [record actual] | [filename] |
| App-B → App-A ping | Success | [record actual] | [filename] |
| SSH to App-B via bastion | Success | [record actual] | [filename] |
| ICMP rule removed | Fail | [record actual] | [filename] |
| ICMP rule restored | Success | [record actual] | [filename] |
| Private instance public IP | None | [record actual] | [filename] |

## 6. Troubleshooting
[Document actual issue, root cause, fix and proof.]

## 7. Learning outcomes
[Explain non-overlapping CIDRs, route tables, peering, stateful security groups, ProxyJump and non-transitivity.]

## 8. Cleanup
[Record actual destroy/cleanup actions and screenshots. Confirm billing resources.]

## 9. Conclusion
[Summarize what was built and demonstrated. Do not claim tests that were not performed.]
