;; Protest Coordination DAO - Decentralized Demonstration Protocol
;; Transparent, decentralized coordination of peaceful protests with anonymous participation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-event-active (err u106))
(define-constant err-event-ended (err u107))
(define-constant err-vote-closed (err u108))
(define-constant err-already-voted (err u109))
(define-constant err-quorum-not-met (err u110))
(define-constant err-resource-depleted (err u111))
(define-constant err-safety-violation (err u112))

;; Protest types
(define-constant protest-march u1)
(define-constant protest-sit-in u2)
(define-constant protest-strike u3)
(define-constant protest-boycott u4)
(define-constant protest-digital u5)
(define-constant protest-art u6)

;; Safety levels
(define-constant safety-green u1)   ;; Safe
(define-constant safety-yellow u2)  ;; Caution advised
(define-constant safety-orange u3)  ;; High risk
(define-constant safety-red u4)     ;; Emergency

;; Data Variables
(define-data-var total-movements uint u0)
(define-data-var active-protests uint u0)
(define-data-var resource-pool uint u0)
(define-data-var proposal-counter uint u0)
(define-data-var request-counter uint u0)
(define-data-var quorum-percentage uint u2000) ;; 20%
(define-data-var safety-fund uint u0)
(define-data-var emergency-contacts uint u0)
(define-data-var minimum-participants uint u10)

;; Fungible tokens
(define-fungible-token voice-token)
(define-fungible-token resource-token)

;; NFTs
(define-non-fungible-token movement-badge uint)
(define-non-fungible-token organizer-credential uint)

;; Data Maps
;; Movements
(define-map movements
    uint
    {
        name: (string-ascii 100),
        cause: (string-ascii 500),
        movement-type: uint,
        target-date: uint,
        location-hash: (string-ascii 100), ;; Encrypted location
        organizer: principal,
        participants: uint,
        resources-needed: uint,
        resources-collected: uint,
        safety-status: uint,
        active: bool,
        peaceful-pledge: bool
    }
)

;; Anonymous participants
(define-map participants
    { movement-id: uint, participant-hash: (buff 32) }
    {
        joined-at: uint,
        role: (string-ascii 50),
        resources-contributed: uint,
        safety-confirmed: bool,
        checked-in: bool
    }
)

;; Resource pools
(define-map resource-pools
    uint
    {
        water-bottles: uint,
        first-aid: uint,
        legal-support: uint,
        transport: uint,
        communications: uint,
        food-supplies: uint,
        safety-equipment: uint
    }
)

;; Proposals
(define-map action-proposals
    uint
    {
        movement-id: uint,
        proposer: principal,
        action-type: (string-ascii 50),
        description: (string-ascii 500),
        required-resources: uint,
        votes-for: uint,
        votes-against: uint,
        voting-deadline: uint,
        executed: bool,
        safety-vetted: bool
    }
)

;; Voting records
(define-map proposal-votes
    { voter: principal, proposal-id: uint }
    {
        vote: bool,
        weight: uint,
        timestamp: uint
    }
)

;; Safety protocols
(define-map safety-protocols
    uint
    {
        movement-id: uint,
        legal-observers: uint,
        medics-present: uint,
        safe-zones: (list 5 (string-ascii 100)),
        emergency-plan: (string-ascii 500),
        deescalation-trained: uint,
        verified-peaceful: bool
    }
)

;; Communication channels
(define-map secure-channels
    uint
    {
        movement-id: uint,
        primary-channel: (string-ascii 100),
        backup-channel: (string-ascii 100),
        emergency-broadcast: (string-ascii 100),
        encrypted: bool,
        moderators: uint
    }
)

;; Supply requests
(define-map supply-requests
    uint
    {
        movement-id: uint,
        requested-by-hash: (buff 32),
        supply-type: (string-ascii 50),
        quantity: uint,
        urgency: uint,
        fulfilled: bool,
        fulfiller: (optional principal)
    }
)

;; Read-only functions
(define-read-only (get-movement (movement-id uint))
    (map-get? movements movement-id)
)

(define-read-only (get-resource-pool (movement-id uint))
    (map-get? resource-pools movement-id)
)

