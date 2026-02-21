;; Package JSON Bloat Coefficient Contract
;; Tracks dependencies added for single functions you could've written in 10 lines
;; Calculates bloat coefficient and provides analytics on dependency overhead

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-zero-division (err u104))

;; Data Variables
(define-data-var total-dependencies uint u0)
(define-data-var total-bloat-score uint u0)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map dependencies
  { package-name: (string-ascii 64) }
  {
    lines-could-have-written: uint,
    dependency-size-kb: uint,
    bloat-coefficient: uint,
    timestamp: uint,
    added-by: principal,
    times-referenced: uint
  }
)

(define-map user-contributions
  { user: principal }
  { 
    total-entries: uint,
    total-bloat-added: uint,
    reputation-score: uint
  }
)

(define-map bloat-statistics
  { stat-type: (string-ascii 32) }
  { value: uint }
)

;; Private Functions

(define-private (calculate-bloat-coefficient (lines uint) (size uint))
  (if (is-eq lines u0)
    u0
    (/ (* size u100) lines)
  )
)

(define-private (update-user-stats (user principal) (bloat uint))
  (let
    (
      (current-stats (default-to 
        { total-entries: u0, total-bloat-added: u0, reputation-score: u0 }
        (map-get? user-contributions { user: user })
      ))
    )
    (map-set user-contributions
      { user: user }
      {
        total-entries: (+ (get total-entries current-stats) u1),
        total-bloat-added: (+ (get total-bloat-added current-stats) bloat),
        reputation-score: (+ (get total-entries current-stats) u1)
      }
    )
  )
)

(define-private (update-bloat-stats (bloat uint))
  (begin
    (var-set total-bloat-score (+ (var-get total-bloat-score) bloat))
    (map-set bloat-statistics
      { stat-type: "average-bloat" }
      { value: (if (> (var-get total-dependencies) u0)
                  (/ (var-get total-bloat-score) (var-get total-dependencies))
                  u0)
      }
    )
    true
  )
)

;; Public Functions

(define-public (add-dependency (package-name (string-ascii 64)) (lines uint) (size uint))
  (let
    (
      (bloat (calculate-bloat-coefficient lines size))
    )
    (asserts! (not (var-get contract-paused)) (err u105))
    (asserts! (> lines u0) err-invalid-input)
    (asserts! (> size u0) err-invalid-input)
    (asserts! (is-none (map-get? dependencies { package-name: package-name })) err-already-exists)
    
    (map-set dependencies
      { package-name: package-name }
      {
        lines-could-have-written: lines,
        dependency-size-kb: size,
        bloat-coefficient: bloat,
        timestamp: stacks-block-height,
        added-by: tx-sender,
        times-referenced: u0
      }
    )
    
    (var-set total-dependencies (+ (var-get total-dependencies) u1))
    (update-user-stats tx-sender bloat)
    (update-bloat-stats bloat)
    
    (ok bloat)
  )
)

(define-public (update-dependency-reference (package-name (string-ascii 64)))
  (let
    (
      (dependency (unwrap! (map-get? dependencies { package-name: package-name }) err-not-found))
    )
    (map-set dependencies
      { package-name: package-name }
      (merge dependency { times-referenced: (+ (get times-referenced dependency) u1) })
    )
    (ok true)
  )
)

(define-public (remove-dependency (package-name (string-ascii 64)))
  (let
    (
      (dependency (unwrap! (map-get? dependencies { package-name: package-name }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get added-by dependency)) err-owner-only)
    
    (map-delete dependencies { package-name: package-name })
    (var-set total-dependencies (- (var-get total-dependencies) u1))
    (var-set total-bloat-score (- (var-get total-bloat-score) (get bloat-coefficient dependency)))
    
    (ok true)
  )
)

(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; Read-only Functions

(define-read-only (get-dependency (package-name (string-ascii 64)))
  (ok (map-get? dependencies { package-name: package-name }))
)

(define-read-only (get-bloat-coefficient (package-name (string-ascii 64)))
  (match (map-get? dependencies { package-name: package-name })
    dependency (ok (get bloat-coefficient dependency))
    err-not-found
  )
)

(define-read-only (get-total-bloat)
  (ok (var-get total-bloat-score))
)

(define-read-only (get-total-dependencies)
  (ok (var-get total-dependencies))
)

(define-read-only (get-average-bloat)
  (ok (if (> (var-get total-dependencies) u0)
        (/ (var-get total-bloat-score) (var-get total-dependencies))
        u0)
  )
)

(define-read-only (get-user-contributions (user principal))
  (ok (map-get? user-contributions { user: user }))
)

(define-read-only (is-bloat-heavy (package-name (string-ascii 64)))
  (match (map-get? dependencies { package-name: package-name })
    dependency (ok (> (get bloat-coefficient dependency) u1000))
    err-not-found
  )
)

(define-read-only (get-dependency-efficiency (package-name (string-ascii 64)))
  (match (map-get? dependencies { package-name: package-name })
    dependency (ok (/ (* (get lines-could-have-written dependency) u100) (get dependency-size-kb dependency)))
    err-not-found
  )
)

(define-read-only (get-contract-status)
  (ok {
    paused: (var-get contract-paused),
    total-deps: (var-get total-dependencies),
    total-bloat: (var-get total-bloat-score)
  })
)

(define-read-only (calculate-cost-benefit (package-name (string-ascii 64)))
  (match (map-get? dependencies { package-name: package-name })
    dependency 
      (ok {
        lines-saved: (get lines-could-have-written dependency),
        size-cost: (get dependency-size-kb dependency),
        bloat-score: (get bloat-coefficient dependency),
        worth-it: (< (get bloat-coefficient dependency) u200)
      })
    err-not-found
  )
)

;; Initialize contract
(begin
  (map-set bloat-statistics { stat-type: "average-bloat" } { value: u0 })
)

;; title: package-json-bloat-coefficient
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

