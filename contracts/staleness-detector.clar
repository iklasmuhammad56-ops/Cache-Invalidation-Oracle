;; Staleness-Detector Contract
;; Flags ghost data haunting users by monitoring cache entry freshness
;; and detecting stale data based on configurable thresholds.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-not-stale (err u205))

;; Default staleness threshold in blocks (approximately 24 hours on Stacks)
(define-constant default-staleness-threshold u144)

;; Data Variables
(define-data-var cache-entry-counter uint u0)
(define-data-var total-stale-entries uint u0)
(define-data-var total-access-count uint u0)
(define-data-var global-staleness-threshold uint default-staleness-threshold)

;; Data Maps
;; Store cache entry tracking information
(define-map cache-entries
  { entry-id: uint }
  {
    cache-key: (string-ascii 256),
    cache-type: (string-ascii 64),
    owner: principal,
    created-at: uint,
    last-accessed: uint,
    access-count: uint,
    is-stale: bool,
    is-active: bool
  }
)

;; Store custom staleness thresholds per cache type
(define-map type-thresholds
  { cache-type: (string-ascii 64) }
  {
    threshold-blocks: uint,
    set-by: principal,
    set-at: uint
  }
)

;; Map cache keys to entry IDs for quick lookup
(define-map cache-key-index
  { key-hash: (buff 32) }
  { entry-id: uint }
)

;; Track staleness flags and their reasons
(define-map staleness-flags
  { entry-id: uint }
  {
    flagged-at: uint,
    flagged-by: principal,
    flag-reason: (string-ascii 256),
    blocks-since-access: uint
  }
)

;; Store access history metrics
(define-map access-metrics
  { entry-id: uint }
  {
    first-access: uint,
    peak-access-rate: uint,
    total-lifetime-accesses: uint,
    last-refresh: uint
  }
)

;; Track health scores for cache entries
(define-map health-scores
  { entry-id: uint }
  {
    freshness-score: uint,
    usage-score: uint,
    overall-health: uint,
    last-calculated: uint
  }
)

;; Private Functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (increment-entry-counter)
  (begin
    (var-set cache-entry-counter (+ (var-get cache-entry-counter) u1))
    (var-get cache-entry-counter)
  )
)

(define-private (calculate-blocks-since-access (last-accessed uint))
  (if (>= stacks-block-height last-accessed)
    (- stacks-block-height last-accessed)
    u0
  )
)

(define-private (get-threshold-for-type (cache-type (string-ascii 64)))
  (match (map-get? type-thresholds { cache-type: cache-type })
    threshold-info (get threshold-blocks threshold-info)
    (var-get global-staleness-threshold)
  )
)

;; Public Functions

;; Track a new cache entry
(define-public (track-cache-entry (cache-key (string-ascii 256)) (cache-type (string-ascii 64)))
  (let
    (
      (new-entry-id (increment-entry-counter))
      (key-hash (sha256 (unwrap-panic (to-consensus-buff? cache-key))))
    )
    (asserts! (> (len cache-key) u0) err-invalid-input)
    (asserts! (is-none (map-get? cache-key-index { key-hash: key-hash })) err-already-exists)
    (map-set cache-entries
      { entry-id: new-entry-id }
      {
        cache-key: cache-key,
        cache-type: cache-type,
        owner: tx-sender,
        created-at: stacks-block-height,
        last-accessed: stacks-block-height,
        access-count: u0,
        is-stale: false,
        is-active: true
      }
    )
    (map-set cache-key-index
      { key-hash: key-hash }
      { entry-id: new-entry-id }
    )
    (map-set access-metrics
      { entry-id: new-entry-id }
      {
        first-access: stacks-block-height,
        peak-access-rate: u0,
        total-lifetime-accesses: u0,
        last-refresh: stacks-block-height
      }
    )
    (ok new-entry-id)
  )
)

;; Update access time for a cache entry
(define-public (update-access-time (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? cache-entries { entry-id: entry-id }) err-not-found))
      (metrics (unwrap! (map-get? access-metrics { entry-id: entry-id }) err-not-found))
    )
    (asserts! (get is-active entry-info) err-invalid-input)
    (map-set cache-entries
      { entry-id: entry-id }
      (merge entry-info {
        last-accessed: stacks-block-height,
        access-count: (+ (get access-count entry-info) u1),
        is-stale: false
      })
    )
    (map-set access-metrics
      { entry-id: entry-id }
      (merge metrics {
        total-lifetime-accesses: (+ (get total-lifetime-accesses metrics) u1),
        last-refresh: stacks-block-height
      })
    )
    (var-set total-access-count (+ (var-get total-access-count) u1))
    (ok true)
  )
)

