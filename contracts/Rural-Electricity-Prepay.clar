(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u401))
(define-constant ERR_INSUFFICIENT_BALANCE (err u402))
(define-constant ERR_USER_NOT_FOUND (err u403))
(define-constant ERR_INVALID_AMOUNT (err u404))
(define-constant ERR_ALREADY_REGISTERED (err u405))
(define-constant ERR_METER_NOT_FOUND (err u406))
(define-constant ERR_METER_INACTIVE (err u407))
(define-constant ERR_INVALID_RATE (err u408))
(define-constant ERR_INVALID_TIER (err u409))

(define-data-var electricity-rate uint u10)
(define-data-var total-revenue uint u0)
(define-data-var active-users uint u0)

(define-map pricing-tiers
    uint
    {
        min-units: uint,
        max-units: uint,
        rate: uint,
    }
)

(define-data-var tiers-initialized bool false)

(define-map users
    principal
    {
        balance: uint,
        total-purchased: uint,
        total-consumed: uint,
        is-active: bool,
        registration-block: uint,
    }
)

(define-map meters
    uint
    {
        owner: principal,
        location: (string-ascii 100),
        is-active: bool,
        last-reading: uint,
        installation-block: uint,
    }
)

(define-map consumption-history
    {
        user: principal,
        block-number: uint,
    }
    {
        amount: uint,
        timestamp: uint,
        meter-id: uint,
    }
)

(define-map purchase-history
    {
        user: principal,
        purchase-id: uint,
    }
    {
        amount: uint,
        cost: uint,
        timestamp: uint,
        block-number: uint,
    }
)

(define-data-var next-meter-id uint u1)
(define-data-var next-purchase-id uint u1)

(define-private (is-contract-owner)
    (is-eq tx-sender CONTRACT_OWNER)
)

(define-private (user-exists (user principal))
    (is-some (map-get? users user))
)

(define-private (meter-exists (meter-id uint))
    (is-some (map-get? meters meter-id))
)

(define-read-only (get-user-info (user principal))
    (map-get? users user)
)

(define-read-only (get-meter-info (meter-id uint))
    (map-get? meters meter-id)
)

(define-read-only (get-electricity-rate)
    (var-get electricity-rate)
)

(define-read-only (get-total-revenue)
    (var-get total-revenue)
)

(define-read-only (get-active-users)
    (var-get active-users)
)

(define-read-only (get-user-balance (user principal))
    (match (map-get? users user)
        user-data (ok (get balance user-data))
        ERR_USER_NOT_FOUND
    )
)

(define-read-only (get-consumption-history
        (user principal)
        (block-number uint)
    )
    (map-get? consumption-history {
        user: user,
        block-number: block-number,
    })
)

(define-read-only (get-purchase-history
        (user principal)
        (purchase-id uint)
    )
    (map-get? purchase-history {
        user: user,
        purchase-id: purchase-id,
    })
)

(define-read-only (calculate-cost (units uint))
    (ok (* units (var-get electricity-rate)))
)

(define-read-only (get-tier-info (tier-id uint))
    (map-get? pricing-tiers tier-id)
)

(define-read-only (get-user-tier (user principal))
    (match (map-get? users user)
        user-data (let ((consumed (get total-consumed user-data)))
            (if (< consumed u100)
                (ok u1)
                (if (< consumed u500)
                    (ok u2)
                    (if (< consumed u1000)
                        (ok u3)
                        (ok u4)
                    )
                )
            )
        )
        ERR_USER_NOT_FOUND
    )
)

(define-read-only (calculate-tiered-cost
        (units uint)
        (user principal)
    )
    (match (map-get? users user)
        user-data (let (
                (consumed (get total-consumed user-data))
                (new-total (+ consumed units))
            )
            (if (< new-total u100)
                (ok (* units u8))
                (if (< new-total u500)
                    (ok (* units u10))
                    (if (< new-total u1000)
                        (ok (* units u15))
                        (ok (* units u20))
                    )
                )
            )
        )
        ERR_USER_NOT_FOUND
    )
)

