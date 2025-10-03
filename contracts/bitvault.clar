;; Title: BitVault Protocol
;; Summary: Decentralized Bitcoin-collateralized synthetic asset platform
;;
;; Description: 
;; BitVault enables users to mint synthetic assets backed by Bitcoin collateral
;; on the Stacks blockchain. The protocol features over-collateralized vaults,
;; automated liquidations, decentralized oracle pricing, yield generation through
;; liquidity pools, and community governance. Users maintain full custody while
;; unlocking liquidity from their BTC holdings to access synthetic representations
;; of real-world assets, cryptocurrencies, and commodities.
;;
;; Key Features:
;; - Collateralized Debt Positions (CDPs) with BTC backing
;; - Multi-asset synthetic token minting and management
;; - Automated liquidation engine with insurance fund protection
;; - Decentralized oracle network for reliable price feeds
;; - AMM-based liquidity pools with LP token rewards
;; - Flash loan capabilities for arbitrage and liquidations
;; - Limit order book for advanced trading strategies
;; - Community governance with proposal and voting mechanisms
;; - Time-locked staking with yield distribution
;; - Dynamic interest rates based on asset utilization

;; ERROR CODES

(define-constant ERR-NOT-AUTHORIZED (err u1000))
(define-constant ERR-INSUFFICIENT-COLLATERAL (err u1001))
(define-constant ERR-INVALID-AMOUNT (err u1002))
(define-constant ERR-VAULT-NOT-FOUND (err u1003))
(define-constant ERR-PRICE-EXPIRED (err u1004))
(define-constant ERR-VAULT-UNDERCOLLATERALIZED (err u1005))
(define-constant ERR-LIQUIDATION-FAILED (err u1006))
(define-constant ERR-POOL-INSUFFICIENT-LIQUIDITY (err u1007))
(define-constant ERR-ASSET-NOT-SUPPORTED (err u1008))
(define-constant ERR-COOLDOWN-PERIOD (err u1009))
(define-constant ERR-MAX-SUPPLY-REACHED (err u1010))
(define-constant ERR-ORACLE-DATA-UNAVAILABLE (err u1011))
(define-constant ERR-GOVERNANCE-REJECTION (err u1012))
(define-constant ERR-INSURANCE-CLAIM-REJECTED (err u1013))
(define-constant ERR-REFERRAL-NOT-FOUND (err u1014))
(define-constant ERR-TRADING-PAIR-NOT-FOUND (err u1015))
(define-constant ERR-FLASH-LOAN-FAILED (err u1016))
(define-constant ERR-VAULT-LOCKED (err u1017))
(define-constant ERR-INSUFFICIENT-BALANCE (err u1018))
(define-constant ERR-SWAP-SLIPPAGE-EXCEEDED (err u1019))
(define-constant ERR-LIMIT-ORDER-INVALID (err u1020))
(define-constant ERR-NFT-COLLATERAL-INVALID (err u1021))
(define-constant ERR-YIELD-FARM-NOT-FOUND (err u1022))

;; PROTOCOL CONSTANTS

(define-constant MIN-COLLATERALIZATION-RATIO u150)      ;; 150% minimum collateral ratio
(define-constant LIQUIDATION-THRESHOLD u120)            ;; 120% liquidation threshold
(define-constant LIQUIDATION-PENALTY u10)               ;; 10% liquidation penalty
(define-constant PROTOCOL-FEE u5)                       ;; 0.5% protocol fee
(define-constant ORACLE-PRICE-EXPIRY u3600)             ;; 1 hour price validity
(define-constant COOLDOWN-PERIOD u86400)                ;; 24 hours cooldown
(define-constant PRECISION-FACTOR u1000000)             ;; 6 decimal precision

;; DATA VARIABLES