;; Set staleness threshold for a specific cache type
(define-public (set-type-threshold (cache-type (string-ascii 64)) (threshold-blocks uint))
  (begin
    (asserts! (> threshold-blocks u0) err-invalid-input)
    (map-set type-thresholds
      { cache-type: cache-type }
      {
        threshold-blocks: threshold-blocks,
        set-by: tx-sender,
        set-at: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Set global staleness threshold (owner only)
(define-public (set-global-threshold (threshold-blocks uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> threshold-blocks u0) err-invalid-input)
    (var-set global-staleness-threshold threshold-blocks)
    (ok true)
  )
)

;; Check and flag stale entries
(define-public (flag-if-stale (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? cache-entries { entry-id: entry-id }) err-not-found))
      (blocks-since (calculate-blocks-since-access (get last-accessed entry-info)))
      (threshold (get-threshold-for-type (get cache-type entry-info)))
    )
    (asserts! (get is-active entry-info) err-invalid-input)
    (asserts! (>= blocks-since threshold) err-not-stale)
    (map-set cache-entries
      { entry-id: entry-id }
      (merge entry-info { is-stale: true })
    )
    (map-set staleness-flags
      { entry-id: entry-id }
      {
        flagged-at: stacks-block-height,
        flagged-by: tx-sender,
        flag-reason: "Exceeded staleness threshold",
        blocks-since-access: blocks-since
      }
    )
    (var-set total-stale-entries (+ (var-get total-stale-entries) u1))
    (ok true)
  )
)

;; Manually flag an entry as stale with custom reason
(define-public (manual-flag-stale (entry-id uint) (reason (string-ascii 256)))
  (let
    (
      (entry-info (unwrap! (map-get? cache-entries { entry-id: entry-id }) err-not-found))
      (blocks-since (calculate-blocks-since-access (get last-accessed entry-info)))
    )
    (asserts! (or (is-eq (get owner entry-info) tx-sender) (is-contract-owner)) err-unauthorized)
    (asserts! (get is-active entry-info) err-invalid-input)
    (map-set cache-entries
      { entry-id: entry-id }
      (merge entry-info { is-stale: true })
    )
    (map-set staleness-flags
      { entry-id: entry-id }
      {
        flagged-at: stacks-block-height,
        flagged-by: tx-sender,
        flag-reason: reason,
        blocks-since-access: blocks-since
      }
    )
    (var-set total-stale-entries (+ (var-get total-stale-entries) u1))
    (ok true)
  )
)

;; Calculate and store health score for an entry
(define-public (calculate-health-score (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? cache-entries { entry-id: entry-id }) err-not-found))
      (metrics (unwrap! (map-get? access-metrics { entry-id: entry-id }) err-not-found))
      (blocks-since (calculate-blocks-since-access (get last-accessed entry-info)))
      (threshold (get-threshold-for-type (get cache-type entry-info)))
      (freshness-score (if (<= blocks-since threshold) u100 (if (> blocks-since (* threshold u2)) u0 u50)))
      (usage-score (if (> (get access-count entry-info) u10) u100 (* (get access-count entry-info) u10)))
      (overall-health (/ (+ freshness-score usage-score) u2))
    )
    (map-set health-scores
      { entry-id: entry-id }
      {
        freshness-score: freshness-score,
        usage-score: usage-score,
        overall-health: overall-health,
        last-calculated: stacks-block-height
      }
    )
    (ok overall-health)
  )
)

;; Deactivate a cache entry
(define-public (deactivate-entry (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? cache-entries { entry-id: entry-id }) err-not-found))
    )
    (asserts! (or (is-eq (get owner entry-info) tx-sender) (is-contract-owner)) err-unauthorized)
    (map-set cache-entries
      { entry-id: entry-id }
      (merge entry-info { is-active: false })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get cache entry information
(define-read-only (get-cache-entry (entry-id uint))
  (map-get? cache-entries { entry-id: entry-id })
)

;; Get staleness flag information
(define-read-only (get-staleness-flag (entry-id uint))
  (map-get? staleness-flags { entry-id: entry-id })
)

;; Get access metrics
(define-read-only (get-access-metrics (entry-id uint))
  (map-get? access-metrics { entry-id: entry-id })
)

;; Get health score
(define-read-only (get-health-score (entry-id uint))
  (map-get? health-scores { entry-id: entry-id })
)

;; Check if entry is stale
(define-read-only (is-entry-stale (entry-id uint))
  (match (map-get? cache-entries { entry-id: entry-id })
    entry-info (ok (get is-stale entry-info))
    err-not-found
  )
)

;; Get threshold for cache type
(define-read-only (get-type-threshold (cache-type (string-ascii 64)))
  (ok (get-threshold-for-type cache-type))
)

;; Get global threshold
(define-read-only (get-global-threshold)
  (ok (var-get global-staleness-threshold))
)

;; Get total tracked entries
(define-read-only (get-total-entries)
  (ok (var-get cache-entry-counter))
)

;; Get total stale entries
(define-read-only (get-total-stale-entries)
  (ok (var-get total-stale-entries))
)

;; Get total access count
(define-read-only (get-total-access-count)
  (ok (var-get total-access-count))
)

;; Get entry ID by cache key hash
(define-read-only (get-entry-id-by-key-hash (key-hash (buff 32)))
  (map-get? cache-key-index { key-hash: key-hash })
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; title: staleness-detector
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

