;; title: environment-variable-scavenger-hunt
;; version:
;; summary:
;; description:
;; environment-variable-scavenger-hunt
;; A gamified tracking system that records the hours developers spend
;; discovering which random .env values they forgot to deploy

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-hunt-not-active (err u104))
(define-constant err-hunt-already-active (err u105))
(define-constant err-insufficient-balance (err u106))

;; Reward constants
(define-constant base-reward u100)
(define-constant speed-bonus-multiplier u2)
(define-constant frustration-penalty u10)

;; Data Variables
(define-data-var total-hunts uint u0)
(define-data-var total-hours-spent uint u0)
(define-data-var total-variables-found uint u0)
(define-data-var reward-pool uint u10000)

;; Data Maps
(define-map hunts
  { hunter: principal, hunt-id: uint }
  {
    start-time: uint,
    end-time: uint,
    variables-found: uint,
    hours-spent: uint,
    frustration-level: uint,
    completed: bool,
    reward-claimed: bool
  }
)

(define-map hunter-stats
  { hunter: principal }
  {
    total-hunts: uint,
    total-hours: uint,
    total-variables: uint,
    active-hunt-id: (optional uint),
    highest-frustration: uint,
    total-rewards: uint
  }
)

(define-map variable-discoveries
  { hunt-id: uint, variable-index: uint }
  {
    variable-name: (string-ascii 64),
    discovery-time: uint,
    difficulty: uint
  }
)

(define-map achievements
  { hunter: principal, achievement-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    earned-at: uint
  }
)

;; Private Functions
(define-private (calculate-reward (hours uint) (frustration uint) (variables uint))
  (let
    (
      (base (* base-reward variables))
      (speed-bonus (if (<= hours u2) (* base speed-bonus-multiplier) u0))
      (frustration-deduction (* frustration frustration-penalty))
    )
    (if (> base frustration-deduction)
      (+ base speed-bonus (- base frustration-deduction))
      base
    )
  )
)

(define-private (check-and-award-achievements (hunter principal) (hunt-id uint))
  (let
    (
      (stats (default-to 
        { total-hunts: u0, total-hours: u0, total-variables: u0, 
          active-hunt-id: none, highest-frustration: u0, total-rewards: u0 }
        (map-get? hunter-stats { hunter: hunter })
      ))
    )
    ;; Award "First Hunt" achievement
    (if (is-eq (get total-hunts stats) u1)
      (map-set achievements
        { hunter: hunter, achievement-id: u1 }
        {
          name: "First Hunt",
          description: "Completed your first environment variable scavenger hunt",
          earned-at: stacks-block-height
        }
      )
      true
    )
    ;; Award "Speed Demon" achievement for completing hunt in under 2 hours
    (if (<= (get total-hours stats) u2)
      (map-set achievements
        { hunter: hunter, achievement-id: u2 }
        {
          name: "Speed Demon",
          description: "Completed a hunt in under 2 hours",
          earned-at: stacks-block-height
        }
      )
      true
    )
  )
)

;; Public Functions

;; Start a new scavenger hunt
(define-public (start-hunt)
  (let
    (
      (hunter tx-sender)
      (current-stats (default-to
        { total-hunts: u0, total-hours: u0, total-variables: u0,
          active-hunt-id: none, highest-frustration: u0, total-rewards: u0 }
        (map-get? hunter-stats { hunter: hunter })
      ))
      (new-hunt-id (+ (var-get total-hunts) u1))
    )
    ;; Check if hunter already has an active hunt
    (asserts! (is-none (get active-hunt-id current-stats)) err-hunt-already-active)
    
    ;; Create new hunt
    (map-set hunts
      { hunter: hunter, hunt-id: new-hunt-id }
      {
        start-time: stacks-block-height,
        end-time: u0,
        variables-found: u0,
        hours-spent: u0,
        frustration-level: u1,
        completed: false,
        reward-claimed: false
      }
    )
    
    ;; Update hunter stats
    (map-set hunter-stats
      { hunter: hunter }
      (merge current-stats { active-hunt-id: (some new-hunt-id) })
    )
    
    ;; Update global counter
    (var-set total-hunts new-hunt-id)
    
    (ok new-hunt-id)
  )
)

;; Record a variable discovery
(define-public (discover-variable (hunt-id uint) (variable-name (string-ascii 64)) (difficulty uint))
  (let
    (
      (hunter tx-sender)
      (hunt (unwrap! (map-get? hunts { hunter: hunter, hunt-id: hunt-id }) err-not-found))
      (current-variables (get variables-found hunt))
    )
    ;; Verify hunt is active
    (asserts! (not (get completed hunt)) err-hunt-not-active)
    (asserts! (> (len variable-name) u0) err-invalid-input)
    
    ;; Record the discovery
    (map-set variable-discoveries
      { hunt-id: hunt-id, variable-index: (+ current-variables u1) }
      {
        variable-name: variable-name,
        discovery-time: stacks-block-height,
        difficulty: difficulty
      }
    )
    
    ;; Update hunt
    (map-set hunts
      { hunter: hunter, hunt-id: hunt-id }
      (merge hunt { variables-found: (+ current-variables u1) })
    )
    
    ;; Update global stats
    (var-set total-variables-found (+ (var-get total-variables-found) u1))
    
    (ok true)
  )
)

