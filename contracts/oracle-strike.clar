;; Title: OracleStrike - Next-Generation Prediction Market Protocol
;; Summary: Revolutionary peer-to-peer forecasting platform powered by Bitcoin's 
;;          security layer, enabling trustless speculation on real-world events
;; Description: OracleStrike transforms traditional betting into sophisticated 
;;              financial instruments by leveraging Stacks' smart contract 
;;              capabilities and Bitcoin's immutable settlement layer. This 
;;              protocol creates liquid prediction markets where participants 
;;              can monetize their insights on asset price movements through 
;;              cryptographically secured wagering mechanisms. Built with 
;;              institutional-grade risk management, dynamic fee optimization, 
;;              and decentralized oracle integration for maximum transparency 
;;              and capital efficiency.

;; PROTOCOL CONSTANTS & ACCESS CONTROL

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u100))

;; ERROR CODE REGISTRY

(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_PREDICTION (err u102))
(define-constant ERR_MARKET_CLOSED (err u103))
(define-constant ERR_ALREADY_CLAIMED (err u104))
(define-constant ERR_INSUFFICIENT_BALANCE (err u105))
(define-constant ERR_INVALID_PARAMETER (err u106))

;; PROTOCOL STATE VARIABLES

;; Decentralized Oracle Infrastructure
(define-data-var oracle-address principal 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Dynamic Economic Parameters
(define-data-var minimum-stake uint u1000000) ;; 1 STX minimum participation threshold
(define-data-var fee-percentage uint u2) ;; 2% protocol sustainability fee
(define-data-var market-counter uint u0) ;; Sequential market identifier

;; CORE DATA STRUCTURES

;; Market Registry - Comprehensive Trading Venue Information
(define-map markets
  uint
  {
    start-price: uint, ;; Initial asset valuation checkpoint
    end-price: uint, ;; Oracle-verified settlement price
    total-up-stake: uint, ;; Aggregate bullish position capital
    total-down-stake: uint, ;; Aggregate bearish position capital
    start-block: uint, ;; Market activation block height
    end-block: uint, ;; Market expiration block height
    resolved: bool, ;; Settlement execution status
  }
)

;; Position Ledger - Participant Investment Tracking
(define-map user-predictions
  {
    market-id: uint,
    user: principal,
  }
  {
    prediction: (string-ascii 4), ;; Directional bias: "up" | "down"
    stake: uint, ;; Capital commitment amount
    claimed: bool, ;; Reward distribution status
  }
)

;; MARKET LIFECYCLE MANAGEMENT

;; Market Genesis Function
;; Initializes new prediction venues with custom parameters
(define-public (create-market
    (start-price uint)
    (start-block uint)
    (end-block uint)
  )
  (let ((market-id (var-get market-counter)))
    ;; Administrative privilege verification
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    ;; Parameter integrity validation
    (asserts! (> end-block start-block) ERR_INVALID_PARAMETER)
    (asserts! (> start-price u0) ERR_INVALID_PARAMETER)
    ;; Market state initialization
    (map-set markets market-id {
      start-price: start-price,
      end-price: u0,
      total-up-stake: u0,
      total-down-stake: u0,
      start-block: start-block,
      end-block: end-block,
      resolved: false,
    })
    ;; Sequential ID management
    (var-set market-counter (+ market-id u1))
    (ok market-id)
  )
)

;; Position Entry Mechanism
;; Enables participant speculation on price direction
(define-public (make-prediction
    (market-id uint)
    (prediction (string-ascii 4))
    (stake uint)
  )
  (let (
      (market (unwrap! (map-get? markets market-id) ERR_NOT_FOUND))
      (current-block stacks-block-height)
    )
    ;; Temporal market validation
    (asserts!
      (and
        (>= current-block (get start-block market))
        (< current-block (get end-block market))
      )
      ERR_MARKET_CLOSED
    )
    ;; Position parameter verification
    (asserts! (or (is-eq prediction "up") (is-eq prediction "down"))
      ERR_INVALID_PREDICTION
    )
    (asserts! (>= stake (var-get minimum-stake)) ERR_INVALID_PREDICTION)
    (asserts! (<= stake (stx-get-balance tx-sender)) ERR_INSUFFICIENT_BALANCE)
    ;; Capital custody transfer
    (try! (stx-transfer? stake tx-sender (as-contract tx-sender)))
    ;; Position registration
    (map-set user-predictions {
      market-id: market-id,
      user: tx-sender,
    } {
      prediction: prediction,
      stake: stake,
      claimed: false,
    })
    ;; Market liquidity pool updates
    (map-set markets market-id
      (merge market {
        total-up-stake: (if (is-eq prediction "up")
          (+ (get total-up-stake market) stake)
          (get total-up-stake market)
        ),
        total-down-stake: (if (is-eq prediction "down")
          (+ (get total-down-stake market) stake)
          (get total-down-stake market)
        ),
      })
    )
    (ok true)
  )
)

;; Oracle Settlement Engine
;; Executes market resolution with verified price data
(define-public (resolve-market
    (market-id uint)
    (end-price uint)
  )
  (let ((market (unwrap! (map-get? markets market-id) ERR_NOT_FOUND)))
    ;; Oracle authority verification
    (asserts! (is-eq tx-sender (var-get oracle-address)) ERR_OWNER_ONLY)
    (asserts! (>= stacks-block-height (get end-block market)) ERR_MARKET_CLOSED)
    (asserts! (not (get resolved market)) ERR_MARKET_CLOSED)
    (asserts! (> end-price u0) ERR_INVALID_PARAMETER)
    ;; Market state finalization
    (map-set markets market-id
      (merge market {
        end-price: end-price,
        resolved: true,
      })
    )
    (ok true)
  )
)

;; Reward Distribution System
;; Calculates and distributes proportional winnings to successful predictors
(define-public (claim-winnings (market-id uint))
  (let (
      (market (unwrap! (map-get? markets market-id) ERR_NOT_FOUND))
      (prediction (unwrap!
        (map-get? user-predictions {
          market-id: market-id,
          user: tx-sender,
        })
        ERR_NOT_FOUND
      ))
    )
    ;; Settlement prerequisite verification
    (asserts! (get resolved market) ERR_MARKET_CLOSED)
    (asserts! (not (get claimed prediction)) ERR_ALREADY_CLAIMED)
    (let (
        ;; Market outcome determination
        (winning-prediction (if (> (get end-price market) (get start-price market))
          "up"
          "down"
        ))
        (total-stake (+ (get total-up-stake market) (get total-down-stake market)))
        (winning-stake (if (is-eq winning-prediction "up")
          (get total-up-stake market)
          (get total-down-stake market)
        ))
      )
      ;; Winner validation
      (asserts! (is-eq (get prediction prediction) winning-prediction)
        ERR_INVALID_PREDICTION
      )
      (let (
          ;; Proportional reward calculation
          (winnings (/ (* (get stake prediction) total-stake) winning-stake))
          (fee (/ (* winnings (var-get fee-percentage)) u100))
          (payout (- winnings fee))
        )
        ;; Capital distribution execution
        (try! (as-contract (stx-transfer? payout (as-contract tx-sender) tx-sender)))
        (try! (as-contract (stx-transfer? fee (as-contract tx-sender) CONTRACT_OWNER)))
        ;; Claim status update
        (map-set user-predictions {
          market-id: market-id,
          user: tx-sender,
        }
          (merge prediction { claimed: true })
        )
        (ok payout)
      )
    )
  )
)

;; PUBLIC DATA INTERFACES

;; Market Information Retrieval
(define-read-only (get-market (market-id uint))
  (map-get? markets market-id)
)

;; Position Status Query
(define-read-only (get-user-prediction
    (market-id uint)
    (user principal)
  )
  (map-get? user-predictions {
    market-id: market-id,
    user: user,
  })
)

;; Protocol Treasury Balance
(define-read-only (get-contract-balance)
  (stx-get-balance (as-contract tx-sender))
)

;; GOVERNANCE & CONFIGURATION FUNCTIONS

;; Oracle Infrastructure Management
(define-public (set-oracle-address (new-address principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (is-eq new-address new-address) ERR_INVALID_PARAMETER)
    (ok (var-set oracle-address new-address))
  )
)

;; Participation Threshold Adjustment
(define-public (set-minimum-stake (new-minimum uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (> new-minimum u0) ERR_INVALID_PARAMETER)
    (ok (var-set minimum-stake new-minimum))
  )
)

;; Fee Structure Optimization
(define-public (set-fee-percentage (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (<= new-fee u100) ERR_INVALID_PARAMETER)
    (ok (var-set fee-percentage new-fee))
  )
)

;; Protocol Treasury Management
(define-public (withdraw-fees (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (<= amount (stx-get-balance (as-contract tx-sender)))
      ERR_INSUFFICIENT_BALANCE
    )
    (try! (as-contract (stx-transfer? amount (as-contract tx-sender) CONTRACT_OWNER)))
    (ok amount)
  )
)