(define-read-only (get-proposal (proposal-id uint))
    (map-get? action-proposals proposal-id)
)

(define-read-only (get-safety-status (movement-id uint))
    (default-to safety-green 
        (get safety-status (map-get? movements movement-id)))
)

(define-read-only (check-quorum (movement-id uint) (votes uint))
    (let
        (
            (movement (unwrap! (get-movement movement-id) (ok false)))
            (required-votes (/ (* (get participants movement) (var-get quorum-percentage)) u10000))
        )
        (ok (>= votes required-votes))
    )
)

;; Private functions
(define-private (hash-participant (user principal) (movement-id uint))
    (sha256 (concat (unwrap-panic (to-consensus-buff? user)) 
                    (unwrap-panic (to-consensus-buff? movement-id))))
)

(define-private (update-safety-status (movement-id uint) (new-status uint))
    (match (map-get? movements movement-id)
        movement-data (map-set movements movement-id
                        (merge movement-data { safety-status: new-status }))
        false
    )
)

(define-private (distribute-resources (movement-id uint) (resource-type uint) (amount uint))
    (match (map-get? resource-pools movement-id)
        pool-data (map-set resource-pools movement-id
                    (merge pool-data {
                        water-bottles: (if (is-eq resource-type u1)
                                         (+ (get water-bottles pool-data) amount)
                                         (get water-bottles pool-data)),
                        first-aid: (if (is-eq resource-type u2)
                                    (+ (get first-aid pool-data) amount)
                                    (get first-aid pool-data)),
                        legal-support: (if (is-eq resource-type u3)
                                        (+ (get legal-support pool-data) amount)
                                        (get legal-support pool-data)),
                        transport: (if (is-eq resource-type u4)
                                    (+ (get transport pool-data) amount)
                                    (get transport pool-data)),
                        communications: (if (is-eq resource-type u5)
                                         (+ (get communications pool-data) amount)
                                         (get communications pool-data)),
                        food-supplies: (if (is-eq resource-type u6)
                                        (+ (get food-supplies pool-data) amount)
                                        (get food-supplies pool-data)),
                        safety-equipment: (if (is-eq resource-type u7)
                                           (+ (get safety-equipment pool-data) amount)
                                           (get safety-equipment pool-data))
                    }))
        false
    )
)

;; Public functions

;; Create new movement
(define-public (create-movement
    (name (string-ascii 100))
    (cause (string-ascii 500))
    (movement-type uint)
    (target-date uint)
    (location-hash (string-ascii 100))
    (resources-needed uint))
    (let
        (
            (movement-id (+ (var-get total-movements) u1))
        )
        ;; Create movement
        (map-set movements movement-id {
            name: name,
            cause: cause,
            movement-type: movement-type,
            target-date: target-date,
            location-hash: location-hash,
            organizer: tx-sender,
            participants: u1,
            resources-needed: resources-needed,
            resources-collected: u0,
            safety-status: safety-green,
            active: true,
            peaceful-pledge: true
        })
        
        ;; Initialize resource pool
        (map-set resource-pools movement-id {
            water-bottles: u0,
            first-aid: u0,
            legal-support: u0,
            transport: u0,
            communications: u0,
            food-supplies: u0,
            safety-equipment: u0
        })
        
        ;; Initialize safety protocol
        (map-set safety-protocols movement-id {
            movement-id: movement-id,
            legal-observers: u0,
            medics-present: u0,
            safe-zones: (list),
            emergency-plan: "",
            deescalation-trained: u0,
            verified-peaceful: false
        })
        
        ;; Mint organizer credential
        (try! (nft-mint? organizer-credential movement-id tx-sender))
        
        ;; Mint voice tokens
        (try! (ft-mint? voice-token u1000 tx-sender))
        
        ;; Update counters
        (var-set total-movements movement-id)
        (var-set active-protests (+ (var-get active-protests) u1))
        
        (ok movement-id)
    )
)

