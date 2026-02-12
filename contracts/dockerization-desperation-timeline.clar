;; title: dockerization-desperation-timeline
;; version:
;; summary:
;; description:
;; dockerization-desperation-timeline
;; Maps the classic developer journey from "containers are overkill" 
;; to "FINE I'LL LEARN KUBERNETES"

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-stage (err u202))
(define-constant err-already-at-stage (err u203))
(define-constant err-cannot-regress (err u204))
(define-constant err-journey-not-started (err u205))
(define-constant err-journey-completed (err u206))

;; Journey stages
(define-constant stage-denial u1)
(define-constant stage-resistance u2)
(define-constant stage-curiosity u3)
(define-constant stage-experimentation u4)
(define-constant stage-frustration u5)
(define-constant stage-bargaining u6)
(define-constant stage-acceptance u7)
(define-constant stage-kubernetes u8)

;; Desperation levels
(define-constant desperation-calm u1)
(define-constant desperation-concerned u2)
(define-constant desperation-worried u3)
(define-constant desperation-desperate u4)
(define-constant desperation-critical u5)

;; Data Variables
(define-data-var total-journeys uint u0)
(define-data-var total-developers uint u0)
(define-data-var kubernetes-converts uint u0)

;; Data Maps

;; Main journey tracking
(define-map journeys
  { developer: principal }
  {
    current-stage: uint,
    desperation-level: uint,
    started-at: uint,
    completed-at: uint,
    total-events: uint,
    kubernetes-reached: bool,
    days-in-denial: uint
  }
)

;; Timeline events
(define-map timeline-events
  { developer: principal, event-id: uint }
  {
    event-type: (string-ascii 50),
    description: (string-ascii 200),
    stage-at-event: uint,
    desperation-at-event: uint,
    timestamp: uint
  }
)

;; Stage transitions
(define-map stage-transitions
  { developer: principal, transition-id: uint }
  {
    from-stage: uint,
    to-stage: uint,
    reason: (string-ascii 150),
    desperation-change: int,
    timestamp: uint
  }
)

;; Milestone achievements
(define-map milestones
  { developer: principal, milestone-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    stage-achieved: uint,
    unlocked-at: uint
  }
)

;; Developer statistics
(define-map developer-stats
  { developer: principal }
  {
    total-transitions: uint,
    highest-desperation: uint,
    time-to-kubernetes: uint,
    most-memorable-event: (string-ascii 200)
  }
)

;; Private Functions

(define-private (calculate-desperation-level (stage uint) (events uint))
  (let
    (
      (base-desperation (if (<= stage stage-curiosity) desperation-calm
        (if (<= stage stage-experimentation) desperation-concerned
        (if (<= stage stage-frustration) desperation-worried
        (if (<= stage stage-bargaining) desperation-desperate
          desperation-critical
        )))))
      (event-modifier (/ events u5))
    )
    (if (> (+ base-desperation event-modifier) desperation-critical)
      desperation-critical
      (+ base-desperation event-modifier)
    )
  )
)

(define-private (award-milestone (developer principal) (stage uint))
  (begin
    (if (is-eq stage stage-curiosity)
      (map-set milestones
        { developer: developer, milestone-id: u1 }
        {
          name: "First Docker Pull",
          description: "Downloaded your first container image",
          stage-achieved: stage,
          unlocked-at: stacks-block-height
        }
      )
      true
    )
    (if (is-eq stage stage-experimentation)
      (map-set milestones
        { developer: developer, milestone-id: u2 }
        {
          name: "Dockerfile Created",
          description: "Wrote your first Dockerfile",
          stage-achieved: stage,
          unlocked-at: stacks-block-height
        }
      )
      true
    )
    (if (is-eq stage stage-acceptance)
      (map-set milestones
        { developer: developer, milestone-id: u3 }
        {
          name: "Docker Convert",
          description: "Accepted containers as the way forward",
          stage-achieved: stage,
          unlocked-at: stacks-block-height
        }
      )
      true
    )
    (if (is-eq stage stage-kubernetes)
      (map-set milestones
        { developer: developer, milestone-id: u4 }
        {
          name: "Kubernetes Enlightenment",
          description: "Reached the final stage of container evolution",
          stage-achieved: stage,
          unlocked-at: stacks-block-height
        }
      )
      true
    )
  )
)