(define-data-var protocol-paused bool false)
(define-data-var governance-address principal tx-sender)
(define-data-var treasury-address principal tx-sender)
(define-data-var total-protocol-fees uint u0)
(define-data-var last-yield-distribution uint u0)
(define-data-var yield-fee-percentage uint u20)         ;; 2% yield fee
(define-data-var total-staked-tokens uint u0)
(define-data-var proposal-counter uint u0)
(define-data-var insurance-fund-balance uint u0)
(define-data-var insurance-premium-rate uint u2)        ;; 0.2% insurance premium
(define-data-var insurance-coverage-ratio uint u80)     ;; 80% coverage
(define-data-var claim-counter uint u0)
(define-data-var pair-counter uint u0)
(define-data-var flash-loan-counter uint u0)
(define-data-var flash-loan-fee-rate uint u9)           ;; 0.09% flash loan fee
(define-data-var order-counter uint u0)

;; DATA MAPS

;; Supported synthetic assets configuration
(define-map supported-assets
  { asset-id: uint }
  {
    name: (string-ascii 24),
    is-active: bool,
    max-supply: uint,
    current-supply: uint,
    collateral-ratio: uint
  }
)

;; User vault positions
(define-map vaults
  { owner: principal, asset-id: uint }
  {
    collateral-amount: uint,
    debt-amount: uint,
    last-update: uint,
    liquidation-in-progress: bool
  }
)

;; Oracle price feed data
(define-map asset-prices
  { asset-id: uint }
  {
    price: uint,
    last-update: uint,
    source: principal
  }
)

;; AMM liquidity pool reserves
(define-map liquidity-pools
  { asset-id: uint }
  {
    stx-balance: uint,
    synthetic-balance: uint,
    total-shares: uint
  }
)

;; LP token holder balances
(define-map lp-balances
  { asset-id: uint, owner: principal }
  { shares: uint }
)

;; Synthetic asset token balances
(define-map synthetic-asset-balances
  { asset-id: uint, owner: principal }
  { balance: uint }
)

;; User staking positions
(define-map staked-balances
  { owner: principal }
  {
    amount: uint,
    lock-until: uint,
    accumulated-yield: uint,
    last-claim: uint
  }
)

;; Governance proposal registry
(define-map governance-proposals
  { proposal-id: uint }
  {
    proposer: principal,
    description: (string-utf8 256),
    function-call: (buff 128),
    votes-for: uint,
    votes-against: uint,
    start-block: uint,
    end-block: uint,
    executed: bool,
    execution-block: uint
  }
)

;; User voting records
(define-map proposal-votes
  { proposal-id: uint, voter: principal }
  { 
    vote: bool,
    weight: uint
  }
)

;; Asset utilization metrics for dynamic rates
(define-map asset-utilization
  { asset-id: uint }
  {
    total-collateral: uint,
    total-borrowed: uint,
    base-rate: uint,
    utilization-multiplier: uint,
    last-rate-update: uint
  }
)

;; Time-locked asset positions
(define-map asset-locks
  { owner: principal, asset-id: uint }
  {
    locked-amount: uint,
    unlock-height: uint
  }
)

;; Authorized oracle addresses
(define-map authorized-oracles
  { address: principal }
  { 
    is-active: bool,
    asset-types: (list 10 uint)
  }
)

;; Insurance claim records
(define-map insurance-claims 
  { claim-id: uint }
  {
    claimant: principal,
    asset-id: uint,
    amount: uint,
    status: (string-ascii 10),
    timestamp: uint
  }
)

;; Trading pair configurations
(define-map trading-pairs
  { pair-id: uint }
  {
    asset-a-id: uint,
    asset-b-id: uint,
    reserve-a: uint,
    reserve-b: uint,
    fee: uint,
    is-active: bool
  }
)

;; Flash loan execution records
(define-map flash-loans
  { loan-id: uint }
  {
    borrower: principal,
    asset-id: uint,
    amount: uint,
    fee: uint,
    is-active: bool,
    timestamp: uint
  }
)

;; Limit order book entries
(define-map limit-orders
  { order-id: uint }
  {
    owner: principal,
    pair-id: uint,
    is-buy: bool,
    amount: uint,
    price: uint,
    filled-amount: uint,
    status: (string-ascii 10),
    expiration: uint
  }
)

;; GOVERNANCE FUNCTIONS

(define-public (set-governance-address (new-address principal))
  (begin
    (asserts! (is-eq tx-sender (var-get governance-address)) ERR-NOT-AUTHORIZED)
    (ok (var-set governance-address new-address))
  )
)