(define-public (initialize-tiers)
    (begin
        (if (var-get tiers-initialized)
            (ok false)
            (begin
                (map-insert pricing-tiers u1 {
                    min-units: u0,
                    max-units: u100,
                    rate: u8,
                })
                (map-insert pricing-tiers u2 {
                    min-units: u100,
                    max-units: u500,
                    rate: u10,
                })
                (map-insert pricing-tiers u3 {
                    min-units: u500,
                    max-units: u1000,
                    rate: u15,
                })
                (map-insert pricing-tiers u4 {
                    min-units: u1000,
                    max-units: u999999,
                    rate: u20,
                })
                (var-set tiers-initialized true)
                (ok true)
            )
        )
    )
)

(define-public (register-user)
    (let ((current-user tx-sender))
        (if (user-exists current-user)
            ERR_ALREADY_REGISTERED
            (begin
                (map-insert users current-user {
                    balance: u0,
                    total-purchased: u0,
                    total-consumed: u0,
                    is-active: true,
                    registration-block: stacks-block-height,
                })
                (var-set active-users (+ (var-get active-users) u1))
                (ok true)
            )
        )
    )
)

(define-public (purchase-electricity (amount uint))
    (let (
            (user tx-sender)
            (cost (* amount (var-get electricity-rate)))
            (current-purchase-id (var-get next-purchase-id))
        )
        (if (is-eq amount u0)
            ERR_INVALID_AMOUNT
            (if (not (user-exists user))
                ERR_USER_NOT_FOUND
                (match (stx-transfer? cost user CONTRACT_OWNER)
                    success (begin
                        (map-set users user
                            (merge (unwrap-panic (map-get? users user)) {
                                balance: (+
                                    (get balance
                                        (unwrap-panic (map-get? users user))
                                    )
                                    amount
                                ),
                                total-purchased: (+
                                    (get total-purchased
                                        (unwrap-panic (map-get? users user))
                                    )
                                    amount
                                ),
                            })
                        )
                        (map-insert purchase-history {
                            user: user,
                            purchase-id: current-purchase-id,
                        } {
                            amount: amount,
                            cost: cost,
                            timestamp: stacks-block-height,
                            block-number: stacks-block-height,
                        })
                        (var-set total-revenue (+ (var-get total-revenue) cost))
                        (var-set next-purchase-id (+ current-purchase-id u1))
                        (ok amount)
                    )
                    error (err error)
                )
            )
        )
    )
)

(define-public (consume-electricity
        (amount uint)
        (meter-id uint)
    )
    (let (
            (user tx-sender)
            (user-data (unwrap! (map-get? users user) ERR_USER_NOT_FOUND))
            (meter-data (unwrap! (map-get? meters meter-id) ERR_METER_NOT_FOUND))
        )
        (if (is-eq amount u0)
            ERR_INVALID_AMOUNT
            (if (not (get is-active meter-data))
                ERR_METER_INACTIVE
                (if (not (is-eq (get owner meter-data) user))
                    ERR_NOT_AUTHORIZED
                    (if (< (get balance user-data) amount)
                        ERR_INSUFFICIENT_BALANCE
                        (begin
                            (map-set users user
                                (merge user-data {
                                    balance: (- (get balance user-data) amount),
                                    total-consumed: (+ (get total-consumed user-data) amount),
                                })
                            )
                            (map-set meters meter-id
                                (merge meter-data { last-reading: (+ (get last-reading meter-data) amount) })
                            )
                            (map-insert consumption-history {
                                user: user,
                                block-number: stacks-block-height,
                            } {
                                amount: amount,
                                timestamp: stacks-block-height,
                                meter-id: meter-id,
                            })
                            (ok amount)
                        )
                    )
                )
            )
        )
    )
)

(define-public (install-meter (location (string-ascii 100)))
    (let (
            (user tx-sender)
            (meter-id (var-get next-meter-id))
        )
        (if (not (user-exists user))
            ERR_USER_NOT_FOUND
            (begin
                (map-insert meters meter-id {
                    owner: user,
                    location: location,
                    is-active: true,
                    last-reading: u0,
                    installation-block: stacks-block-height,
                })
                (var-set next-meter-id (+ meter-id u1))
                (ok meter-id)
            )
        )
    )
)

