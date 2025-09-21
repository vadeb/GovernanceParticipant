
;; title: GovernanceParticipant
;; version: 1.0.0
;; summary: Address reputation system for DAO governance participation scoring
;; description: This contract tracks and scores governance participation for DAO members,
;;              including proposal creation, voting activity, and delegation behaviors.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-score (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Maximum score values
(define-constant max-participation-score u1000)
(define-constant max-reputation-score u10000)

;; Score weights for different activities
(define-constant proposal-creation-weight u100)
(define-constant vote-participation-weight u10)
(define-constant delegation-weight u50)

;; data vars
;;
(define-data-var contract-active bool true)
(define-data-var total-participants uint u0)

;; data maps
;;
;; Main participant data structure
(define-map participants
  { address: principal }
  {
    reputation-score: uint,
    proposals-created: uint,
    votes-cast: uint,
    delegations-received: uint,
    delegations-given: uint,
    last-activity-block: uint,
    is-active: bool,
    join-block: uint
  }
)

;; Track proposal creation history
(define-map proposal-history
  { proposal-id: uint }
  {
    creator: principal,
    created-at-block: uint,
    status: (string-ascii 20)
  }
)

;; Track voting history
(define-map vote-history
  { voter: principal, proposal-id: uint }
  {
    vote: bool,
    voted-at-block: uint,
    weight: uint
  }
)

;; Track delegation relationships
(define-map delegations
  { delegator: principal, delegatee: principal }
  {
    delegated-at-block: uint,
    is-active: bool
  }
)

;; Activity scoring multipliers based on recency
(define-map activity-multipliers
  { blocks-ago: uint }
  { multiplier: uint }
)

;; public functions
;;

;; Initialize a new participant
(define-public (register-participant (participant principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (is-none (map-get? participants { address: participant })) err-already-exists)

    (map-set participants
      { address: participant }
      {
        reputation-score: u0,
        proposals-created: u0,
        votes-cast: u0,
        delegations-received: u0,
        delegations-given: u0,
        last-activity-block: block-height,
        is-active: true,
        join-block: block-height
      }
    )

    (var-set total-participants (+ (var-get total-participants) u1))
    (ok true)
  )
)

;; Record a new proposal creation
(define-public (record-proposal-creation (proposal-id uint) (creator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (var-get contract-active) err-unauthorized)

    (let ((participant-data (unwrap! (map-get? participants { address: creator }) err-not-found)))
      (map-set participants
        { address: creator }
        (merge participant-data
          {
            proposals-created: (+ (get proposals-created participant-data) u1),
            last-activity-block: block-height
          }
        )
      )

      (map-set proposal-history
        { proposal-id: proposal-id }
        {
          creator: creator,
          created-at-block: block-height,
          status: "active"
        }
      )

      (ok true)
    )
  )
)

;; Record a vote
(define-public (record-vote (voter principal) (proposal-id uint) (vote bool) (weight uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (var-get contract-active) err-unauthorized)

    (let ((participant-data (unwrap! (map-get? participants { address: voter }) err-not-found)))
      (map-set participants
        { address: voter }
        (merge participant-data
          {
            votes-cast: (+ (get votes-cast participant-data) u1),
            last-activity-block: block-height
          }
        )
      )

      (map-set vote-history
        { voter: voter, proposal-id: proposal-id }
        {
          vote: vote,
          voted-at-block: block-height,
          weight: weight
        }
      )

      (ok true)
    )
  )
)

;; Record delegation
(define-public (record-delegation (delegator principal) (delegatee principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (var-get contract-active) err-unauthorized)

    (let ((delegator-data (unwrap! (map-get? participants { address: delegator }) err-not-found))
          (delegatee-data (unwrap! (map-get? participants { address: delegatee }) err-not-found)))

      ;; Update delegator
      (map-set participants
        { address: delegator }
        (merge delegator-data
          {
            delegations-given: (+ (get delegations-given delegator-data) u1),
            last-activity-block: block-height
          }
        )
      )

      ;; Update delegatee
      (map-set participants
        { address: delegatee }
        (merge delegatee-data
          {
            delegations-received: (+ (get delegations-received delegatee-data) u1),
            last-activity-block: block-height
          }
        )
      )

      ;; Record delegation relationship
      (map-set delegations
        { delegator: delegator, delegatee: delegatee }
        {
          delegated-at-block: block-height,
          is-active: true
        }
      )

      (ok true)
    )
  )
)

;; Update reputation score based on activities
(define-public (update-reputation-score (participant principal))
  (begin
    (asserts! (var-get contract-active) err-unauthorized)

    (let ((participant-data (unwrap! (map-get? participants { address: participant }) err-not-found)))
      (let ((new-score (calculate-reputation-score participant-data)))
        (map-set participants
          { address: participant }
          (merge participant-data { reputation-score: new-score })
        )
        (ok new-score)
      )
    )
  )
)

;; Admin function to deactivate a participant
(define-public (deactivate-participant (participant principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (let ((participant-data (unwrap! (map-get? participants { address: participant }) err-not-found)))
      (map-set participants
        { address: participant }
        (merge participant-data { is-active: false })
      )
      (ok true)
    )
  )
)

;; Admin function to toggle contract active state
(define-public (toggle-contract-active)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active (not (var-get contract-active)))
    (ok (var-get contract-active))
  )
)