;; Public Functions

;; Start a new dockerization journey
(define-public (start-journey)
  (let
    (
      (developer tx-sender)
      (existing-journey (map-get? journeys { developer: developer }))
    )
    ;; Check if journey already exists
    (asserts! (is-none existing-journey) err-already-at-stage)
    
    ;; Create new journey starting in denial
    (map-set journeys
      { developer: developer }
      {
        current-stage: stage-denial,
        desperation-level: desperation-calm,
        started-at: stacks-block-height,
        completed-at: u0,
        total-events: u0,
        kubernetes-reached: false,
        days-in-denial: u0
      }
    )
    
    ;; Initialize developer stats
    (map-set developer-stats
      { developer: developer }
      {
        total-transitions: u0,
        highest-desperation: desperation-calm,
        time-to-kubernetes: u0,
        most-memorable-event: ""
      }
    )
    
    ;; Record initial event
    (map-set timeline-events
      { developer: developer, event-id: u1 }
      {
        event-type: "Journey Started",
        description: "Began the journey - currently in denial about needing containers",
        stage-at-event: stage-denial,
        desperation-at-event: desperation-calm,
        timestamp: stacks-block-height
      }
    )
    
    ;; Update global counters
    (var-set total-journeys (+ (var-get total-journeys) u1))
    (var-set total-developers (+ (var-get total-developers) u1))
    
    (ok true)
  )
)

;; Progress to next stage
(define-public (progress-stage (reason (string-ascii 150)))
  (let
    (
      (developer tx-sender)
      (journey (unwrap! (map-get? journeys { developer: developer }) err-journey-not-started))
      (current-stats (unwrap! (map-get? developer-stats { developer: developer }) err-not-found))
      (new-stage (+ (get current-stage journey) u1))
      (new-events (+ (get total-events journey) u1))
      (new-desperation (calculate-desperation-level new-stage new-events))
    )
    ;; Validate stage progression
    (asserts! (<= new-stage stage-kubernetes) err-invalid-stage)
    (asserts! (not (get kubernetes-reached journey)) err-journey-completed)
    
    ;; Record transition
    (map-set stage-transitions
      { developer: developer, transition-id: (+ (get total-transitions current-stats) u1) }
      {
        from-stage: (get current-stage journey),
        to-stage: new-stage,
        reason: reason,
        desperation-change: (- (to-int new-desperation) (to-int (get desperation-level journey))),
        timestamp: stacks-block-height
      }
    )
    
    ;; Update journey
    (map-set journeys
      { developer: developer }
      (merge journey
        {
          current-stage: new-stage,
          desperation-level: new-desperation,
          total-events: new-events,
          kubernetes-reached: (is-eq new-stage stage-kubernetes),
          completed-at: (if (is-eq new-stage stage-kubernetes) stacks-block-height u0)
        }
      )
    )
    
    ;; Update developer stats
    (map-set developer-stats
      { developer: developer }
      (merge current-stats
        {
          total-transitions: (+ (get total-transitions current-stats) u1),
          highest-desperation: (if (> new-desperation (get highest-desperation current-stats))
            new-desperation
            (get highest-desperation current-stats)
          ),
          time-to-kubernetes: (if (is-eq new-stage stage-kubernetes)
            (- stacks-block-height (get started-at journey))
            u0
          )
        }
      )
    )
    
    ;; Award milestone
    (award-milestone developer new-stage)
    
    ;; Update global counter if reached kubernetes
    (if (is-eq new-stage stage-kubernetes)
      (var-set kubernetes-converts (+ (var-get kubernetes-converts) u1))
      true
    )
    
    (ok new-stage)
  )
)