;; Join movement anonymously
(define-public (join-movement 
    (movement-id uint)
    (role (string-ascii 50))
    (resources-pledge uint))
    (let
        (
            (movement (unwrap! (get-movement movement-id) err-not-found))
            (participant-hash (hash-participant tx-sender movement-id))
        )
        ;; Validations
        (asserts! (get active movement) err-event-ended)
        (asserts! (get peaceful-pledge movement) err-safety-violation)
        
        ;; Record participation
        (map-set participants
            { movement-id: movement-id, participant-hash: participant-hash }
            {
                joined-at: stacks-block-height,
                role: role,
                resources-contributed: resources-pledge,
                safety-confirmed: true,
                checked-in: false
            }
        )
        
        ;; Update movement
        (map-set movements movement-id
            (merge movement {
                participants: (+ (get participants movement) u1),
                resources-collected: (+ (get resources-collected movement) resources-pledge)
            })
        )
        
        ;; Mint participation tokens
        (try! (ft-mint? voice-token u100 tx-sender))
        
        (ok participant-hash)
    )
)

;; Contribute resources
(define-public (contribute-resources
    (movement-id uint)
    (stx-amount uint)
    (supply-type (string-ascii 50)))
    (let
        (
            (movement (unwrap! (get-movement movement-id) err-not-found))
        )
        ;; Transfer STX to resource pool
        (try! (stx-transfer? stx-amount tx-sender (as-contract tx-sender)))
        
        ;; Update resource pool
        (var-set resource-pool (+ (var-get resource-pool) stx-amount))
        
        ;; Update movement resources
        (map-set movements movement-id
            (merge movement {
                resources-collected: (+ (get resources-collected movement) stx-amount)
            })
        )
        
        ;; Mint resource tokens
        (try! (ft-mint? resource-token stx-amount tx-sender))
        
        (ok true)
    )
)

;; Create action proposal
(define-public (propose-action
    (movement-id uint)
    (action-type (string-ascii 50))
    (description (string-ascii 500))
    (required-resources uint))
    (let
        (
            (movement (unwrap! (get-movement movement-id) err-not-found))
            (proposal-id (var-get proposal-counter))
        )
        ;; Create proposal
        (map-set action-proposals proposal-id {
            movement-id: movement-id,
            proposer: tx-sender,
            action-type: action-type,
            description: description,
            required-resources: required-resources,
            votes-for: u0,
            votes-against: u0,
            voting-deadline: (+ stacks-block-height u432), ;; ~3 days
            executed: false,
            safety-vetted: false
        })
        
        ;; Update proposal counter
        (var-set proposal-counter (+ proposal-id u1))
        
        (ok proposal-id)
    )
)

;; Vote on proposal
(define-public (vote-on-proposal (proposal-id uint) (support bool))
    (let
        (
            (proposal (unwrap! (get-proposal proposal-id) err-not-found))
            (vote-weight (ft-get-balance voice-token tx-sender))
        )
        ;; Validations
        (asserts! (< stacks-block-height (get voting-deadline proposal)) err-vote-closed)
        (asserts! (is-none (map-get? proposal-votes 
                          { voter: tx-sender, proposal-id: proposal-id }))
                 err-already-voted)
        
        ;; Record vote
        (map-set proposal-votes
            { voter: tx-sender, proposal-id: proposal-id }
            {
                vote: support,
                weight: vote-weight,
                timestamp: stacks-block-height
            }
        )
        
        ;; Update proposal
        (map-set action-proposals proposal-id
            (merge proposal {
                votes-for: (if support 
                            (+ (get votes-for proposal) vote-weight)
                            (get votes-for proposal)),
                votes-against: (if support
                               (get votes-against proposal)
                               (+ (get votes-against proposal) vote-weight))
            })
        )
        
        (ok true)
    )
)

;; Request supplies
(define-public (request-supplies
    (movement-id uint)
    (supply-type (string-ascii 50))
    (quantity uint)
    (urgency uint))
    (let
        (
            (movement (unwrap! (get-movement movement-id) err-not-found))
            (request-id (var-get request-counter))
            (requester-hash (hash-participant tx-sender movement-id))
        )
        ;; Create request
        (map-set supply-requests request-id {
            movement-id: movement-id,
            requested-by-hash: requester-hash,
            supply-type: supply-type,
            quantity: quantity,
            urgency: urgency,
            fulfilled: false,
            fulfiller: none
        })
        
        ;; Update request counter
        (var-set request-counter (+ request-id u1))
        
        (ok request-id)
    )
)

