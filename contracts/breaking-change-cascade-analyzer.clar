;; Breaking Change Cascade Analyzer Contract
;; Predicts how many hours you'll lose when one package updates
;; Tracks breaking changes and their cascading effects through dependency chains

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-unauthorized (err u204))

;; Time loss multipliers (in hours)
(define-constant base-time-loss u2)
(define-constant cascade-multiplier u3)
(define-constant critical-package-multiplier u5)

;; Data Variables
(define-data-var total-breaking-changes uint u0)
(define-data-var total-hours-lost uint u0)
(define-data-var average-cascade-depth uint u0)
(define-data-var contract-enabled bool true)

;; Data Maps
(define-map breaking-changes
  { package-name: (string-ascii 64), version-from: (string-ascii 16), version-to: (string-ascii 16) }
  {
    cascade-depth: uint,
    hours-lost: uint,
    affected-packages: uint,
    severity-score: uint,
    reported-by: principal,
    timestamp: uint,
    resolution-status: bool
  }
)

(define-map package-history
  { package-name: (string-ascii 64) }
  {
    total-breaking-changes: uint,
    total-hours-lost: uint,
    average-cascade-depth: uint,
    risk-score: uint,
    last-breaking-change: uint
  }
)

(define-map dependency-chains
  { parent-package: (string-ascii 64), child-package: (string-ascii 64) }
  {
    chain-level: uint,
    last-updated: uint,
    times-broken: uint
  }
)

(define-map user-reports
  { reporter: principal }
  {
    total-reports: uint,
    accurate-predictions: uint,
    reputation: uint
  }
)

;; Private Functions

(define-private (calculate-severity (cascade-depth uint) (hours uint))
  (let
    (
      (base-severity (* cascade-depth u10))
      (time-factor (/ hours u2))
    )
    (+ base-severity time-factor)
  )
)

(define-private (update-package-history (package-name (string-ascii 64)) (cascade uint) (hours uint))
  (let
    (
      (current-history (default-to
        { total-breaking-changes: u0, total-hours-lost: u0, average-cascade-depth: u0, risk-score: u0, last-breaking-change: u0 }
        (map-get? package-history { package-name: package-name })
      ))
      (new-total-changes (+ (get total-breaking-changes current-history) u1))
      (new-total-hours (+ (get total-hours-lost current-history) hours))
      (new-avg-cascade (/ (+ (* (get average-cascade-depth current-history) (get total-breaking-changes current-history)) cascade) new-total-changes))
    )
    (map-set package-history
      { package-name: package-name }
      {
        total-breaking-changes: new-total-changes,
        total-hours-lost: new-total-hours,
        average-cascade-depth: new-avg-cascade,
        risk-score: (calculate-risk-score new-total-changes new-avg-cascade),
        last-breaking-change: stacks-block-height
      }
    )
  )
)

(define-private (calculate-risk-score (total-changes uint) (avg-cascade uint))
  (let
    (
      (change-factor (* total-changes u5))
      (cascade-factor (* avg-cascade u10))
    )
    (+ change-factor cascade-factor)
  )
)

(define-private (update-user-reputation (reporter principal) (accurate bool))
  (let
    (
      (current-stats (default-to
        { total-reports: u0, accurate-predictions: u0, reputation: u0 }
        (map-get? user-reports { reporter: reporter })
      ))
      (new-total (+ (get total-reports current-stats) u1))
      (new-accurate (if accurate (+ (get accurate-predictions current-stats) u1) (get accurate-predictions current-stats)))
    )
    (map-set user-reports
      { reporter: reporter }
      {
        total-reports: new-total,
        accurate-predictions: new-accurate,
        reputation: (if (> new-total u0) (/ (* new-accurate u100) new-total) u0)
      }
    )
  )
)

;; Public Functions

