;; Midnight Anxiety Amplification Service
;; Automatically surfaces embarrassing memories from 2003 at optimal sleep-disruption intervals
;; Quantifies rumination efficiency through strategic memory recall timing

;; Constants for anxiety amplification calculations
(define-constant ERR-NOT-OWNER (err u1))
(define-constant ERR-MEMORY-NOT-FOUND (err u2))
(define-constant ERR-INVALID-CRINGE-FACTOR (err u3))
(define-constant ERR-SLEEP-PATTERN-NOT-SET (err u4))
(define-constant ERR-INSUFFICIENT-MEMORIES (err u5))
(define-constant ERR-TIMING-OPTIMIZATION-FAILED (err u6))
(define-constant OWNER tx-sender)
(define-constant MAX-CRINGE-FACTOR u10000)
(define-constant MIN-SLEEP-HOURS u6)
(define-constant OPTIMAL-ANXIETY-WINDOW u3)
(define-constant MEMORY-RECALL-MULTIPLIER u150)

;; Data structures for memory storage and anxiety tracking
(define-map embarrassing-memories
  { memory-id: uint }
  {
    content: (string-ascii 500),
    cringe-factor: uint,
    timestamp: uint,
    recall-count: uint,
    effectiveness-rating: uint,
    anxiety-generated: uint
  }
)

(define-map sleep-disruption-events
  { event-id: uint }
  {
    trigger-time: uint,
    memory-id: uint,
    disruption-duration: uint,
    anxiety-level: uint,
    recovery-time: uint
  }
)

(define-map user-sleep-patterns
  { user: principal }
  {
    bedtime: uint,
    wake-time: uint,
    vulnerable-windows: (list 5 uint),
    sleep-quality-score: uint,
    disruption-frequency: uint
  }
)

;; Global counters and state variables
(define-data-var memory-counter uint u0)
(define-data-var event-counter uint u0)
(define-data-var total-anxiety-generated uint u0)
(define-data-var system-efficiency-rating uint u0)
(define-data-var active-disruption-campaigns uint u0)

;; Private helper functions for anxiety calculations
(define-private (calculate-cringe-multiplier (base-factor uint) (recall-count uint))
  (let ((multiplier (+ recall-count u1)))
    (if (> multiplier u10)
        (* base-factor u10)
        (* base-factor multiplier)
    )
  )
)

(define-private (determine-optimal-timing (sleep-pattern (tuple (bedtime uint) (wake-time uint) (vulnerable-windows (list 5 uint)))))
  (let ((bedtime-window (+ (get bedtime sleep-pattern) u3600))  ;; 1 hour after bedtime
        (deep-sleep-window (+ (get bedtime sleep-pattern) u10800)) ;; 3 hours after bedtime
        (rem-sleep-window (- (get wake-time sleep-pattern) u7200))) ;; 2 hours before wake
    (list bedtime-window deep-sleep-window rem-sleep-window)
  )
)

(define-private (calculate-disruption-impact (memory-data (tuple (cringe-factor uint) (recall-count uint))))
  (let ((base-impact (get cringe-factor memory-data))
        (experience-multiplier (+ (get recall-count memory-data) u1)))
    (* base-impact experience-multiplier)
  )
)

(define-private (update-system-efficiency)
  (let ((current-efficiency (var-get system-efficiency-rating))
        (total-anxiety (var-get total-anxiety-generated))
        (active-campaigns (var-get active-disruption-campaigns)))
    (if (> active-campaigns u0)
        (var-set system-efficiency-rating (/ total-anxiety active-campaigns))
        (var-set system-efficiency-rating u0)
    )
  )
)

;; Public functions for memory management and anxiety amplification
(define-public (register-embarrassing-memory (content (string-ascii 500)) (cringe-factor uint))
  (let ((memory-id (+ (var-get memory-counter) u1)))
    (asserts! (<= cringe-factor MAX-CRINGE-FACTOR) ERR-INVALID-CRINGE-FACTOR)
    (asserts! (> cringe-factor u0) ERR-INVALID-CRINGE-FACTOR)
    
    (map-set embarrassing-memories
      { memory-id: memory-id }
      {
        content: content,
        cringe-factor: cringe-factor,
        timestamp: stacks-block-height,
        recall-count: u0,
        effectiveness-rating: u0,
        anxiety-generated: u0
      }
    )
    
    (var-set memory-counter memory-id)
    (ok memory-id)
  )
)