;; Fulfill supply request
(define-public (fulfill-supply-request (request-id uint) (resource-type uint))
    (let
        (
            (request (unwrap! (map-get? supply-requests request-id) err-not-found))
            (movement-id (get movement-id request))
        )
        ;; Validations
        (asserts! (not (get fulfilled request)) err-already-exists)
        
        ;; Update request
        (map-set supply-requests request-id
            (merge request {
                fulfilled: true,
                fulfiller: (some tx-sender)
            })
        )
        
        ;; Distribute resources
        (distribute-resources movement-id resource-type (get quantity request))
        
        ;; Reward fulfiller
        (try! (ft-mint? resource-token (* (get quantity request) u10) tx-sender))
        
        (ok true)
    )
)

;; Update safety status
(define-public (update-safety (movement-id uint) (new-status uint) (emergency-info (string-ascii 500)))
    (let
        (
            (movement (unwrap! (get-movement movement-id) err-not-found))
            (safety (unwrap! (map-get? safety-protocols movement-id) err-not-found))
        )
        ;; Only organizer can update safety status
        (asserts! (is-eq tx-sender (get organizer movement)) err-unauthorized)
        
        ;; Update safety status
        (update-safety-status movement-id new-status)
        
        ;; Update emergency plan if needed
        (if (is-eq new-status safety-red)
            (map-set safety-protocols movement-id
                (merge safety { emergency-plan: emergency-info }))
            true
        )
        
        (ok true)
    )
)

;; Check in at event
(define-public (check-in (movement-id uint))
    (let
        (
            (movement (unwrap! (get-movement movement-id) err-not-found))
            (participant-hash (hash-participant tx-sender movement-id))
            (participant-data (map-get? participants 
                             { movement-id: movement-id, participant-hash: participant-hash }))
        )
        ;; Validate participant
        (asserts! (is-some participant-data) err-not-found)
        
        ;; Update check-in status
        (map-set participants
            { movement-id: movement-id, participant-hash: participant-hash }
            (merge (unwrap! participant-data err-not-found) { checked-in: true })
        )
        
        ;; Mint movement badge
        (try! (nft-mint? movement-badge movement-id tx-sender))
        
        (ok true)
    )
)

;; Execute approved proposal
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (get-proposal proposal-id) err-not-found))
            (movement (unwrap! (get-movement (get movement-id proposal)) err-not-found))
        )
        ;; Validations
        (asserts! (>= stacks-block-height (get voting-deadline proposal)) err-vote-closed)
        (asserts! (not (get executed proposal)) err-already-exists)
        (asserts! (> (get votes-for proposal) (get votes-against proposal)) err-quorum-not-met)
        
        ;; Check if proposal has enough support
        (asserts! (unwrap! (check-quorum (get movement-id proposal) (get votes-for proposal)) 
                          err-quorum-not-met) err-quorum-not-met)
        
        ;; Mark as executed
        (map-set action-proposals proposal-id
            (merge proposal { executed: true })
        )
        
        ;; Execute action based on type
        ;; This would contain specific logic for different action types
        
        (ok true)
    )
)

;; Emergency shutdown (owner only)
(define-public (emergency-shutdown (movement-id uint))
    (let
        (
            (movement (unwrap! (get-movement movement-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        ;; Deactivate movement
        (map-set movements movement-id
            (merge movement {
                active: false,
                safety-status: safety-red
            })
        )
        
        (var-set active-protests (- (var-get active-protests) u1))
        
        (ok true)
    )
)

;; Set communication channel (organizer only)
(define-public (set-communication-channel
    (movement-id uint)
    (primary (string-ascii 100))
    (backup (string-ascii 100))
    (emergency (string-ascii 100)))
    (let
        (
            (movement (unwrap! (get-movement movement-id) err-not-found))
        )
        ;; Only organizer can set channels
        (asserts! (is-eq tx-sender (get organizer movement)) err-unauthorized)
        
        ;; Set communication channels
        (map-set secure-channels movement-id {
            movement-id: movement-id,
            primary-channel: primary,
            backup-channel: backup,
            emergency-broadcast: emergency,
            encrypted: true,
            moderators: u1
        })
        
        (ok true)
    )
)