(define-public (record-breaking-change 
  (package-name (string-ascii 64)) 
  (version-from (string-ascii 16))
  (version-to (string-ascii 16))
  (cascade-depth uint)
  (hours-lost uint))
  (let
    (
      (severity (calculate-severity cascade-depth hours-lost))
      (affected-pkgs (* cascade-depth u2))
    )
    (asserts! (var-get contract-enabled) (err u205))
    (asserts! (> cascade-depth u0) err-invalid-input)
    (asserts! (> hours-lost u0) err-invalid-input)
    
    (map-set breaking-changes
      { package-name: package-name, version-from: version-from, version-to: version-to }
      {
        cascade-depth: cascade-depth,
        hours-lost: hours-lost,
        affected-packages: affected-pkgs,
        severity-score: severity,
        reported-by: tx-sender,
        timestamp: stacks-block-height,
        resolution-status: false
      }
    )
    
    (update-package-history package-name cascade-depth hours-lost)
    (update-user-reputation tx-sender true)
    
    (var-set total-breaking-changes (+ (var-get total-breaking-changes) u1))
    (var-set total-hours-lost (+ (var-get total-hours-lost) hours-lost))
    
    (ok severity)
  )
)

(define-public (add-dependency-chain 
  (parent (string-ascii 64)) 
  (child (string-ascii 64)) 
  (level uint))
  (begin
    (asserts! (var-get contract-enabled) (err u205))
    (asserts! (> level u0) err-invalid-input)
    
    (map-set dependency-chains
      { parent-package: parent, child-package: child }
      {
        chain-level: level,
        last-updated: stacks-block-height,
        times-broken: u0
      }
    )
    (ok true)
  )
)

(define-public (mark-resolved 
  (package-name (string-ascii 64))
  (version-from (string-ascii 16))
  (version-to (string-ascii 16)))
  (let
    (
      (change (unwrap! (map-get? breaking-changes 
        { package-name: package-name, version-from: version-from, version-to: version-to }) 
        err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get reported-by change)) (is-eq tx-sender contract-owner)) err-unauthorized)
    
    (map-set breaking-changes
      { package-name: package-name, version-from: version-from, version-to: version-to }
      (merge change { resolution-status: true })
    )
    (ok true)
  )
)

(define-public (toggle-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-enabled (not (var-get contract-enabled)))
    (ok (var-get contract-enabled))
  )
)

;; Read-only Functions

(define-read-only (predict-impact (package-name (string-ascii 64)) (cascade-depth uint))
  (let
    (
      (history (map-get? package-history { package-name: package-name }))
      (base-hours (* cascade-depth base-time-loss cascade-multiplier))
    )
    (ok (match history
      pkg-history 
        (let
          (
            (risk-multiplier (+ u1 (/ (get risk-score pkg-history) u100)))
          )
          (* base-hours risk-multiplier)
        )
      base-hours
    ))
  )
)

(define-read-only (get-breaking-change 
  (package-name (string-ascii 64))
  (version-from (string-ascii 16))
  (version-to (string-ascii 16)))
  (ok (map-get? breaking-changes { package-name: package-name, version-from: version-from, version-to: version-to }))
)

(define-read-only (get-package-history (package-name (string-ascii 64)))
  (ok (map-get? package-history { package-name: package-name }))
)

(define-read-only (get-cascade-depth (package-name (string-ascii 64)))
  (match (map-get? package-history { package-name: package-name })
    history (ok (get average-cascade-depth history))
    err-not-found
  )
)

(define-read-only (get-risk-score (package-name (string-ascii 64)))
  (match (map-get? package-history { package-name: package-name })
    history (ok (get risk-score history))
    err-not-found
  )
)

(define-read-only (get-dependency-chain 
  (parent (string-ascii 64))
  (child (string-ascii 64)))
  (ok (map-get? dependency-chains { parent-package: parent, child-package: child }))
)

(define-read-only (get-user-reputation (reporter principal))
  (ok (map-get? user-reports { reporter: reporter }))
)

(define-read-only (get-total-statistics)
  (ok {
    total-changes: (var-get total-breaking-changes),
    total-hours: (var-get total-hours-lost),
    average-hours: (if (> (var-get total-breaking-changes) u0)
                      (/ (var-get total-hours-lost) (var-get total-breaking-changes))
                      u0),
    contract-enabled: (var-get contract-enabled)
  })
)

(define-read-only (is-high-risk (package-name (string-ascii 64)))
  (match (map-get? package-history { package-name: package-name })
    history (ok (> (get risk-score history) u50))
    (ok false)
  )
)

(define-read-only (estimate-cascade-time (cascade-depth uint))
  (ok (* cascade-depth base-time-loss cascade-multiplier))
)

;; Initialize contract
(begin
  (var-set contract-enabled true)
)

;; title: breaking-change-cascade-analyzer
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

