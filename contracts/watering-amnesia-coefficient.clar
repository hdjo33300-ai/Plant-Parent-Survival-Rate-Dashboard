;; title: watering-amnesia-coefficient
;; version: 1.0.0
;; summary: Correlates plant deaths with 'I just watered it yesterday' false memories
;; description: Tracks actual watering events vs remembered events to calculate memory accuracy coefficient

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-PLANT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-TIMESTAMP (err u102))
(define-constant ERR-INVALID-PLANT-ID (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))
(define-constant ERR-NO-WATERING-RECORDS (err u105))
(define-constant ERR-CALCULATION-ERROR (err u106))
(define-constant ERR-INVALID-MEMORY (err u107))

;; Maximum deviation threshold for memory accuracy (in seconds)
(define-constant MAX-ACCEPTABLE-DEVIATION u86400) ;; 24 hours

;; Data Variables
(define-data-var total-plants-tracked uint u0)
(define-data-var total-watering-events uint u0)
(define-data-var total-memory-records uint u0)

;; Data Maps

;; Plant registration and basic info
(define-map plants
  { plant-id: uint }
  {
    owner: principal,
    plant-name: (string-ascii 50),
    registration-time: uint,
    is-alive: bool,
    death-time: (optional uint),
    total-waterings: uint
  }
)

;; Actual watering events with timestamps
(define-map watering-events
  { plant-id: uint, event-index: uint }
  {
    timestamp: uint,
    recorded-by: principal,
    stacks-block-height: uint
  }
)

;; Remembered watering events (what user thinks they did)
(define-map memory-records
  { plant-id: uint, memory-index: uint }
  {
    remembered-timestamp: uint,
    actual-timestamp: uint,
    deviation: uint,
    recorded-at: uint,
    recorder: principal
  }
)

;; Amnesia coefficient calculation per plant
(define-map amnesia-coefficients
  { plant-id: uint }
  {
    coefficient: uint,
    total-deviations: uint,
    average-deviation: uint,
    memory-accuracy-score: uint,
    last-calculated: uint,
    calculation-count: uint
  }
)

;; User statistics
(define-map user-stats
  { user: principal }
  {
    total-plants: uint,
    total-waterings: uint,
    total-memories: uint,
    average-amnesia-coefficient: uint,
    plants-killed: uint
  }
)

;; Plant counter per user
(define-map user-plant-counter
  { user: principal }
  { count: uint }
)

;; Public Functions

;; Register a new plant
(define-public (register-plant (plant-name (string-ascii 50)))
  (let
    (
      (new-plant-id (+ (var-get total-plants-tracked) u1))
    )
    (asserts! (> (len plant-name) u0) ERR-INVALID-PLANT-ID)
    (asserts! (is-none (map-get? plants { plant-id: new-plant-id })) ERR-ALREADY-EXISTS)
    
    ;; Register the plant
    (map-set plants
      { plant-id: new-plant-id }
      {
        owner: tx-sender,
        plant-name: plant-name,
        registration-time: stacks-block-height,
        is-alive: true,
        death-time: none,
        total-waterings: u0
      }
    )
    
    ;; Update counters
    (var-set total-plants-tracked new-plant-id)
    
    ;; Update user plant counter
    (match (map-get? user-plant-counter { user: tx-sender })
      counter (map-set user-plant-counter { user: tx-sender } { count: (+ (get count counter) u1) })
      (map-set user-plant-counter { user: tx-sender } { count: u1 })
    )
    
    ;; Update user stats
    (match (map-get? user-stats { user: tx-sender })
      stats (map-set user-stats { user: tx-sender } 
        (merge stats { total-plants: (+ (get total-plants stats) u1) }))
      (map-set user-stats { user: tx-sender }
        { total-plants: u1, total-waterings: u0, total-memories: u0, 
          average-amnesia-coefficient: u0, plants-killed: u0 })
    )
    
    (ok new-plant-id)
  )
)

;; Record an actual watering event
(define-public (record-watering (plant-id uint))
  (let
    (
      (plant-info (unwrap! (map-get? plants { plant-id: plant-id }) ERR-PLANT-NOT-FOUND))
      (current-waterings (get total-waterings plant-info))
      (new-event-index (+ current-waterings u1))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner plant-info)) ERR-UNAUTHORIZED)
    ;; Verify plant is alive
    (asserts! (get is-alive plant-info) ERR-PLANT-NOT-FOUND)
    
    ;; Record the watering event
    (map-set watering-events
      { plant-id: plant-id, event-index: new-event-index }
      {
        timestamp: stacks-block-height,
        recorded-by: tx-sender,
        stacks-block-height: stacks-block-height
      }
    )
    
    ;; Update plant total waterings
    (map-set plants
      { plant-id: plant-id }
      (merge plant-info { total-waterings: new-event-index })
    )
    
    ;; Update global counter
    (var-set total-watering-events (+ (var-get total-watering-events) u1))
    
    ;; Update user stats
    (match (map-get? user-stats { user: tx-sender })
      stats (map-set user-stats { user: tx-sender }
        (merge stats { total-waterings: (+ (get total-waterings stats) u1) }))
      true
    )
    
    (ok new-event-index)
  )
)