;; read only functions
;;

;; Get participant information
(define-read-only (get-participant (address principal))
  (map-get? participants { address: address })
)

;; Get participant reputation score
(define-read-only (get-reputation-score (address principal))
  (match (map-get? participants { address: address })
    participant-data (ok (get reputation-score participant-data))
    err-not-found
  )
)

;; Check if participant is active
(define-read-only (is-participant-active (address principal))
  (match (map-get? participants { address: address })
    participant-data (get is-active participant-data)
    false
  )
)

;; Get total number of participants
(define-read-only (get-total-participants)
  (var-get total-participants)
)

;; Get contract status
(define-read-only (is-contract-active)
  (var-get contract-active)
)

;; Get proposal information
(define-read-only (get-proposal-info (proposal-id uint))
  (map-get? proposal-history { proposal-id: proposal-id })
)

;; Get vote information
(define-read-only (get-vote-info (voter principal) (proposal-id uint))
  (map-get? vote-history { voter: voter, proposal-id: proposal-id })
)

;; Get delegation information
(define-read-only (get-delegation-info (delegator principal) (delegatee principal))
  (map-get? delegations { delegator: delegator, delegatee: delegatee })
)

;; Calculate participation level based on activity
(define-read-only (get-participation-level (address principal))
  (match (map-get? participants { address: address })
    participant-data
      (let ((total-activities (+ (+ (get proposals-created participant-data)
                                   (get votes-cast participant-data))
                                 (+ (get delegations-given participant-data)
                                   (get delegations-received participant-data)))))
        (if (>= total-activities u50)
          "Expert"
          (if (>= total-activities u20)
            "Active"
            (if (>= total-activities u5)
              "Moderate"
              "Beginner"
            )
          )
        )
      )
    "Unknown"
  )
)

;; Get leaderboard of top participants by reputation
(define-read-only (get-top-participants (limit uint))
  ;; Note: This is a simplified version. In a real implementation,
  ;; you might want to maintain a sorted list or use iteration
  (ok "Leaderboard feature requires iteration - implement with off-chain indexing")
)

;; private functions
;;

;; Calculate reputation score based on various factors
(define-private (calculate-reputation-score (participant-data { reputation-score: uint, proposals-created: uint, votes-cast: uint, delegations-received: uint, delegations-given: uint, last-activity-block: uint, is-active: bool, join-block: uint }))
  (let ((proposal-score (* (get proposals-created participant-data) proposal-creation-weight))
        (vote-score (* (get votes-cast participant-data) vote-participation-weight))
        (delegation-score (* (get delegations-received participant-data) delegation-weight))
        (base-score (+ (+ proposal-score vote-score) delegation-score)))

    ;; Apply recency multiplier (more recent activity gets higher score)
    (let ((blocks-since-activity (- block-height (get last-activity-block participant-data))))
      (if (<= blocks-since-activity u1000) ;; Recent activity (within ~1000 blocks)
        (if (<= (+ base-score (/ base-score u10)) max-reputation-score)
          (+ base-score (/ base-score u10))
          max-reputation-score)
        (if (<= blocks-since-activity u10000) ;; Moderate activity
          base-score
          (if (>= (- base-score (/ base-score u10)) u1)
            (- base-score (/ base-score u10))
            u1) ;; Penalize inactivity
        )
      )
    )
  )
)

;; Calculate activity multiplier based on recency
(define-private (get-recency-multiplier (blocks-ago uint))
  (if (<= blocks-ago u1000)
    u110 ;; 10% bonus for recent activity
    (if (<= blocks-ago u10000)
      u100 ;; No bonus/penalty
      u90  ;; 10% penalty for old activity
    )
  )
)