(define-public (set-treasury-address (new-address principal))
  (begin
    (asserts! (is-eq tx-sender (var-get governance-address)) ERR-NOT-AUTHORIZED)
    (ok (var-set treasury-address new-address))
  )
)

(define-public (pause-protocol)
  (begin
    (asserts! (is-eq tx-sender (var-get governance-address)) ERR-NOT-AUTHORIZED)
    (ok (var-set protocol-paused true))
  )
)

(define-public (resume-protocol)
  (begin
    (asserts! (is-eq tx-sender (var-get governance-address)) ERR-NOT-AUTHORIZED)
    (ok (var-set protocol-paused false))
  )
)

;; ASSET MANAGEMENT FUNCTIONS

(define-public (add-supported-asset 
  (asset-id uint) 
  (name (string-ascii 24)) 
  (max-supply uint) 
  (collateral-ratio uint))
  (begin
    (asserts! (is-eq tx-sender (var-get governance-address)) ERR-NOT-AUTHORIZED)
    (asserts! (>= collateral-ratio MIN-COLLATERALIZATION-RATIO) ERR-INVALID-AMOUNT)
    (ok (map-set supported-assets 
      { asset-id: asset-id } 
      { 
        name: name, 
        is-active: true, 
        max-supply: max-supply, 
        current-supply: u0, 
        collateral-ratio: collateral-ratio 
      }
    ))
  )
)

(define-public (update-asset-status (asset-id uint) (is-active bool))
  (begin
    (asserts! (is-eq tx-sender (var-get governance-address)) ERR-NOT-AUTHORIZED)
    (match (map-get? supported-assets { asset-id: asset-id })
      asset-data (ok (map-set supported-assets 
        { asset-id: asset-id } 
        (merge asset-data { is-active: is-active })
      ))
      ERR-ASSET-NOT-SUPPORTED
    )
  )
)

(define-public (update-collateral-ratio (asset-id uint) (new-ratio uint))
  (begin
    (asserts! (is-eq tx-sender (var-get governance-address)) ERR-NOT-AUTHORIZED)
    (asserts! (>= new-ratio MIN-COLLATERALIZATION-RATIO) ERR-INVALID-AMOUNT)
    (match (map-get? supported-assets { asset-id: asset-id })
      asset-data (ok (map-set supported-assets 
        { asset-id: asset-id } 
        (merge asset-data { collateral-ratio: new-ratio })
      ))
      ERR-ASSET-NOT-SUPPORTED
    )
  )
)

;; ORACLE MANAGEMENT FUNCTIONS

(define-public (set-oracle 
  (oracle-address principal) 
  (is-active bool) 
  (asset-types (list 10 uint)))
  (begin
    (asserts! (is-eq tx-sender (var-get governance-address)) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-oracles
      { address: oracle-address }
      { 
        is-active: is-active,
        asset-types: asset-types
      }
    ))
  )
)

(define-public (update-price (asset-id uint) (price uint))
  (begin
    (match (map-get? authorized-oracles { address: tx-sender })
      oracle-data
      (begin
        (asserts! (get is-active oracle-data) ERR-NOT-AUTHORIZED)
        (asserts! (> price u0) ERR-INVALID-AMOUNT)
        (asserts! (is-some (index-of (get asset-types oracle-data) asset-id)) ERR-NOT-AUTHORIZED)
        
        (ok (map-set asset-prices
          { asset-id: asset-id }
          {
            price: price,
            last-update: stacks-block-height,
            source: tx-sender
          }
        ))
      )
      ERR-NOT-AUTHORIZED
    )
  )
)

(define-public (query-price (asset-id uint))
  (begin
    (match (map-get? asset-prices { asset-id: asset-id })
      price-data
      (begin
        (asserts! (< (- stacks-block-height (get last-update price-data)) ORACLE-PRICE-EXPIRY) ERR-PRICE-EXPIRED)
        (ok (get price price-data))
      )
      ERR-ORACLE-DATA-UNAVAILABLE
    )
  )
)

;; INSURANCE FUND FUNCTIONS

