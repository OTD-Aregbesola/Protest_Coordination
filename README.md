# Protest Coordination DAO ✊🕊️

## Description

A **decentralized protocol** for transparent, anonymous, and peaceful coordination of **protest movements**.
Supports **movement creation, anonymous participation, resource pooling, safety protocols, proposals & voting, supply requests, secure communication, and emergency safeguards**.

## Installation / Deployment

```sh
clarinet check
clarinet deploy
```

## Features

* **Movements** → Create and manage decentralized protest movements
* **Anonymous Participation** → Join with hashed identity, roles, and pledges
* **Resources & Supplies** → Pool contributions, request/fulfill supplies, mint resource tokens
* **Proposals & Voting** → Voice-token powered governance for movement decisions
* **Safety Protocols** → Track safety status, medics, legal observers, and emergency plans
* **Communication Channels** → Secure encrypted communication with backups
* **Badges & Credentials** → Movement NFTs for organizers and participants
* **Emergency Controls** → Organizer & contract-owner safeguards, shutdown options

## Usage

### Movements

* `create-movement(name, cause, type, target-date, location-hash, resources)` → Create new movement
* `join-movement(movement-id, role, resources)` → Join anonymously & pledge support
* `check-in(movement-id)` → Confirm participation and earn a **movement badge NFT**

### Resources

* `contribute-resources(movement-id, stx-amount, supply-type)` → Add STX & supplies
* `request-supplies(movement-id, type, quantity, urgency)` → File supply request
* `fulfill-supply-request(request-id, resource-type)` → Fulfill and earn rewards

### Proposals & Voting

* `propose-action(movement-id, type, description, resources)` → Submit action proposal
* `vote-on-proposal(proposal-id, support)` → Cast weighted vote with **voice tokens**
* `execute-proposal(proposal-id)` → Execute approved proposal after quorum & deadline

### Safety & Emergency

* `update-safety(movement-id, status, emergency-info)` → Organizer updates safety levels
* `emergency-shutdown(movement-id)` → Owner ends movement in emergencies

### Communication

* `set-communication-channel(movement-id, primary, backup, emergency)` → Organizer defines secure channels

### Read-Only Queries

* `get-movement(id)` → Movement details
* `get-resource-pool(id)` → Resources available
* `get-proposal(id)` → Action proposal info
* `get-safety-status(id)` → Current safety level
* `check-quorum(movement-id, votes)` → Check voting quorum

---

🕊️ **Protest Coordination DAO empowers decentralized, transparent, and safe organization of peaceful demonstrations.**
