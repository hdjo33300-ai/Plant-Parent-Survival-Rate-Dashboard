;; title: fake-plant-capitulation-timeline
;; version: 1.0.0
;; summary: Predicts when user upgrades to plastic alternatives
;; description: Tracks plant survival patterns and calculates probability of switching to artificial plants

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-PLANT-NOT-FOUND (err u201))
(define-constant ERR-INVALID-DATA (err u202))
(define-constant ERR-ALREADY-REGISTERED (err u203))
(define-constant ERR-INVALID-PLANT-TYPE (err u204))
(define-constant ERR-PLANT-STILL-ALIVE (err u205))
(define-constant ERR-NO-HISTORY (err u206))
(define-constant ERR-CALCULATION-ERROR (err u207))

;; Plant type identifiers
(define-constant PLANT-TYPE-SUCCULENT u1)
(define-constant PLANT-TYPE-CACTUS u2)
(define-constant PLANT-TYPE-FERN u3)
(define-constant PLANT-TYPE-HERB u4)
(define-constant PLANT-TYPE-TROPICAL u5)
(define-constant PLANT-TYPE-OTHER u99)

;; Capitulation threshold (failure rate percentage)
(define-constant CAPITULATION-THRESHOLD u75) ;; 75% failure rate triggers recommendation

;; Minimum plants for prediction
(define-constant MIN-PLANTS-FOR-PREDICTION u3)

;; Data Variables
(define-data-var total-plants-registered uint u0)
(define-data-var total-plants-deceased uint u0)
(define-data-var total-capitulations uint u0)

;; Data Maps

;; Plant lifecycle tracking
(define-map plant-lifecycle
  { plant-id: uint }
  {
    owner: principal,
    plant-type: uint,
    plant-name: (string-ascii 50),
    registration-block: uint,
    death-block: (optional uint),
    survival-duration: uint,
    is-alive: bool,
    cause-of-death: (optional (string-ascii 100))
  }
)

;; User plant history and patterns
(define-map user-plant-history
  { user: principal }
  {
    total-plants-owned: uint,
    total-plants-killed: uint,
    longest-survival: uint,
    shortest-survival: uint,
    average-survival: uint,
    failure-rate: uint,
    has-capitulated: bool,
    capitulation-block: (optional uint)
  }
)

;; Plant type statistics per user
(define-map user-plant-type-stats
  { user: principal, plant-type: uint }
  {
    total-owned: uint,
    total-killed: uint,
    success-rate: uint,
    average-survival-duration: uint
  }
)

;; Capitulation predictions
(define-map capitulation-predictions
  { user: principal }
  {
    probability-score: uint,
    predicted-timeline-blocks: uint,
    recommendation: (string-ascii 200),
    last-calculated: uint,
    confidence-level: uint
  }
)

;; Fake plant adoption records
(define-map fake-plant-adoptions
  { user: principal }
  {
    adoption-block: uint,
    reason: (string-ascii 200),
    previous-failure-count: uint,
    time-to-capitulation: uint
  }
)

;; Death cause tracking
(define-map death-causes
  { cause-id: uint }
  {
    description: (string-ascii 100),
    occurrence-count: uint
  }
)

;; Global statistics
(define-map global-stats
  { stat-key: (string-ascii 20) }
  { value: uint }
)

;; Public Functions

;; Register a new live plant
(define-public (register-plant (plant-type uint) (plant-name (string-ascii 50)))
  (let
    (
      (new-plant-id (+ (var-get total-plants-registered) u1))
    )
    ;; Validate plant type
    (asserts! (or (is-eq plant-type PLANT-TYPE-SUCCULENT)
                  (is-eq plant-type PLANT-TYPE-CACTUS)
                  (is-eq plant-type PLANT-TYPE-FERN)
                  (is-eq plant-type PLANT-TYPE-HERB)
                  (is-eq plant-type PLANT-TYPE-TROPICAL)
                  (is-eq plant-type PLANT-TYPE-OTHER)) ERR-INVALID-PLANT-TYPE)
    (asserts! (> (len plant-name) u0) ERR-INVALID-DATA)
    
    ;; Register plant
    (map-set plant-lifecycle
      { plant-id: new-plant-id }
      {
        owner: tx-sender,
        plant-type: plant-type,
        plant-name: plant-name,
        registration-block: stacks-block-height,
        death-block: none,
        survival-duration: u0,
        is-alive: true,
        cause-of-death: none
      }
    )
    
    ;; Update global counter
    (var-set total-plants-registered new-plant-id)
    
    ;; Update user history
    (match (map-get? user-plant-history { user: tx-sender })
      history (map-set user-plant-history { user: tx-sender }
        (merge history { total-plants-owned: (+ (get total-plants-owned history) u1) }))
      (map-set user-plant-history { user: tx-sender }
        {
          total-plants-owned: u1,
          total-plants-killed: u0,
          longest-survival: u0,
          shortest-survival: u0,
          average-survival: u0,
          failure-rate: u0,
          has-capitulated: false,
          capitulation-block: none
        })
    )
    
    ;; Update plant type stats
    (match (map-get? user-plant-type-stats { user: tx-sender, plant-type: plant-type })
      stats (map-set user-plant-type-stats { user: tx-sender, plant-type: plant-type }
        (merge stats { total-owned: (+ (get total-owned stats) u1) }))
      (map-set user-plant-type-stats { user: tx-sender, plant-type: plant-type }
        { total-owned: u1, total-killed: u0, success-rate: u100, average-survival-duration: u0 })
    )
    
    (ok new-plant-id)
  )
)