(define-public (deactivate-meter (meter-id uint))
    (let ((meter-data (unwrap! (map-get? meters meter-id) ERR_METER_NOT_FOUND)))
        (if (not (is-eq tx-sender (get owner meter-data)))
            ERR_NOT_AUTHORIZED
            (begin
                (map-set meters meter-id (merge meter-data { is-active: false }))
                (ok true)
            )
        )
    )
)

(define-public (set-electricity-rate (new-rate uint))
    (if (not (is-contract-owner))
        ERR_NOT_AUTHORIZED
        (if (is-eq new-rate u0)
            ERR_INVALID_RATE
            (begin
                (var-set electricity-rate new-rate)
                (ok new-rate)
            )
        )
    )
)

(define-public (update-tier-rate
        (tier-id uint)
        (new-rate uint)
    )
    (if (not (is-contract-owner))
        ERR_NOT_AUTHORIZED
        (if (is-eq new-rate u0)
            ERR_INVALID_RATE
            (match (map-get? pricing-tiers tier-id)
                tier-data (begin
                    (map-set pricing-tiers tier-id
                        (merge tier-data { rate: new-rate })
                    )
                    (ok new-rate)
                )
                ERR_INVALID_TIER
            )
        )
    )
)

(define-public (withdraw-revenue (amount uint))
    (let ((current-revenue (var-get total-revenue)))
        (if (not (is-contract-owner))
            ERR_NOT_AUTHORIZED
            (if (> amount current-revenue)
                ERR_INSUFFICIENT_BALANCE
                (match (stx-transfer? amount CONTRACT_OWNER tx-sender)
                    success (begin
                        (var-set total-revenue (- current-revenue amount))
                        (ok amount)
                    )
                    error (err error)
                )
            )
        )
    )
)

(define-public (emergency-stop-user (user principal))
    (if (not (is-contract-owner))
        ERR_NOT_AUTHORIZED
        (if (not (user-exists user))
            ERR_USER_NOT_FOUND
            (begin
                (map-set users user
                    (merge (unwrap-panic (map-get? users user)) { is-active: false })
                )
                (var-set active-users (- (var-get active-users) u1))
                (ok true)
            )
        )
    )
)

(define-public (reactivate-user (user principal))
    (if (not (is-contract-owner))
        ERR_NOT_AUTHORIZED
        (if (not (user-exists user))
            ERR_USER_NOT_FOUND
            (let ((user-data (unwrap-panic (map-get? users user))))
                (if (get is-active user-data)
                    (ok false)
                    (begin
                        (map-set users user (merge user-data { is-active: true }))
                        (var-set active-users (+ (var-get active-users) u1))
                        (ok true)
                    )
                )
            )
        )
    )
)

(define-public (purchase-electricity-for
        (recipient principal)
        (amount uint)
    )
    (let (
            (sponsor tx-sender)
            (rate (var-get electricity-rate))
            (cost (* amount rate))
            (current-purchase-id (var-get next-purchase-id))
        )
        (if (is-eq amount u0)
            ERR_INVALID_AMOUNT
            (if (not (user-exists recipient))
                ERR_USER_NOT_FOUND
                (match (stx-transfer? cost sponsor CONTRACT_OWNER)
                    success (let ((rec-data (unwrap-panic (map-get? users recipient))))
                        (begin
                            (map-set users recipient
                                (merge rec-data {
                                    balance: (+ (get balance rec-data) amount),
                                    total-purchased: (+ (get total-purchased rec-data) amount),
                                })
                            )
                            (map-insert purchase-history {
                                user: recipient,
                                purchase-id: current-purchase-id,
                            } {
                                amount: amount,
                                cost: cost,
                                timestamp: stacks-block-height,
                                block-number: stacks-block-height,
                            })
                            (var-set total-revenue
                                (+ (var-get total-revenue) cost)
                            )
                            (var-set next-purchase-id (+ current-purchase-id u1))
                            (ok amount)
                        )
                    )
                    error (err error)
                )
            )
        )
    )
)
