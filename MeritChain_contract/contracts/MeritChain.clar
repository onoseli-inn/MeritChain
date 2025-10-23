;; title: MeritChain
;; version: 1.0.0
;; summary: Peer acknowledgment system with transparent attribution
;; description: A decentralized system for acknowledging peer contributions with full transparency and attribution tracking

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-acknowledged (err u102))
(define-constant err-invalid-category (err u103))
(define-constant err-self-acknowledgment (err u104))
(define-constant err-invalid-message (err u105))

;; Maximum message length
(define-constant max-message-length u500)

;; data vars
(define-data-var acknowledgment-nonce uint u0)
(define-data-var contract-paused bool false)

;; data maps
;; Store acknowledgment details
(define-map acknowledgments
  uint  ;; acknowledgment-id
  {
    from: principal,
    to: principal,
    category: (string-ascii 50),
    message: (string-utf8 500),
    timestamp: uint,
    block-height: uint
  }
)

;; Track acknowledgments sent by a user
(define-map user-sent-acknowledgments
  principal
  (list 200 uint)  ;; list of acknowledgment-ids
)

;; Track acknowledgments received by a user
(define-map user-received-acknowledgments
  principal
  (list 200 uint)  ;; list of acknowledgment-ids
)

;; Track total acknowledgments per category for a user
(define-map user-category-count
  { user: principal, category: (string-ascii 50) }
  uint
)

;; Track if a specific acknowledgment already exists (prevent duplicates)
(define-map acknowledgment-exists
  { from: principal, to: principal, category: (string-ascii 50) }
  bool
)

;; private functions

;; Validate category
(define-private (is-valid-category (category (string-ascii 50)))
  (or
    (is-eq category "technical")
    (is-eq category "leadership")
    (is-eq category "collaboration")
    (is-eq category "mentorship")
    (is-eq category "innovation")
    (is-eq category "support")
    (is-eq category "communication")
    (is-eq category "other")
  )
)

;; Validate message length
(define-private (is-valid-message (message (string-utf8 500)))
  (> (len message) u0)
)

;; Add acknowledgment to user's sent list
(define-private (add-to-sent-list (user principal) (ack-id uint))
  (let
    (
      (current-list (default-to (list) (map-get? user-sent-acknowledgments user)))
    )
    (map-set user-sent-acknowledgments user (unwrap-panic (as-max-len? (append current-list ack-id) u200)))
  )
)

;; Add acknowledgment to user's received list
(define-private (add-to-received-list (user principal) (ack-id uint))
  (let
    (
      (current-list (default-to (list) (map-get? user-received-acknowledgments user)))
    )
    (map-set user-received-acknowledgments user (unwrap-panic (as-max-len? (append current-list ack-id) u200)))
  )
)

;; Increment category count for a user
(define-private (increment-category-count (user principal) (category (string-ascii 50)))
  (let
    (
      (current-count (default-to u0 (map-get? user-category-count { user: user, category: category })))
    )
    (map-set user-category-count { user: user, category: category } (+ current-count u1))
  )
)

;; public functions

;; Give an acknowledgment to a peer
(define-public (give-acknowledgment (to principal) (category (string-ascii 50)) (message (string-utf8 500)))
  (let
    (
      (sender tx-sender)
      (ack-id (var-get acknowledgment-nonce))
      (ack-key { from: sender, to: to, category: category })
    )
    ;; Validation checks
    (asserts! (not (var-get contract-paused)) (err u106))
    (asserts! (not (is-eq sender to)) err-self-acknowledgment)
    (asserts! (is-valid-category category) err-invalid-category)
    (asserts! (is-valid-message message) err-invalid-message)
    (asserts! (is-none (map-get? acknowledgment-exists ack-key)) err-already-acknowledged)

    ;; Store acknowledgment
    (map-set acknowledgments ack-id {
      from: sender,
      to: to,
      category: category,
      message: message,
      timestamp: stacks-block-height,
      block-height: stacks-block-height
    })

    ;; Mark as existing
    (map-set acknowledgment-exists ack-key true)

    ;; Update user lists
    (add-to-sent-list sender ack-id)
    (add-to-received-list to ack-id)

    ;; Increment category count
    (increment-category-count to category)

    ;; Increment nonce
    (var-set acknowledgment-nonce (+ ack-id u1))

    (ok ack-id)
  )
)

;; read only functions

;; Get acknowledgment details by ID
(define-read-only (get-acknowledgment (ack-id uint))
  (ok (map-get? acknowledgments ack-id))
)

;; Get all acknowledgments sent by a user
(define-read-only (get-sent-acknowledgments (user principal))
  (ok (default-to (list) (map-get? user-sent-acknowledgments user)))
)

;; Get all acknowledgments received by a user
(define-read-only (get-received-acknowledgments (user principal))
  (ok (default-to (list) (map-get? user-received-acknowledgments user)))
)

;; Get count of acknowledgments received for a specific category
(define-read-only (get-category-count (user principal) (category (string-ascii 50)))
  (ok (default-to u0 (map-get? user-category-count { user: user, category: category })))
)

;; Get total acknowledgments received by a user (across all categories)
(define-read-only (get-total-received (user principal))
  (ok (len (default-to (list) (map-get? user-received-acknowledgments user))))
)

;; Get total acknowledgments sent by a user
(define-read-only (get-total-sent (user principal))
  (ok (len (default-to (list) (map-get? user-sent-acknowledgments user))))
)

;; Check if acknowledgment already exists
(define-read-only (acknowledgment-already-exists (from principal) (to principal) (category (string-ascii 50)))
  (ok (default-to false (map-get? acknowledgment-exists { from: from, to: to, category: category })))
)

;; Get current acknowledgment nonce
(define-read-only (get-acknowledgment-nonce)
  (ok (var-get acknowledgment-nonce))
)

;; Check if contract is paused
(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

;; Admin functions

;; Pause/unpause contract (owner only)
(define-public (set-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused paused)
    (ok true)
  )
)