;; Record plant death
(define-public (record-death (plant-id uint) (cause (string-ascii 100)))
  (let
    (
      (plant-info (unwrap! (map-get? plant-lifecycle { plant-id: plant-id }) ERR-PLANT-NOT-FOUND))
      (survival-duration (- stacks-block-height (get registration-block plant-info)))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner plant-info)) ERR-UNAUTHORIZED)
    ;; Verify plant is alive
    (asserts! (get is-alive plant-info) ERR-PLANT-STILL-ALIVE)
    
    ;; Update plant record
    (map-set plant-lifecycle
      { plant-id: plant-id }
      (merge plant-info {
        death-block: (some stacks-block-height),
        survival-duration: survival-duration,
        is-alive: false,
        cause-of-death: (some cause)
      })
    )
    
    ;; Update global counter
    (var-set total-plants-deceased (+ (var-get total-plants-deceased) u1))
    
    ;; Update user history
    (let
      (
        (user-history (unwrap! (map-get? user-plant-history { user: tx-sender }) ERR-NO-HISTORY))
        (new-killed-count (+ (get total-plants-killed user-history) u1))
        (total-owned (get total-plants-owned user-history))
        (new-failure-rate (/ (* new-killed-count u100) total-owned))
        (current-longest (get longest-survival user-history))
        (current-shortest (get shortest-survival user-history))
      )
      (map-set user-plant-history { user: tx-sender }
        (merge user-history {
          total-plants-killed: new-killed-count,
          longest-survival: (if (> survival-duration current-longest) survival-duration current-longest),
          shortest-survival: (if (or (is-eq current-shortest u0) (< survival-duration current-shortest)) 
                                survival-duration current-shortest),
          failure-rate: new-failure-rate
        })
      )
    )
    
    ;; Update plant type stats
    (let
      (
        (plant-type (get plant-type plant-info))
        (type-stats (unwrap! (map-get? user-plant-type-stats 
                              { user: tx-sender, plant-type: plant-type }) ERR-NO-HISTORY))
        (new-killed (+ (get total-killed type-stats) u1))
        (total-owned-type (get total-owned type-stats))
        (new-success-rate (if (> total-owned-type u0)
                              (- u100 (/ (* new-killed u100) total-owned-type))
                              u0))
      )
      (map-set user-plant-type-stats { user: tx-sender, plant-type: plant-type }
        (merge type-stats {
          total-killed: new-killed,
          success-rate: new-success-rate,
          average-survival-duration: survival-duration
        })
      )
    )
    
    (ok survival-duration)
  )
)

;; Predict capitulation timeline
(define-public (predict-capitulation (user principal))
  (let
    (
      (user-history (unwrap! (map-get? user-plant-history { user: user }) ERR-NO-HISTORY))
      (total-owned (get total-plants-owned user-history))
      (failure-rate (get failure-rate user-history))
    )
    ;; Need minimum data for prediction
    (asserts! (>= total-owned MIN-PLANTS-FOR-PREDICTION) ERR-NO-HISTORY)
    
    ;; Calculate prediction
    (let
      (
        (prediction-data (calculate-prediction-internal user-history))
      )
      (map-set capitulation-predictions
        { user: user }
        prediction-data
      )
      (ok prediction-data)
    )
  )
)