;; Record a memory of watering (what user remembers)
(define-public (record-memory (plant-id uint) (event-index uint) (remembered-timestamp uint))
  (let
    (
      (plant-info (unwrap! (map-get? plants { plant-id: plant-id }) ERR-PLANT-NOT-FOUND))
      (actual-event (unwrap! (map-get? watering-events { plant-id: plant-id, event-index: event-index }) 
                             ERR-NO-WATERING-RECORDS))
      (actual-timestamp (get timestamp actual-event))
      (deviation (if (>= remembered-timestamp actual-timestamp)
                     (- remembered-timestamp actual-timestamp)
                     (- actual-timestamp remembered-timestamp)))
      (memory-index (+ (var-get total-memory-records) u1))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner plant-info)) ERR-UNAUTHORIZED)
    ;; Validate timestamp
    (asserts! (> remembered-timestamp u0) ERR-INVALID-TIMESTAMP)
    
    ;; Record the memory
    (map-set memory-records
      { plant-id: plant-id, memory-index: memory-index }
      {
        remembered-timestamp: remembered-timestamp,
        actual-timestamp: actual-timestamp,
        deviation: deviation,
        recorded-at: stacks-block-height,
        recorder: tx-sender
      }
    )
    
    ;; Update counter
    (var-set total-memory-records memory-index)
    
    ;; Update user stats
    (match (map-get? user-stats { user: tx-sender })
      stats (map-set user-stats { user: tx-sender }
        (merge stats { total-memories: (+ (get total-memories stats) u1) }))
      true
    )
    
    (ok deviation)
  )
)

;; Calculate amnesia coefficient for a plant
(define-public (calculate-coefficient (plant-id uint))
  (let
    (
      (plant-info (unwrap! (map-get? plants { plant-id: plant-id }) ERR-PLANT-NOT-FOUND))
      (total-waterings (get total-waterings plant-info))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner plant-info)) ERR-UNAUTHORIZED)
    ;; Need at least one watering
    (asserts! (> total-waterings u0) ERR-NO-WATERING-RECORDS)
    
    ;; Calculate coefficient based on available data
    (let
      (
        (coefficient-data (calculate-coefficient-internal plant-id total-waterings))
      )
      (map-set amnesia-coefficients
        { plant-id: plant-id }
        coefficient-data
      )
      (ok coefficient-data)
    )
  )
)

;; Mark plant as dead
(define-public (mark-plant-dead (plant-id uint))
  (let
    (
      (plant-info (unwrap! (map-get? plants { plant-id: plant-id }) ERR-PLANT-NOT-FOUND))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner plant-info)) ERR-UNAUTHORIZED)
    ;; Verify plant is alive
    (asserts! (get is-alive plant-info) ERR-PLANT-NOT-FOUND)
    
    ;; Update plant status
    (map-set plants
      { plant-id: plant-id }
      (merge plant-info { 
        is-alive: false,
        death-time: (some stacks-block-height)
      })
    )
    
    ;; Update user stats
    (match (map-get? user-stats { user: tx-sender })
      stats (map-set user-stats { user: tx-sender }
        (merge stats { plants-killed: (+ (get plants-killed stats) u1) }))
      true
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get plant information
(define-read-only (get-plant-info (plant-id uint))
  (map-get? plants { plant-id: plant-id })
)

;; Get watering event details
(define-read-only (get-watering-event (plant-id uint) (event-index uint))
  (map-get? watering-events { plant-id: plant-id, event-index: event-index })
)

;; Get memory record
(define-read-only (get-memory-record (plant-id uint) (memory-index uint))
  (map-get? memory-records { plant-id: plant-id, memory-index: memory-index })
)

;; Get amnesia coefficient
(define-read-only (get-amnesia-coefficient (plant-id uint))
  (map-get? amnesia-coefficients { plant-id: plant-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get total plants tracked
(define-read-only (get-total-plants-tracked)
  (ok (var-get total-plants-tracked))
)

;; Get total watering events
(define-read-only (get-total-watering-events)
  (ok (var-get total-watering-events))
)

;; Get total memory records
(define-read-only (get-total-memory-records)
  (ok (var-get total-memory-records))
)

;; Check if user owns plant
(define-read-only (is-plant-owner (plant-id uint) (user principal))
  (match (map-get? plants { plant-id: plant-id })
    plant-info (ok (is-eq user (get owner plant-info)))
    ERR-PLANT-NOT-FOUND
  )
)

;; Private Functions

;; Internal coefficient calculation
(define-private (calculate-coefficient-internal (plant-id uint) (total-waterings uint))
  (let
    (
      (sample-deviation (default-to u0 
        (get deviation (map-get? memory-records { plant-id: plant-id, memory-index: u1 }))))
      (coefficient (if (> sample-deviation u0) 
                       (/ (* sample-deviation u100) MAX-ACCEPTABLE-DEVIATION)
                       u0))
      (accuracy-score (if (<= coefficient u100)
                          (- u100 coefficient)
                          u0))
    )
    {
      coefficient: coefficient,
      total-deviations: sample-deviation,
      average-deviation: sample-deviation,
      memory-accuracy-score: accuracy-score,
      last-calculated: stacks-block-height,
      calculation-count: u1
    }
  )
)


