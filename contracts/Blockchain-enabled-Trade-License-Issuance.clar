(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-expired (err u105))
(define-constant err-insufficient-payment (err u106))

(define-data-var license-counter uint u0)
(define-data-var license-fee uint u1000000)
(define-data-var renewal-fee uint u500000)

(define-map licenses
    uint
    {
        owner: principal,
        business-name: (string-ascii 100),
        business-type: (string-ascii 50),
        issue-date: uint,
        expiry-date: uint,
        status: (string-ascii 20),
        jurisdiction: (string-ascii 50),
        contact-info: (string-ascii 200),
    }
)

(define-map license-owners
    principal
    (list 10 uint)
)

(define-map authorized-issuers
    principal
    bool
)

(define-map business-registry
    (string-ascii 100)
    uint
)

(define-map renewal-history
    uint
    (list 20 uint)
)

(define-map suspended-licenses
    uint
    {
        suspended-by: principal,
        reason: (string-ascii 200),
        suspended-at: uint,
    }
)

(define-public (add-authorized-issuer (issuer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-issuers issuer true))
    )
)

(define-public (remove-authorized-issuer (issuer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-issuers issuer))
    )
)

(define-public (set-license-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set license-fee new-fee))
    )
)

(define-public (set-renewal-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set renewal-fee new-fee))
    )
)

(define-public (issue-license
        (owner principal)
        (business-name (string-ascii 100))
        (business-type (string-ascii 50))
        (duration uint)
        (jurisdiction (string-ascii 50))
        (contact-info (string-ascii 200))
    )
    (let (
            (current-block burn-block-height)
            (license-id (+ (var-get license-counter) u1))
            (expiry-block (+ current-block duration))
            (fee (var-get license-fee))
            (existing-license (map-get? business-registry business-name))
        )
        (asserts!
            (or (is-eq tx-sender contract-owner) (default-to false (map-get? authorized-issuers tx-sender)))
            err-unauthorized
        )
        (asserts! (is-none existing-license) err-already-exists)
        (try! (stx-transfer? fee tx-sender contract-owner))
        (map-set licenses license-id {
            owner: owner,
            business-name: business-name,
            business-type: business-type,
            issue-date: current-block,
            expiry-date: expiry-block,
            status: "active",
            jurisdiction: jurisdiction,
            contact-info: contact-info,
        })
        (map-set business-registry business-name license-id)
        (let ((current-licenses (default-to (list) (map-get? license-owners owner))))
            (map-set license-owners owner
                (unwrap! (as-max-len? (append current-licenses license-id) u10)
                    err-not-found
                ))
        )
        (var-set license-counter license-id)
        (ok license-id)
    )
)

(define-public (renew-license
        (license-id uint)
        (duration uint)
    )
    (let (
            (license (unwrap! (map-get? licenses license-id) err-not-found))
            (current-block burn-block-height)
            (new-expiry (+ current-block duration))
            (fee (var-get renewal-fee))
            (current-renewals (default-to (list) (map-get? renewal-history license-id)))
        )
        (asserts! (is-eq tx-sender (get owner license)) err-unauthorized)
        (asserts! (is-eq (get status license) "active") err-invalid-status)
        (try! (stx-transfer? fee tx-sender contract-owner))
        (map-set licenses license-id (merge license { expiry-date: new-expiry }))
        (map-set renewal-history license-id
            (unwrap! (as-max-len? (append current-renewals current-block) u20)
                err-not-found
            ))
        (ok true)
    )
)

(define-public (suspend-license
        (license-id uint)
        (reason (string-ascii 200))
    )
    (let (
            (license (unwrap! (map-get? licenses license-id) err-not-found))
            (current-block burn-block-height)
        )
        (asserts!
            (or (is-eq tx-sender contract-owner) (default-to false (map-get? authorized-issuers tx-sender)))
            err-unauthorized
        )
        (asserts! (is-eq (get status license) "active") err-invalid-status)
        (map-set licenses license-id (merge license { status: "suspended" }))
        (map-set suspended-licenses license-id {
            suspended-by: tx-sender,
            reason: reason,
            suspended-at: current-block,
        })
        (ok true)
    )
)