;; Declare capitulation (user gives up on real plants)
(define-public (declare-capitulation (reason (string-ascii 200)))
  (let
    (
      (user-history (unwrap! (map-get? user-plant-history { user: tx-sender }) ERR-NO-HISTORY))
      (total-killed (get total-plants-killed user-history))
      (time-to-capitulation (- stacks-block-height u0))
    )
    ;; Verify not already capitulated
    (asserts! (not (get has-capitulated user-history)) ERR-ALREADY-REGISTERED)
    
    ;; Record capitulation
    (map-set fake-plant-adoptions
      { user: tx-sender }
      {
        adoption-block: stacks-block-height,
        reason: reason,
        previous-failure-count: total-killed,
        time-to-capitulation: time-to-capitulation
      }
    )
    
    ;; Update user history
    (map-set user-plant-history { user: tx-sender }
      (merge user-history {
        has-capitulated: true,
        capitulation-block: (some stacks-block-height)
      })
    )
    
    ;; Update global counter
    (var-set total-capitulations (+ (var-get total-capitulations) u1))
    
    (ok true)
  )
)

;; Read-only Functions

;; Get plant lifecycle info
(define-read-only (get-plant-info (plant-id uint))
  (map-get? plant-lifecycle { plant-id: plant-id })
)

;; Get user plant history
(define-read-only (get-user-history (user principal))
  (map-get? user-plant-history { user: user })
)

;; Get user plant type statistics
(define-read-only (get-user-type-stats (user principal) (plant-type uint))
  (map-get? user-plant-type-stats { user: user, plant-type: plant-type })
)

;; Get capitulation prediction
(define-read-only (get-capitulation-prediction (user principal))
  (map-get? capitulation-predictions { user: user })
)

;; Get fake plant adoption record
(define-read-only (get-adoption-record (user principal))
  (map-get? fake-plant-adoptions { user: user })
)

;; Get total plants registered globally
(define-read-only (get-total-plants-registered)
  (ok (var-get total-plants-registered))
)

;; Get total plants deceased
(define-read-only (get-total-plants-deceased)
  (ok (var-get total-plants-deceased))
)

;; Get total capitulations
(define-read-only (get-total-capitulations)
  (ok (var-get total-capitulations))
)

;; Calculate failure rate for user
(define-read-only (calculate-user-failure-rate (user principal))
  (match (map-get? user-plant-history { user: user })
    history (ok (get failure-rate history))
    ERR-NO-HISTORY
  )
)

;; Check if user should capitulate
(define-read-only (should-capitulate (user principal))
  (match (map-get? user-plant-history { user: user })
    history 
      (ok (and 
            (>= (get total-plants-owned history) MIN-PLANTS-FOR-PREDICTION)
            (>= (get failure-rate history) CAPITULATION-THRESHOLD)))
    ERR-NO-HISTORY
  )
)

;; Get plant type name
(define-read-only (get-plant-type-name (plant-type uint))
  (ok (if (is-eq plant-type PLANT-TYPE-SUCCULENT) "Succulent"
      (if (is-eq plant-type PLANT-TYPE-CACTUS) "Cactus"
      (if (is-eq plant-type PLANT-TYPE-FERN) "Fern"
      (if (is-eq plant-type PLANT-TYPE-HERB) "Herb"
      (if (is-eq plant-type PLANT-TYPE-TROPICAL) "Tropical"
      "Other"))))))
)

;; Private Functions

;; Calculate prediction data
(define-private (calculate-prediction-internal (user-history (tuple 
    (total-plants-owned uint) 
    (total-plants-killed uint) 
    (longest-survival uint) 
    (shortest-survival uint) 
    (average-survival uint) 
    (failure-rate uint) 
    (has-capitulated bool)
    (capitulation-block (optional uint)))))
  (let
    (
      (failure-rate (get failure-rate user-history))
      (total-killed (get total-plants-killed user-history))
      (probability-score (if (>= failure-rate CAPITULATION-THRESHOLD)
                             (+ failure-rate (/ total-killed u2))
                             failure-rate))
      (predicted-blocks (if (>= failure-rate u50)
                            (- u1000 (* failure-rate u10))
                            u5000))
      (confidence (if (>= (get total-plants-owned user-history) u5) u80 u50))
      (recommendation (if (>= failure-rate CAPITULATION-THRESHOLD)
                          "Consider switching to artificial plants for your mental health and their longevity"
                          "Keep trying! Every plant parent learns from their mistakes"))
    )
    {
      probability-score: (if (> probability-score u100) u100 probability-score),
      predicted-timeline-blocks: predicted-blocks,
      recommendation: recommendation,
      last-calculated: stacks-block-height,
      confidence-level: confidence
    }
  )
)


