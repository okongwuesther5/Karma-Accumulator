;; Soul Evolution Protocol Smart Contract
;; A comprehensive blockchain system for managing digital consciousness entities through
;; evolutionary cycles, karma-based progression, dimensional travel, and lifetime tracking.
;; Enables soul creation, transformation, relationship mapping, and historical record keeping.

;; Error constants for validation and authorization failures
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-SOUL-NOT-FOUND (err u101))
(define-constant ERR-ENTITY-ALREADY-EXISTS (err u102))
(define-constant ERR-INSUFFICIENT-KARMA (err u103))
(define-constant ERR-INVALID-FORM-TYPE (err u104))
(define-constant ERR-EVOLUTION-ON-COOLDOWN (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-SOUL-IS-BOUND (err u107))
(define-constant ERR-INVALID-REALM (err u108))
(define-constant ERR-INVALID-PARAMETERS (err u109))

;; Contract owner and configuration settings
(define-constant contract-owner tx-sender)
(define-constant base-evolution-karma-cost 100)
(define-constant evolution-cooldown-blocks u144)

;; Soul lifecycle states
(define-constant soul-state-active u1)
(define-constant soul-state-dormant u2)
(define-constant soul-state-evolving u3)
(define-constant soul-state-bound u4)

;; Physical and spiritual form types
(define-constant form-type-human u1)
(define-constant form-type-beast u2)
(define-constant form-type-plant u3)
(define-constant form-type-spirit u4)
(define-constant form-type-machine u5)

;; Dimensional realms of existence
(define-constant realm-physical u1)
(define-constant realm-digital u2)
(define-constant realm-astral u3)
(define-constant realm-void u4)

;; Global state tracking variables
(define-data-var is-maintenance-mode bool false)
(define-data-var total-souls-created uint u0)
(define-data-var evolution-fee-amount uint u1000000)
(define-data-var global-event-id uint u0)

;; Primary soul entity storage with comprehensive attributes
(define-map souls
  { soul-id: uint }
  {
    owner: principal,
    birth-block: uint,
    current-form: uint,
    lifetime-count: uint,
    karma-balance: int,
    current-state: uint,
    last-evolution-block: uint,
    current-realm: uint,
    power-level: uint,
    bound-contract: (optional principal),
    description: (string-ascii 256)
  }
)

;; Historical records for each incarnation cycle
(define-map incarnation-records
  { soul-id: uint, incarnation-number: uint }
  {
    form-type: uint,
    birth-block: uint,
    death-block: (optional uint),
    karma-earned: int,
    realm-location: uint,
    achievements: (list 10 (string-ascii 64)),
    life-story: (string-ascii 512)
  }
)

;; Detailed karma transaction ledger
(define-map karma-ledger
  { soul-id: uint, transaction-id: uint }
  {
    amount: int,
    reason: (string-ascii 128),
    block-height: uint,
    initiator: principal
  }
)

;; Soul-to-soul relationship mappings
(define-map soul-relationships
  { first-soul: uint, second-soul: uint }
  {
    relationship-type: uint,
    bond-strength: uint,
    established-at: uint
  }
)

;; Transaction ID sequencing per soul
(define-map soul-transaction-counter
  { soul-id: uint }
  { next-id: uint }
)

;; Owner's soul collection tracking
(define-map owner-souls
  { owner: principal }
  { soul-list: (list 100 uint) }
)

;; System-wide event logging for audit trail
(define-map event-log
  { event-id: uint }
  {
    soul-id: uint,
    event-type: (string-ascii 64),
    event-description: (string-ascii 256),
    block-height: uint,
    metadata: (string-ascii 512)
  }
)

;; Verify if maintenance mode is currently enabled
(define-private (check-maintenance-mode)
  (var-get is-maintenance-mode)
)

;; Generate and return next available soul identifier
(define-private (get-next-soul-id)
  (let ((current-total (var-get total-souls-created)))
    (var-set total-souls-created (+ current-total u1))
    (+ current-total u1)
  )
)

;; Validate that soul ID exists within created range
(define-private (is-valid-soul-id (soul-id uint))
  (and (> soul-id u0) (<= soul-id (var-get total-souls-created)))
)

;; Check if form type is within valid range
(define-private (is-valid-form-type (form-type uint))
  (and 
    (>= form-type form-type-human)
    (<= form-type form-type-machine)
  )
)

;; Verify dimensional realm is recognized
(define-private (is-valid-realm (realm uint))
  (and 
    (>= realm realm-physical)
    (<= realm realm-void)
  )
)

;; Validate relationship type code
(define-private (is-valid-relationship-type (rel-type uint))
  (and (>= rel-type u1) (<= rel-type u10))
)

;; Check karma amount is reasonable
(define-private (is-valid-karma-amount (amount int))
  (and (> amount 0) (< amount 1000000))
)

;; Validate fee amount is within acceptable bounds
(define-private (is-valid-fee-amount (amount uint))
  (and (>= amount u0) (<= amount u100000000))
)

;; Calculate karma cost based on target form complexity
(define-private (calculate-evolution-cost (target-form uint))
  (if (is-eq target-form form-type-spirit)
    (* base-evolution-karma-cost 3)
    (if (is-eq target-form form-type-machine)
      (* base-evolution-karma-cost 2)
      base-evolution-karma-cost
    )
  )
)

;; Retrieve current transaction counter for soul
(define-private (get-transaction-counter (soul-id uint))
  (default-to u0 (get next-id (map-get? soul-transaction-counter { soul-id: soul-id })))
)

;; Increment and return new transaction ID
(define-private (increment-transaction-counter (soul-id uint))
  (let ((current-counter (get-transaction-counter soul-id)))
    (map-set soul-transaction-counter 
      { soul-id: soul-id }
      { next-id: (+ current-counter u1) }
    )
    (+ current-counter u1)
  )
)

;; Add soul to owner's collection list
(define-private (add-soul-to-owner (owner principal) (soul-id uint))
  (let ((current-list (default-to (list) (get soul-list (map-get? owner-souls { owner: owner })))))
    (map-set owner-souls
      { owner: owner }
      { soul-list: (unwrap-panic (as-max-len? (append current-list soul-id) u100)) }
    )
  )
)

;; Record important system event to audit log
(define-private (record-event (soul-id uint) (event-type (string-ascii 64)) (description (string-ascii 256)) (metadata (string-ascii 512)))
  (let ((next-event-id (+ (var-get global-event-id) u1)))
    (if (is-valid-soul-id soul-id)
      (begin
        (var-set global-event-id next-event-id)
        (map-set event-log
          { event-id: next-event-id }
          {
            soul-id: soul-id,
            event-type: event-type,
            event-description: description,
            block-height: block-height,
            metadata: metadata
          }
        )
        next-event-id
      )
      u0
    )
  )
)

;; Create new soul entity with initial configuration
(define-public (create-soul (soul-description (string-ascii 256)))
  (let ((new-soul-id (get-next-soul-id))
        (final-description (if (> (len soul-description) u0) soul-description "A newly awakened soul")))
    (asserts! (not (check-maintenance-mode)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (<= (len soul-description) u256) ERR-INVALID-PARAMETERS)
    
    (map-set souls
      { soul-id: new-soul-id }
      {
        owner: tx-sender,
        birth-block: block-height,
        current-form: form-type-human,
        lifetime-count: u1,
        karma-balance: 0,
        current-state: soul-state-active,
        last-evolution-block: block-height,
        current-realm: realm-physical,
        power-level: u100,
        bound-contract: none,
        description: final-description
      }
    )
    
    (add-soul-to-owner tx-sender new-soul-id)
    (record-event new-soul-id "soul-created" "New soul entity initialized" final-description)
    (ok new-soul-id)
  )
)

;; Evolve soul to new form and optionally change realm
(define-public (evolve-soul (soul-id uint) (new-form uint) (new-realm uint))
  (let ((soul-data (unwrap! (map-get? souls { soul-id: soul-id }) ERR-SOUL-NOT-FOUND))
        (karma-cost (calculate-evolution-cost new-form)))
    (asserts! (not (check-maintenance-mode)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner soul-data) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-form-type new-form) ERR-INVALID-FORM-TYPE)
    (asserts! (is-valid-realm new-realm) ERR-INVALID-REALM)
    (asserts! (>= (get karma-balance soul-data) karma-cost) ERR-INSUFFICIENT-KARMA)
    (asserts! (>= block-height (+ (get last-evolution-block soul-data) evolution-cooldown-blocks)) ERR-EVOLUTION-ON-COOLDOWN)
    (asserts! (is-none (get bound-contract soul-data)) ERR-SOUL-IS-BOUND)
    
    ;; Close current incarnation record
    (match (map-get? incarnation-records { soul-id: soul-id, incarnation-number: (get lifetime-count soul-data) })
      current-life
      (map-set incarnation-records
        { soul-id: soul-id, incarnation-number: (get lifetime-count soul-data) }
        (merge current-life { death-block: (some block-height) })
      )
      true
    )
    
    ;; Update soul with new form and attributes
    (map-set souls
      { soul-id: soul-id }
      (merge soul-data {
        current-form: new-form,
        lifetime-count: (+ (get lifetime-count soul-data) u1),
        karma-balance: (- (get karma-balance soul-data) karma-cost),
        current-state: soul-state-active,
        last-evolution-block: block-height,
        current-realm: new-realm,
        power-level: (+ (get power-level soul-data) u10)
      })
    )
    
    ;; Create new incarnation record
    (map-set incarnation-records
      { soul-id: soul-id, incarnation-number: (+ (get lifetime-count soul-data) u1) }
      {
        form-type: new-form,
        birth-block: block-height,
        death-block: none,
        karma-earned: 0,
        realm-location: new-realm,
        achievements: (list),
        life-story: ""
      }
    )
    
    (record-event soul-id "soul-evolved" "Soul evolved to new form" 
      (concat (concat "Form: " (uint-to-string new-form)) 
              (concat ", Realm: " (uint-to-string new-realm))))
    (ok true)
  )
)

;; Award karma points to soul entity
(define-public (award-karma (soul-id uint) (karma-amount int) (reason (string-ascii 128)))
  (let ((soul-data (unwrap! (map-get? souls { soul-id: soul-id }) ERR-SOUL-NOT-FOUND))
        (final-reason (if (> (len reason) u0) reason "Karma awarded"))
        (transaction-id (increment-transaction-counter soul-id)))
    (asserts! (not (check-maintenance-mode)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-valid-karma-amount karma-amount) ERR-INVALID-AMOUNT)
    (asserts! (<= (len reason) u128) ERR-INVALID-PARAMETERS)
    
    ;; Update soul karma balance
    (map-set souls
      { soul-id: soul-id }
      (merge soul-data {
        karma-balance: (+ (get karma-balance soul-data) karma-amount)
      })
    )
    
    ;; Record karma transaction in ledger
    (map-set karma-ledger
      { soul-id: soul-id, transaction-id: transaction-id }
      {
        amount: karma-amount,
        reason: final-reason,
        block-height: block-height,
        initiator: tx-sender
      }
    )
    
    ;; Update current incarnation karma tracking
    (match (map-get? incarnation-records { soul-id: soul-id, incarnation-number: (get lifetime-count soul-data) })
      current-life
      (map-set incarnation-records
        { soul-id: soul-id, incarnation-number: (get lifetime-count soul-data) }
        (merge current-life { karma-earned: (+ (get karma-earned current-life) karma-amount) })
      )
      true
    )
    
    (record-event soul-id "karma-awarded" final-reason (int-to-string karma-amount))
    (ok true)
  )
)

;; Transfer soul ownership to new address
(define-public (transfer-soul (soul-id uint) (new-owner principal))
  (let ((soul-data (unwrap! (map-get? souls { soul-id: soul-id }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (check-maintenance-mode)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner soul-data) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-none (get bound-contract soul-data)) ERR-SOUL-IS-BOUND)
    (asserts! (not (is-eq new-owner tx-sender)) ERR-INVALID-PARAMETERS)
    
    (map-set souls
      { soul-id: soul-id }
      (merge soul-data { owner: new-owner })
    )
    
    (add-soul-to-owner new-owner soul-id)
    (record-event soul-id "ownership-transferred" "Soul transferred to new owner" 
      (principal-to-string new-owner))
    (ok true)
  )
)

;; Bind soul to external smart contract
(define-public (bind-soul-to-contract (soul-id uint) (contract principal))
  (let ((soul-data (unwrap! (map-get? souls { soul-id: soul-id }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (check-maintenance-mode)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner soul-data) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-none (get bound-contract soul-data)) ERR-SOUL-IS-BOUND)
    (asserts! (not (is-eq contract tx-sender)) ERR-INVALID-PARAMETERS)
    
    (map-set souls
      { soul-id: soul-id }
      (merge soul-data { 
        bound-contract: (some contract),
        current-state: soul-state-bound
      })
    )
    
    (record-event soul-id "soul-bound" "Soul bound to contract" 
      (principal-to-string contract))
    (ok true)
  )
)

;; Release soul from contract binding
(define-public (unbind-soul-from-contract (soul-id uint))
  (let ((soul-data (unwrap! (map-get? souls { soul-id: soul-id }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (check-maintenance-mode)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner soul-data) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-some (get bound-contract soul-data)) ERR-SOUL-NOT-FOUND)
    
    (map-set souls
      { soul-id: soul-id }
      (merge soul-data { 
        bound-contract: none,
        current-state: soul-state-active
      })
    )
    
    (record-event soul-id "soul-unbound" "Soul released from contract" "")
    (ok true)
  )
)

;; Establish relationship between two souls
(define-public (create-soul-bond (first-soul uint) (second-soul uint) (relationship-type uint))
  (let ((first-data (unwrap! (map-get? souls { soul-id: first-soul }) ERR-SOUL-NOT-FOUND))
        (second-data (unwrap! (map-get? souls { soul-id: second-soul }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (check-maintenance-mode)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id first-soul) ERR-INVALID-PARAMETERS)
    (asserts! (is-valid-soul-id second-soul) ERR-INVALID-PARAMETERS)
    (asserts! (not (is-eq first-soul second-soul)) ERR-INVALID-PARAMETERS)
    (asserts! (is-valid-relationship-type relationship-type) ERR-INVALID-PARAMETERS)
    (asserts! (or (is-eq (get owner first-data) tx-sender) (is-eq (get owner second-data) tx-sender)) ERR-UNAUTHORIZED-ACCESS)
    
    (map-set soul-relationships
      { first-soul: first-soul, second-soul: second-soul }
      {
        relationship-type: relationship-type,
        bond-strength: u1,
        established-at: block-height
      }
    )
    
    (record-event first-soul "bond-created" "Soul relationship established" 
      (concat "Connected to soul: " (uint-to-string second-soul)))
    (ok true)
  )
)

;; Retrieve complete soul data
(define-read-only (get-soul (soul-id uint))
  (if (is-valid-soul-id soul-id)
    (map-get? souls { soul-id: soul-id })
    none
  )
)

;; Retrieve specific incarnation record
(define-read-only (get-incarnation (soul-id uint) (incarnation-number uint))
  (if (and (is-valid-soul-id soul-id) (> incarnation-number u0))
    (map-get? incarnation-records { soul-id: soul-id, incarnation-number: incarnation-number })
    none
  )
)

;; Retrieve karma transaction record
(define-read-only (get-karma-transaction (soul-id uint) (transaction-id uint))
  (if (and (is-valid-soul-id soul-id) (> transaction-id u0))
    (map-get? karma-ledger { soul-id: soul-id, transaction-id: transaction-id })
    none
  )
)

;; Retrieve soul relationship data
(define-read-only (get-soul-bond (first-soul uint) (second-soul uint))
  (if (and (is-valid-soul-id first-soul) (is-valid-soul-id second-soul))
    (map-get? soul-relationships { first-soul: first-soul, second-soul: second-soul })
    none
  )
)

;; Retrieve all souls owned by address
(define-read-only (get-owner-souls (owner principal))
  (map-get? owner-souls { owner: owner })
)

;; Retrieve event log entry
(define-read-only (get-event (event-id uint))
  (if (> event-id u0)
    (map-get? event-log { event-id: event-id })
    none
  )
)

;; Retrieve system-wide statistics
(define-read-only (get-system-stats)
  {
    total-souls: (var-get total-souls-created),
    evolution-fee: (var-get evolution-fee-amount),
    maintenance-mode: (var-get is-maintenance-mode),
    total-events: (var-get global-event-id)
  }
)

;; Check if soul can evolve to target form
(define-read-only (check-evolution-eligibility (soul-id uint) (target-form uint))
  (if (and (is-valid-soul-id soul-id) (is-valid-form-type target-form))
    (match (map-get? souls { soul-id: soul-id })
      soul-data
      (let ((karma-required (calculate-evolution-cost target-form)))
        {
          is-eligible: (and 
            (>= (get karma-balance soul-data) karma-required)
            (>= block-height (+ (get last-evolution-block soul-data) evolution-cooldown-blocks))
            (is-none (get bound-contract soul-data))
          ),
          karma-required: karma-required,
          karma-available: (get karma-balance soul-data),
          blocks-remaining: (if (>= block-height (+ (get last-evolution-block soul-data) evolution-cooldown-blocks))
            u0
            (- (+ (get last-evolution-block soul-data) evolution-cooldown-blocks) block-height)
          )
        }
      )
      { is-eligible: false, karma-required: 0, karma-available: 0, blocks-remaining: u0 }
    )
    { is-eligible: false, karma-required: 0, karma-available: 0, blocks-remaining: u0 }
  )
)

;; Enable or disable maintenance mode
(define-public (set-maintenance-mode (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (var-set is-maintenance-mode enabled)
    (ok true)
  )
)

;; Update evolution fee amount
(define-public (set-evolution-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-fee-amount new-fee) ERR-INVALID-AMOUNT)
    (var-set evolution-fee-amount new-fee)
    (ok true)
  )
)

;; Administrative function to adjust soul karma
(define-public (admin-adjust-karma (soul-id uint) (karma-adjustment int) (reason (string-ascii 128)))
  (let ((soul-data (unwrap! (map-get? souls { soul-id: soul-id }) ERR-SOUL-NOT-FOUND))
        (final-reason (if (> (len reason) u0) reason "Admin karma adjustment"))
        (transaction-id (increment-transaction-counter soul-id)))
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-soul-id soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (and (>= karma-adjustment -1000000) (<= karma-adjustment 1000000)) ERR-INVALID-AMOUNT)
    (asserts! (<= (len reason) u128) ERR-INVALID-PARAMETERS)
    
    (map-set souls
      { soul-id: soul-id }
      (merge soul-data {
        karma-balance: (+ (get karma-balance soul-data) karma-adjustment)
      })
    )
    
    (map-set karma-ledger
      { soul-id: soul-id, transaction-id: transaction-id }
      {
        amount: karma-adjustment,
        reason: final-reason,
        block-height: block-height,
        initiator: tx-sender
      }
    )
    
    (record-event soul-id "admin-karma-adjustment" final-reason (int-to-string karma-adjustment))
    (ok true)
  )
)

;; Convert unsigned integer to string representation
(define-private (uint-to-string (value uint))
  (if (is-eq value u0) "0"
    (if (is-eq value u1) "1"
      (if (is-eq value u2) "2"
        (if (is-eq value u3) "3"
          (if (is-eq value u4) "4"
            (if (is-eq value u5) "5"
              (if (is-eq value u6) "6"
                (if (is-eq value u7) "7"
                  (if (is-eq value u8) "8"
                    (if (is-eq value u9) "9"
                      "NUMBER"
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)

;; Convert signed integer to string representation
(define-private (int-to-string (value int))
  (if (> value 0)
    (uint-to-string (to-uint value))
    (concat "-" (uint-to-string (to-uint (- value))))
  )
)

;; Convert principal to string representation
(define-private (principal-to-string (address principal))
  "ADDRESS"
)