;; Update frustration level during hunt
(define-public (update-frustration (hunt-id uint) (new-level uint))
  (let
    (
      (hunter tx-sender)
      (hunt (unwrap! (map-get? hunts { hunter: hunter, hunt-id: hunt-id }) err-not-found))
    )
    (asserts! (not (get completed hunt)) err-hunt-not-active)
    (asserts! (<= new-level u10) err-invalid-input)
    
    (map-set hunts
      { hunter: hunter, hunt-id: hunt-id }
      (merge hunt { frustration-level: new-level })
    )
    
    (ok true)
  )
)

;; Complete a hunt and calculate rewards
(define-public (complete-hunt (hunt-id uint) (hours-spent uint))
  (let
    (
      (hunter tx-sender)
      (hunt (unwrap! (map-get? hunts { hunter: hunter, hunt-id: hunt-id }) err-not-found))
      (current-stats (unwrap! (map-get? hunter-stats { hunter: hunter }) err-not-found))
      (reward (calculate-reward hours-spent (get frustration-level hunt) (get variables-found hunt)))
    )
    (asserts! (not (get completed hunt)) err-hunt-not-active)
    (asserts! (> (get variables-found hunt) u0) err-invalid-input)
    
    ;; Update hunt status
    (map-set hunts
      { hunter: hunter, hunt-id: hunt-id }
      (merge hunt 
        {
          completed: true,
          end-time: stacks-block-height,
          hours-spent: hours-spent
        }
      )
    )
    
    ;; Update hunter stats
    (map-set hunter-stats
      { hunter: hunter }
      {
        total-hunts: (+ (get total-hunts current-stats) u1),
        total-hours: (+ (get total-hours current-stats) hours-spent),
        total-variables: (+ (get total-variables current-stats) (get variables-found hunt)),
        active-hunt-id: none,
        highest-frustration: (if (> (get frustration-level hunt) (get highest-frustration current-stats))
          (get frustration-level hunt)
          (get highest-frustration current-stats)
        ),
        total-rewards: (+ (get total-rewards current-stats) reward)
      }
    )
    
    ;; Update global stats
    (var-set total-hours-spent (+ (var-get total-hours-spent) hours-spent))
    
    ;; Check and award achievements
    (check-and-award-achievements hunter hunt-id)
    
    (ok reward)
  )
)

;; Claim reward from completed hunt
(define-public (claim-reward (hunt-id uint))
  (let
    (
      (hunter tx-sender)
      (hunt (unwrap! (map-get? hunts { hunter: hunter, hunt-id: hunt-id }) err-not-found))
      (reward (calculate-reward 
        (get hours-spent hunt) 
        (get frustration-level hunt) 
        (get variables-found hunt)
      ))
    )
    (asserts! (get completed hunt) err-hunt-not-active)
    (asserts! (not (get reward-claimed hunt)) err-already-exists)
    (asserts! (>= (var-get reward-pool) reward) err-insufficient-balance)
    
    ;; Mark reward as claimed
    (map-set hunts
      { hunter: hunter, hunt-id: hunt-id }
      (merge hunt { reward-claimed: true })
    )
    
    ;; Deduct from reward pool
    (var-set reward-pool (- (var-get reward-pool) reward))
    
    (ok reward)
  )
)

;; Read-only functions

(define-read-only (get-hunt (hunter principal) (hunt-id uint))
  (map-get? hunts { hunter: hunter, hunt-id: hunt-id })
)

(define-read-only (get-hunter-stats (hunter principal))
  (map-get? hunter-stats { hunter: hunter })
)

(define-read-only (get-variable-discovery (hunt-id uint) (variable-index uint))
  (map-get? variable-discoveries { hunt-id: hunt-id, variable-index: variable-index })
)

(define-read-only (get-achievement (hunter principal) (achievement-id uint))
  (map-get? achievements { hunter: hunter, achievement-id: achievement-id })
)

(define-read-only (get-total-hunts)
  (ok (var-get total-hunts))
)

(define-read-only (get-total-hours-spent)
  (ok (var-get total-hours-spent))
)

(define-read-only (get-total-variables-found)
  (ok (var-get total-variables-found))
)

(define-read-only (get-reward-pool)
  (ok (var-get reward-pool))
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