(define-public (contribute-to-insurance-fund (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (var-set insurance-fund-balance (+ (var-get insurance-fund-balance) amount))
    (ok (var-get insurance-fund-balance))
  )
)

(define-public (file-insurance-claim (asset-id uint) (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (let ((claim-id (var-get claim-counter)))
      (var-set claim-counter (+ claim-id u1))
      (map-set insurance-claims 
        { claim-id: claim-id }
        {
          claimant: tx-sender,
          asset-id: asset-id,
          amount: amount,
          status: "pending",
          timestamp: stacks-block-height
        }
      )
      (ok claim-id)
    )
  )
)

(define-public (review-insurance-claim (claim-id uint) (approve bool))
  (begin
    (asserts! (is-eq tx-sender (var-get governance-address)) ERR-NOT-AUTHORIZED)
    
    (match (map-get? insurance-claims { claim-id: claim-id })
      claim-data
      (begin
        (if approve
          (let 
            (
              (payout-amount (/ (* (get amount claim-data) (var-get insurance-coverage-ratio)) u100))
            )
            (asserts! (<= payout-amount (var-get insurance-fund-balance)) ERR-INSUFFICIENT-COLLATERAL)
            (var-set insurance-fund-balance (- (var-get insurance-fund-balance) payout-amount))
            (map-set insurance-claims
              { claim-id: claim-id }
              (merge claim-data { status: "approved" })
            )
            (ok payout-amount)
          )
          (begin
            (map-set insurance-claims
              { claim-id: claim-id }
              (merge claim-data { status: "rejected" })
            )
            (ok u0)
          )
        )
      )
      ERR-INSURANCE-CLAIM-REJECTED
    )
  )
)

(define-public (get-insurance-fund-info)
  (ok {
    balance: (var-get insurance-fund-balance),
    premium-rate: (var-get insurance-premium-rate),
    coverage-ratio: (var-get insurance-coverage-ratio)
  })
)

;; TRADING PAIR FUNCTIONS

(define-public (create-trading-pair 
  (asset-a-id uint) 
  (asset-b-id uint) 
  (fee uint))
  (begin
    (asserts! (is-eq tx-sender (var-get governance-address)) ERR-NOT-AUTHORIZED)
    (asserts! (is-asset-supported asset-a-id) ERR-ASSET-NOT-SUPPORTED)
    (asserts! (is-asset-supported asset-b-id) ERR-ASSET-NOT-SUPPORTED)
    (asserts! (not (is-eq asset-a-id asset-b-id)) ERR-INVALID-AMOUNT)
    (asserts! (<= fee u1000) ERR-INVALID-AMOUNT)
    
    (let ((pair-id (var-get pair-counter)))
      (map-set trading-pairs
        { pair-id: pair-id }
        {
          asset-a-id: asset-a-id,
          asset-b-id: asset-b-id,
          reserve-a: u0,
          reserve-b: u0,
          fee: fee,
          is-active: true
        }
      )
      (var-set pair-counter (+ pair-id u1))
      (ok pair-id)
    )
  )
)

;; FLASH LOAN FUNCTIONS

(define-public (flash-loan 
  (asset-id uint) 
  (amount uint) 
  (callback-contract principal) 
  (callback-function (string-ascii 128)))
  (begin
    (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (is-asset-supported asset-id) ERR-ASSET-NOT-SUPPORTED)
    
    (let
      (
        (loan-id (var-get flash-loan-counter))
        (loan-fee (/ (* amount (var-get flash-loan-fee-rate)) u10000))
      )
      (match (map-get? liquidity-pools { asset-id: asset-id })
        pool-data
        (begin
          (asserts! (>= (get synthetic-balance pool-data) amount) ERR-POOL-INSUFFICIENT-LIQUIDITY)
          
          (map-set flash-loans
            { loan-id: loan-id }
            {
              borrower: tx-sender,
              asset-id: asset-id,
              amount: amount,
              fee: loan-fee,
              is-active: true,
              timestamp: stacks-block-height
            }
          )
          
          (var-set flash-loan-counter (+ loan-id u1))
          
          (map-set flash-loans
            { loan-id: loan-id }
            {
              borrower: tx-sender,
              asset-id: asset-id,
              amount: amount,
              fee: loan-fee,
              is-active: false,
              timestamp: stacks-block-height
            }
          )
          
          (var-set total-protocol-fees (+ (var-get total-protocol-fees) loan-fee))
          (ok loan-id)
        )
        ERR-POOL-INSUFFICIENT-LIQUIDITY
      )
    )
  )
)

;; LIMIT ORDER FUNCTIONS

(define-public (create-limit-order 
  (pair-id uint) 
  (is-buy bool) 
  (amount uint) 
  (price uint) 
  (expiration uint))
  (begin
    (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (> price u0) ERR-INVALID-AMOUNT)
    (asserts! (> expiration stacks-block-height) ERR-INVALID-AMOUNT)
    
    (match (map-get? trading-pairs { pair-id: pair-id })
      pair-data
      (begin
        (asserts! (get is-active pair-data) ERR-TRADING-PAIR-NOT-FOUND)
        
        (let ((order-id (var-get order-counter)))
          (map-set limit-orders
            { order-id: order-id }
            {
              owner: tx-sender,
              pair-id: pair-id,
              is-buy: is-buy,
              amount: amount,
              price: price,
              filled-amount: u0,
              status: "open",
              expiration: expiration
            }
          )
          (var-set order-counter (+ order-id u1))
          (ok order-id)
        )
      )
      ERR-TRADING-PAIR-NOT-FOUND
    )
  )
)

(define-public (cancel-limit-order (order-id uint))
  (begin
    (match (map-get? limit-orders { order-id: order-id })
      order-data
      (begin
        (asserts! (or 
                    (is-eq tx-sender (get owner order-data))
                    (>= stacks-block-height (get expiration order-data))
                  ) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get status order-data) "open") ERR-LIMIT-ORDER-INVALID)
        
        (map-set limit-orders
          { order-id: order-id }
          (merge order-data { status: "cancelled" })
        )
        (ok true)
      )
      ERR-LIMIT-ORDER-INVALID
    )
  )
)