(define-public (reactivate-license (license-id uint))
    (let (
            (license (unwrap! (map-get? licenses license-id) err-not-found))
            (current-block burn-block-height)
        )
        (asserts!
            (or (is-eq tx-sender contract-owner) (default-to false (map-get? authorized-issuers tx-sender)))
            err-unauthorized
        )
        (asserts! (is-eq (get status license) "suspended") err-invalid-status)
        (asserts! (< current-block (get expiry-date license)) err-expired)
        (map-set licenses license-id (merge license { status: "active" }))
        (map-delete suspended-licenses license-id)
        (ok true)
    )
)

(define-public (revoke-license
        (license-id uint)
        (reason (string-ascii 200))
    )
    (let (
            (license (unwrap! (map-get? licenses license-id) err-not-found))
            (current-block burn-block-height)
        )
        (asserts!
            (or (is-eq tx-sender contract-owner) (default-to false (map-get? authorized-issuers tx-sender)))
            err-unauthorized
        )
        (map-set licenses license-id (merge license { status: "revoked" }))
        (map-set suspended-licenses license-id {
            suspended-by: tx-sender,
            reason: reason,
            suspended-at: current-block,
        })
        (ok true)
    )
)

(define-public (transfer-license
        (license-id uint)
        (new-owner principal)
    )
    (let (
            (license (unwrap! (map-get? licenses license-id) err-not-found))
            (old-owner (get owner license))
            (old-owner-licenses (default-to (list) (map-get? license-owners old-owner)))
            (new-owner-licenses (default-to (list) (map-get? license-owners new-owner)))
        )
        (asserts! (is-eq tx-sender old-owner) err-unauthorized)
        (asserts! (is-eq (get status license) "active") err-invalid-status)
        (map-set licenses license-id (merge license { owner: new-owner }))
        (map-delete license-owners old-owner)
        (map-set license-owners new-owner
            (unwrap! (as-max-len? (append new-owner-licenses license-id) u10)
                err-not-found
            ))
        (ok true)
    )
)

(define-public (update-contact-info
        (license-id uint)
        (new-contact-info (string-ascii 200))
    )
    (let ((license (unwrap! (map-get? licenses license-id) err-not-found)))
        (asserts! (is-eq tx-sender (get owner license)) err-unauthorized)
        (map-set licenses license-id
            (merge license { contact-info: new-contact-info })
        )
        (ok true)
    )
)

(define-read-only (get-license (license-id uint))
    (map-get? licenses license-id)
)

(define-read-only (get-license-by-business (business-name (string-ascii 100)))
    (match (map-get? business-registry business-name)
        license-id (map-get? licenses license-id)
        none
    )
)

(define-read-only (get-owner-licenses (owner principal))
    (map-get? license-owners owner)
)

(define-read-only (is-license-valid (license-id uint))
    (match (map-get? licenses license-id)
        license (and
            (is-eq (get status license) "active")
            (< burn-block-height (get expiry-date license))
        )
        false
    )
)

(define-read-only (get-license-status (license-id uint))
    (match (map-get? licenses license-id)
        license (let (
                (current-block burn-block-height)
                (status (get status license))
                (expiry (get expiry-date license))
            )
            (if (and (is-eq status "active") (>= current-block expiry))
                "expired"
                status
            )
        )
        "not-found"
    )
)

(define-read-only (get-suspension-info (license-id uint))
    (map-get? suspended-licenses license-id)
)

(define-read-only (get-renewal-history (license-id uint))
    (map-get? renewal-history license-id)
)

(define-read-only (is-authorized-issuer (issuer principal))
    (default-to false (map-get? authorized-issuers issuer))
)

(define-read-only (get-license-fee)
    (var-get license-fee)
)

(define-read-only (get-renewal-fee)
    (var-get renewal-fee)
)

(define-read-only (get-license-counter)
    (var-get license-counter)
)

(define-read-only (get-contract-owner)
    contract-owner
)
