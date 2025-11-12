;; MemeVault - A tipping service for viral meme creators
;; Built on Stacks blockchain in Clarity

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-insufficient-balance (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-self-tip (err u103))
(define-constant err-transfer-failed (err u104))

;; Platform fee (2% = 200 basis points out of 10000)
(define-constant platform-fee-bps u200)
(define-constant bps-denominator u10000)

;; Data Variables
(define-data-var platform-fees-collected uint u0)

;; Data Maps
(define-map creator-vaults principal uint)
(define-map creator-stats principal {
    tips-received: uint,
    tip-count: uint
})

;; Read-only functions

(define-read-only (get-vault-balance (creator principal))
    (default-to u0 (map-get? creator-vaults creator))
)

(define-read-only (get-creator-stats (creator principal))
    (default-to 
        {tips-received: u0, tip-count: u0}
        (map-get? creator-stats creator)
    )
)

(define-read-only (get-platform-fees)
    (var-get platform-fees-collected)
)

(define-read-only (calculate-fee (amount uint))
    (/ (* amount platform-fee-bps) bps-denominator)
)

;; Public functions

(define-public (tip-creator (creator principal) (amount uint))
    (let
        (
            (tipper tx-sender)
            (fee (calculate-fee amount))
            (creator-amount (- amount fee))
            (current-balance (get-vault-balance creator))
            (current-stats (get-creator-stats creator))
        )
        ;; Validation
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (not (is-eq tipper creator)) err-self-tip)
        
        ;; Transfer STX from tipper to contract
        (try! (stx-transfer? amount tipper (as-contract tx-sender)))
        
        ;; Update creator vault
        (map-set creator-vaults creator (+ current-balance creator-amount))
        
        ;; Update creator stats
        (map-set creator-stats creator {
            tips-received: (+ (get tips-received current-stats) creator-amount),
            tip-count: (+ (get tip-count current-stats) u1)
        })
        
        ;; Update platform fees
        (var-set platform-fees-collected (+ (var-get platform-fees-collected) fee))
        
        (ok {
            creator: creator,
            amount-tipped: amount,
            creator-received: creator-amount,
            platform-fee: fee
        })
    )
)

(define-public (withdraw-vault)
    (let
        (
            (creator tx-sender)
            (balance (get-vault-balance creator))
        )
        ;; Validation
        (asserts! (> balance u0) err-insufficient-balance)
        
        ;; Reset vault balance
        (map-set creator-vaults creator u0)
        
        ;; Transfer STX from contract to creator
        (match (as-contract (stx-transfer? balance tx-sender creator))
            success (ok balance)
            error err-transfer-failed
        )
    )
)

(define-public (withdraw-platform-fees)
    (let
        (
            (fees (var-get platform-fees-collected))
        )
        ;; Only contract owner can withdraw fees
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> fees u0) err-insufficient-balance)
        
        ;; Reset fees
        (var-set platform-fees-collected u0)
        
        ;; Transfer fees to owner
        (match (as-contract (stx-transfer? fees tx-sender contract-owner))
            success (ok fees)
            error err-transfer-failed
        )
    )
)

;; Batch tip multiple creators
(define-public (tip-multiple-creators (creators (list 10 {creator: principal, amount: uint})))
    (ok (map tip-creator-helper creators))
)

(define-private (tip-creator-helper (tip-data {creator: principal, amount: uint}))
    (tip-creator (get creator tip-data) (get amount tip-data))
)