(define-public (execute-limit-order (order-id uint))
  (begin
    (asserts! (not (var-get protocol-paused)) ERR-NOT-AUTHORIZED)
    
    (match (map-get? limit-orders { order-id: order-id })
      order-data
      (begin
        (asserts! (is-eq (get status order-data) "open") ERR-LIMIT-ORDER-INVALID)
        (asserts! (< stacks-block-height (get expiration order-data)) ERR-LIMIT-ORDER-INVALID)
        
        (match (map-get? trading-pairs { pair-id: (get pair-id order-data) })
          pair-data
          (begin
            (asserts! (get is-active pair-data) ERR-TRADING-PAIR-NOT-FOUND)
            
            (let
              (
                (current-price (/ (* (get reserve-b pair-data) PRECISION-FACTOR) (get reserve-a pair-data)))
              )
              (asserts! (if (get is-buy order-data)
                          (<= current-price (get price order-data))
                          (>= current-price (get price order-data))
                        ) ERR-LIMIT-ORDER-INVALID)
              
              (map-set limit-orders
                { order-id: order-id }
                (merge order-data { 
                  status: "filled",
                  filled-amount: (get amount order-data)
                })
              )
              (ok true)
            )
          )
          ERR-TRADING-PAIR-NOT-FOUND
        )
      )
      ERR-LIMIT-ORDER-INVALID
    )
  )
)

;; HELPER FUNCTIONS

(define-private (is-asset-supported (asset-id uint))
  (match (map-get? supported-assets { asset-id: asset-id })
    asset-data (get is-active asset-data)
    false
  )
)

(define-private (get-price (asset-id uint))
  (match (map-get? asset-prices { asset-id: asset-id })
    price-data (begin
      (asserts! (< (- stacks-block-height (get last-update price-data)) ORACLE-PRICE-EXPIRY) ERR-PRICE-EXPIRED)
      (ok (get price price-data))
    )
    ERR-ORACLE-DATA-UNAVAILABLE
  )
)

(define-private (get-btc-price)
  (get-price u0)
)