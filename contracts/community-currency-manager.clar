;; Community Currency Manager Contract
;; Local currency issuance, merchant integration, and community investment

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))

;; Data Variables
(define-data-var next-merchant-id uint u1)
(define-data-var next-transaction-id uint u1)
(define-data-var exchange-rate uint u100)
(define-data-var total-currency-issued uint u0)

;; Data Maps
(define-map users
  principal
  {
    name: (string-ascii 100),
    local-currency-balance: uint,
    stx-balance-deposited: uint,
    total-transactions: uint,
    member-since: uint
  }
)

(define-map merchants
  principal
  {
    merchant-id: uint,
    business-name: (string-ascii 100),
    category: (string-ascii 50),
    verified: bool,
    accepts-local-currency: bool,
    total-sales: uint,
    registered-at: uint
  }
)

(define-map transactions
  uint
  {
    transaction-id: uint,
    from: principal,
    to: principal,
    amount: uint,
    transaction-type: (string-ascii 50),
    timestamp: uint
  }
)

(define-map community-investments
  uint
  {
    investment-id: uint,
    investor: principal,
    business: principal,
    amount: uint,
    interest-rate: uint,
    duration-months: uint,
    started-at: uint,
    repaid: bool
  }
)

;; Public Functions - User Management
(define-public (register-user (name (string-ascii 100)))
  (let
    ((caller tx-sender))
    (asserts! (is-none (map-get? users caller)) err-unauthorized)
    (map-set users caller {
      name: name,
      local-currency-balance: u0,
      stx-balance-deposited: u0,
      total-transactions: u0,
      member-since: stacks-block-height
    })
    (ok true)
  )
)

;; Public Functions - Currency Exchange
(define-public (deposit-stx-for-local-currency (amount uint))
  (let
    ((caller tx-sender)
     (user-data (unwrap! (map-get? users caller) err-not-found))
     (local-currency-amount (/ (* amount (var-get exchange-rate)) u100)))
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount caller (as-contract tx-sender)))
    (map-set users caller
      (merge user-data {
        local-currency-balance: (+ (get local-currency-balance user-data) local-currency-amount),
        stx-balance-deposited: (+ (get stx-balance-deposited user-data) amount)
      }))
    (var-set total-currency-issued (+ (var-get total-currency-issued) local-currency-amount))
    (ok local-currency-amount)
  )
)

(define-public (redeem-local-currency-for-stx (local-amount uint))
  (let
    ((caller tx-sender)
     (user-data (unwrap! (map-get? users caller) err-not-found))
     (stx-amount (/ (* local-amount u100) (var-get exchange-rate))))
    (asserts! (>= (get local-currency-balance user-data) local-amount) err-insufficient-balance)
    (try! (as-contract (stx-transfer? stx-amount tx-sender caller)))
    (map-set users caller
      (merge user-data {
        local-currency-balance: (- (get local-currency-balance user-data) local-amount)
      }))
    (ok stx-amount)
  )
)

;; Public Functions - Transactions
(define-public (transfer-local-currency (recipient principal) (amount uint))
  (let
    ((caller tx-sender)
     (sender-data (unwrap! (map-get? users caller) err-not-found))
     (recipient-data (unwrap! (map-get? users recipient) err-not-found))
     (transaction-id (var-get next-transaction-id)))
    (asserts! (>= (get local-currency-balance sender-data) amount) err-insufficient-balance)
    (map-set users caller
      (merge sender-data {
        local-currency-balance: (- (get local-currency-balance sender-data) amount),
        total-transactions: (+ (get total-transactions sender-data) u1)
      }))
    (map-set users recipient
      (merge recipient-data {
        local-currency-balance: (+ (get local-currency-balance recipient-data) amount)
      }))
    (map-set transactions transaction-id {
      transaction-id: transaction-id,
      from: caller,
      to: recipient,
      amount: amount,
      transaction-type: "transfer",
      timestamp: stacks-block-height
    })
    (var-set next-transaction-id (+ transaction-id u1))
    (ok transaction-id)
  )
)

;; Public Functions - Merchant Management
(define-public (register-merchant (business-name (string-ascii 100)) (category (string-ascii 50)))
  (let
    ((merchant-id (var-get next-merchant-id))
     (caller tx-sender))
    (asserts! (is-none (map-get? merchants caller)) err-unauthorized)
    (map-set merchants caller {
      merchant-id: merchant-id,
      business-name: business-name,
      category: category,
      verified: false,
      accepts-local-currency: true,
      total-sales: u0,
      registered-at: stacks-block-height
    })
    (var-set next-merchant-id (+ merchant-id u1))
    (ok merchant-id)
  )
)

(define-public (verify-merchant (merchant principal))
  (let
    ((merchant-data (unwrap! (map-get? merchants merchant) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set merchants merchant (merge merchant-data { verified: true }))
    (ok true)
  )
)

(define-public (merchant-sale (customer principal) (amount uint))
  (let
    ((caller tx-sender)
     (merchant-data (unwrap! (map-get? merchants caller) err-not-found))
     (customer-data (unwrap! (map-get? users customer) err-not-found)))
    (asserts! (get verified merchant-data) err-unauthorized)
    (asserts! (>= (get local-currency-balance customer-data) amount) err-insufficient-balance)
    (map-set users customer
      (merge customer-data {
        local-currency-balance: (- (get local-currency-balance customer-data) amount)
      }))
    (map-set users caller
      (merge (default-to 
        { name: "", local-currency-balance: u0, stx-balance-deposited: u0, total-transactions: u0, member-since: u0 }
        (map-get? users caller))
        { local-currency-balance: (+ 
          (get local-currency-balance (default-to 
            { name: "", local-currency-balance: u0, stx-balance-deposited: u0, total-transactions: u0, member-since: u0 }
            (map-get? users caller))) amount) }))
    (map-set merchants caller
      (merge merchant-data { total-sales: (+ (get total-sales merchant-data) amount) }))
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-user (user principal))
  (map-get? users user)
)

(define-read-only (get-merchant (merchant principal))
  (map-get? merchants merchant)
)

(define-read-only (get-transaction (transaction-id uint))
  (map-get? transactions transaction-id)
)

(define-read-only (get-exchange-rate)
  (ok (var-get exchange-rate))
)

(define-read-only (get-total-currency-issued)
  (ok (var-get total-currency-issued))
)