;; Record a timeline event
(define-public (record-event (event-type (string-ascii 50)) (description (string-ascii 200)))
  (let
    (
      (developer tx-sender)
      (journey (unwrap! (map-get? journeys { developer: developer }) err-journey-not-started))
      (new-event-id (+ (get total-events journey) u1))
    )
    (asserts! (not (get kubernetes-reached journey)) err-journey-completed)
    
    ;; Record the event
    (map-set timeline-events
      { developer: developer, event-id: new-event-id }
      {
        event-type: event-type,
        description: description,
        stage-at-event: (get current-stage journey),
        desperation-at-event: (get desperation-level journey),
        timestamp: stacks-block-height
      }
    )
    
    ;; Update journey event count
    (map-set journeys
      { developer: developer }
      (merge journey { total-events: new-event-id })
    )
    
    (ok new-event-id)
  )
)

;; Update desperation level manually
(define-public (update-desperation (new-level uint))
  (let
    (
      (developer tx-sender)
      (journey (unwrap! (map-get? journeys { developer: developer }) err-journey-not-started))
      (current-stats (unwrap! (map-get? developer-stats { developer: developer }) err-not-found))
    )
    (asserts! (<= new-level desperation-critical) err-invalid-stage)
    (asserts! (not (get kubernetes-reached journey)) err-journey-completed)
    
    ;; Update journey
    (map-set journeys
      { developer: developer }
      (merge journey { desperation-level: new-level })
    )
    
    ;; Update highest desperation if needed
    (if (> new-level (get highest-desperation current-stats))
      (map-set developer-stats
        { developer: developer }
        (merge current-stats { highest-desperation: new-level })
      )
      true
    )
    
    (ok true)
  )
)

;; Increment days in denial
(define-public (increment-denial-days)
  (let
    (
      (developer tx-sender)
      (journey (unwrap! (map-get? journeys { developer: developer }) err-journey-not-started))
    )
    (asserts! (is-eq (get current-stage journey) stage-denial) err-invalid-stage)
    
    (map-set journeys
      { developer: developer }
      (merge journey { days-in-denial: (+ (get days-in-denial journey) u1) })
    )
    
    (ok (+ (get days-in-denial journey) u1))
  )
)

;; Read-only Functions

(define-read-only (get-journey (developer principal))
  (map-get? journeys { developer: developer })
)

(define-read-only (get-timeline-event (developer principal) (event-id uint))
  (map-get? timeline-events { developer: developer, event-id: event-id })
)

(define-read-only (get-stage-transition (developer principal) (transition-id uint))
  (map-get? stage-transitions { developer: developer, transition-id: transition-id })
)

(define-read-only (get-milestone (developer principal) (milestone-id uint))
  (map-get? milestones { developer: developer, milestone-id: milestone-id })
)

(define-read-only (get-developer-stats (developer principal))
  (map-get? developer-stats { developer: developer })
)

(define-read-only (get-total-journeys)
  (ok (var-get total-journeys))
)

(define-read-only (get-total-developers)
  (ok (var-get total-developers))
)

(define-read-only (get-kubernetes-converts)
  (ok (var-get kubernetes-converts))
)

(define-read-only (get-stage-name (stage-id uint))
  (ok
    (if (is-eq stage-id stage-denial) "Denial"
    (if (is-eq stage-id stage-resistance) "Resistance"
    (if (is-eq stage-id stage-curiosity) "Curiosity"
    (if (is-eq stage-id stage-experimentation) "Experimentation"
    (if (is-eq stage-id stage-frustration) "Frustration"
    (if (is-eq stage-id stage-bargaining) "Bargaining"
    (if (is-eq stage-id stage-acceptance) "Acceptance"
    (if (is-eq stage-id stage-kubernetes) "Kubernetes"
      "Unknown"
    ))))))))
  )
)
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

