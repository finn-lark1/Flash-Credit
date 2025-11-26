;; FlashCredit - Employee Credit Line Management
;; Allows businesses to delegate credit lines to employees with automated repayment

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-insufficient-credit (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-amount (err u105))

;; Data Variables
(define-data-var total-businesses uint u0)

;; Data Maps
(define-map businesses
  { business: principal }
  {
    name: (string-ascii 50),
    total-credit-allocated: uint,
    active: bool
  }
)

(define-map employees
  { business: principal, employee: principal }
  {
    credit-limit: uint,
    credit-used: uint,
    active: bool
  }
)

(define-map transactions
  { tx-id: uint }
  {
    business: principal,
    employee: principal,
    amount: uint,
    repaid: bool,
    block-height: uint
  }
)

(define-data-var next-tx-id uint u0)

;; Private Functions
(define-private (is-business-active (business principal))
  (match (map-get? businesses { business: business })
    entry (get active entry)
    false
  )
)

;; Public Functions - Business Management
(define-public (register-business (name (string-ascii 50)))
  (let
    (
      (business tx-sender)
    )
    (asserts! (is-none (map-get? businesses { business: business })) err-already-exists)
    (map-set businesses
      { business: business }
      {
        name: name,
        total-credit-allocated: u0,
        active: true
      }
    )
    (var-set total-businesses (+ (var-get total-businesses) u1))
    (ok true)
  )
)

;; Delegate credit line to employee
(define-public (delegate-credit (employee principal) (credit-limit uint))
  (let
    (
      (business tx-sender)
    )
    (asserts! (> credit-limit u0) err-invalid-amount)
    (asserts! (is-business-active business) err-not-found)
    (map-set employees
      { business: business, employee: employee }
      {
        credit-limit: credit-limit,
        credit-used: u0,
        active: true
      }
    )
    (ok true)
  )
)

;; Update employee credit limit
(define-public (update-credit-limit (employee principal) (new-limit uint))
  (let
    (
      (business tx-sender)
      (employee-data (unwrap! (map-get? employees { business: business, employee: employee }) err-not-found))
    )
    (asserts! (> new-limit u0) err-invalid-amount)
    (asserts! (is-business-active business) err-unauthorized)
    (map-set employees
      { business: business, employee: employee }
      (merge employee-data { credit-limit: new-limit })
    )
    (ok true)
  )
)

;; Employee spends from credit line
(define-public (spend-credit (business principal) (amount uint))
  (let
    (
      (employee tx-sender)
      (employee-data (unwrap! (map-get? employees { business: business, employee: employee }) err-not-found))
      (current-used (get credit-used employee-data))
      (credit-limit (get credit-limit employee-data))
      (new-used (+ current-used amount))
      (tx-id (var-get next-tx-id))
    )
    (asserts! (get active employee-data) err-unauthorized)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= new-used credit-limit) err-insufficient-credit)
    
    ;; Update employee credit used
    (map-set employees
      { business: business, employee: employee }
      (merge employee-data { credit-used: new-used })
    )
    
    ;; Record transaction
    (map-set transactions
      { tx-id: tx-id }
      {
        business: business,
        employee: employee,
        amount: amount,
        repaid: false,
        block-height: stacks-block-height
      }
    )
    
    (var-set next-tx-id (+ tx-id u1))
    (ok tx-id)
  )
)

;; Repay credit (can be called by employee or business)
(define-public (repay-credit (business principal) (employee principal) (amount uint))
  (let
    (
      (employee-data (unwrap! (map-get? employees { business: business, employee: employee }) err-not-found))
      (current-used (get credit-used employee-data))
      (new-used (if (>= current-used amount) (- current-used amount) u0))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (or (is-eq tx-sender business) (is-eq tx-sender employee)) err-unauthorized)
    
    ;; Update employee credit used
    (map-set employees
      { business: business, employee: employee }
      (merge employee-data { credit-used: new-used })
    )
    
    (ok new-used)
  )
)

;; Deactivate employee
(define-public (deactivate-employee (employee principal))
  (let
    (
      (business tx-sender)
      (employee-data (unwrap! (map-get? employees { business: business, employee: employee }) err-not-found))
    )
    (map-set employees
      { business: business, employee: employee }
      (merge employee-data { active: false })
    )
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-business-info (business principal))
  (map-get? businesses { business: business })
)

(define-read-only (get-employee-credit (business principal) (employee principal))
  (map-get? employees { business: business, employee: employee })
)

(define-read-only (get-available-credit (business principal) (employee principal))
  (match (map-get? employees { business: business, employee: employee })
    entry (ok (- (get credit-limit entry) (get credit-used entry)))
    err-not-found
  )
)

(define-read-only (get-transaction (tx-id uint))
  (map-get? transactions { tx-id: tx-id })
)

(define-read-only (get-total-businesses)
  (ok (var-get total-businesses))
)