(define-public (set-sleep-pattern (bedtime uint) (wake-time uint) (vulnerable-windows (list 5 uint)))
  (let ((quality-score (if (> wake-time bedtime) 
                          (- wake-time bedtime)
                          (+ (- u86400 bedtime) wake-time))))
    (map-set user-sleep-patterns
      { user: tx-sender }
      {
        bedtime: bedtime,
        wake-time: wake-time,
        vulnerable-windows: vulnerable-windows,
        sleep-quality-score: quality-score,
        disruption-frequency: u0
      }
    )
    (ok true)
  )
)

(define-public (trigger-memory-recall (memory-id uint))
  (let ((memory-data (unwrap! (map-get? embarrassing-memories { memory-id: memory-id }) ERR-MEMORY-NOT-FOUND))
        (current-recalls (get recall-count memory-data))
        (enhanced-cringe (calculate-cringe-multiplier (get cringe-factor memory-data) current-recalls)))
    
    ;; Update memory recall count and effectiveness
    (map-set embarrassing-memories
      { memory-id: memory-id }
      (merge memory-data {
        recall-count: (+ current-recalls u1),
        effectiveness-rating: enhanced-cringe,
        anxiety-generated: (+ (get anxiety-generated memory-data) enhanced-cringe)
      })
    )
    
    ;; Update global anxiety metrics
    (var-set total-anxiety-generated (+ (var-get total-anxiety-generated) enhanced-cringe))
    (update-system-efficiency)
    
    (ok enhanced-cringe)
  )
)

(define-public (schedule-sleep-disruption (memory-id uint) (target-time uint))
  (let ((event-id (+ (var-get event-counter) u1))
        (memory-data (unwrap! (map-get? embarrassing-memories { memory-id: memory-id }) ERR-MEMORY-NOT-FOUND))
        (disruption-impact (calculate-disruption-impact {
          cringe-factor: (get cringe-factor memory-data),
          recall-count: (get recall-count memory-data)
        })))
    
    (map-set sleep-disruption-events
      { event-id: event-id }
      {
        trigger-time: target-time,
        memory-id: memory-id,
        disruption-duration: (/ disruption-impact u10),
        anxiety-level: disruption-impact,
        recovery-time: (* disruption-impact u2)
      }
    )
    
    (var-set event-counter event-id)
    (var-set active-disruption-campaigns (+ (var-get active-disruption-campaigns) u1))
    (ok event-id)
  )
)

(define-public (amplify-anxiety-level (multiplier uint))
  (let ((current-anxiety (var-get total-anxiety-generated))
        (boosted-anxiety (* current-anxiety multiplier)))
    
    (asserts! (<= multiplier u5) ERR-TIMING-OPTIMIZATION-FAILED) ;; Max 5x multiplier
    (var-set total-anxiety-generated boosted-anxiety)
    (update-system-efficiency)
    (ok boosted-anxiety)
  )
)

;; Read-only functions for analytics and monitoring
(define-read-only (get-memory-details (memory-id uint))
  (map-get? embarrassing-memories { memory-id: memory-id })
)

(define-read-only (get-cringe-factor (memory-id uint))
  (match (map-get? embarrassing-memories { memory-id: memory-id })
    memory-data (some (get cringe-factor memory-data))
    none
  )
)

(define-read-only (get-disruption-event (event-id uint))
  (map-get? sleep-disruption-events { event-id: event-id })
)

(define-read-only (get-user-sleep-pattern (user principal))
  (map-get? user-sleep-patterns { user: user })
)

(define-read-only (get-system-metrics)
  {
    total-memories: (var-get memory-counter),
    total-events: (var-get event-counter),
    total-anxiety: (var-get total-anxiety-generated),
    efficiency-rating: (var-get system-efficiency-rating),
    active-campaigns: (var-get active-disruption-campaigns)
  }
)

(define-read-only (calculate-optimal-disruption-time (user principal))
  (match (map-get? user-sleep-patterns { user: user })
    sleep-pattern (ok (determine-optimal-timing {
      bedtime: (get bedtime sleep-pattern),
      wake-time: (get wake-time sleep-pattern),
      vulnerable-windows: (get vulnerable-windows sleep-pattern)
    }))
    ERR-SLEEP-PATTERN-NOT-SET
  )
)

(define-read-only (get-memory-effectiveness (memory-id uint))
  (match (map-get? embarrassing-memories { memory-id: memory-id })
    memory-data (ok {
      effectiveness: (get effectiveness-rating memory-data),
      total-anxiety: (get anxiety-generated memory-data),
      recall-frequency: (get recall-count memory-data)
    })
    ERR-MEMORY-NOT-FOUND
  )
)

