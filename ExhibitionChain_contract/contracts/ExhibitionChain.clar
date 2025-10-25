;; title: ExhibitionChain
;; version: 1.0.0
;; summary: A smart contract for managing temporary digital exhibition spaces for product launches and trade shows
;; description: This contract enables creation and management of time-bound digital exhibitions,
;; booth registrations, and visitor tracking on the Stacks blockchain.

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-EXHIBITION-NOT-FOUND (err u101))
(define-constant ERR-EXHIBITION-ALREADY-EXISTS (err u102))
(define-constant ERR-EXHIBITION-ENDED (err u103))
(define-constant ERR-EXHIBITION-NOT-STARTED (err u104))
(define-constant ERR-BOOTH-NOT-AVAILABLE (err u105))
(define-constant ERR-BOOTH-ALREADY-REGISTERED (err u106))
(define-constant ERR-INVALID-DATES (err u107))
(define-constant ERR-ALREADY-VISITED (err u108))

;; Data Variables
(define-data-var exhibition-counter uint u0)
(define-data-var booth-counter uint u0)

;; Data Maps
;; Exhibition structure: stores exhibition details
(define-map exhibitions
    uint
    {
        owner: principal,
        name: (string-ascii 100),
        description: (string-utf8 500),
        start-block: uint,
        end-block: uint,
        max-booths: uint,
        registered-booths: uint,
        active: bool
    }
)

;; Booth registrations: maps exhibition-id and booth-id to exhibitor details
(define-map booths
    { exhibition-id: uint, booth-id: uint }
    {
        exhibitor: principal,
        company-name: (string-ascii 100),
        product-category: (string-ascii 50),
        registered-at: uint
    }
)

;; Exhibitor booths: track which booths an exhibitor has registered for
(define-map exhibitor-booths
    { exhibition-id: uint, exhibitor: principal }
    { booth-id: uint }
)

;; Visitor tracking: records visitor attendance at exhibitions
(define-map exhibition-visitors
    { exhibition-id: uint, visitor: principal }
    { visited-at: uint, visit-count: uint }
)

;; Exhibition stats: track overall statistics
(define-map exhibition-stats
    uint
    { total-visitors: uint, total-visits: uint }
)

;; Public Functions

;; Create a new exhibition
(define-public (create-exhibition
    (name (string-ascii 100))
    (description (string-utf8 500))
    (start-block uint)
    (end-block uint)
    (max-booths uint))
    (let
        (
            (exhibition-id (+ (var-get exhibition-counter) u1))
        )
        ;; Validate dates
        (asserts! (> end-block start-block) ERR-INVALID-DATES)
        (asserts! (> start-block stacks-block-height) ERR-INVALID-DATES)

        ;; Create exhibition
        (map-set exhibitions exhibition-id {
            owner: tx-sender,
            name: name,
            description: description,
            start-block: start-block,
            end-block: end-block,
            max-booths: max-booths,
            registered-booths: u0,
            active: true
        })

        ;; Initialize stats
        (map-set exhibition-stats exhibition-id {
            total-visitors: u0,
            total-visits: u0
        })

        ;; Update counter
        (var-set exhibition-counter exhibition-id)

        (ok exhibition-id)
    )
)

;; Register a booth at an exhibition
(define-public (register-booth
    (exhibition-id uint)
    (company-name (string-ascii 100))
    (product-category (string-ascii 50)))
    (let
        (
            (exhibition (unwrap! (map-get? exhibitions exhibition-id) ERR-EXHIBITION-NOT-FOUND))
            (booth-id (+ (get registered-booths exhibition) u1))
        )
        ;; Validate exhibition is active and has space
        (asserts! (get active exhibition) ERR-EXHIBITION-ENDED)
        (asserts! (< stacks-block-height (get end-block exhibition)) ERR-EXHIBITION-ENDED)
        (asserts! (< (get registered-booths exhibition) (get max-booths exhibition)) ERR-BOOTH-NOT-AVAILABLE)

        ;; Check exhibitor hasn't already registered
        (asserts! (is-none (map-get? exhibitor-booths { exhibition-id: exhibition-id, exhibitor: tx-sender }))
            ERR-BOOTH-ALREADY-REGISTERED)

        ;; Register the booth
        (map-set booths
            { exhibition-id: exhibition-id, booth-id: booth-id }
            {
                exhibitor: tx-sender,
                company-name: company-name,
                product-category: product-category,
                registered-at: stacks-block-height
            }
        )

        ;; Track exhibitor's booth
        (map-set exhibitor-booths
            { exhibition-id: exhibition-id, exhibitor: tx-sender }
            { booth-id: booth-id }
        )

        ;; Update exhibition booth count
        (map-set exhibitions exhibition-id
            (merge exhibition { registered-booths: booth-id })
        )

        (ok booth-id)
    )
)

;; Record a visitor's attendance at an exhibition
(define-public (visit-exhibition (exhibition-id uint))
    (let
        (
            (exhibition (unwrap! (map-get? exhibitions exhibition-id) ERR-EXHIBITION-NOT-FOUND))
            (existing-visit (map-get? exhibition-visitors { exhibition-id: exhibition-id, visitor: tx-sender }))
            (stats (unwrap! (map-get? exhibition-stats exhibition-id) ERR-EXHIBITION-NOT-FOUND))
        )
        ;; Validate exhibition is active and running
        (asserts! (get active exhibition) ERR-EXHIBITION-ENDED)
        (asserts! (>= stacks-block-height (get start-block exhibition)) ERR-EXHIBITION-NOT-STARTED)
        (asserts! (< stacks-block-height (get end-block exhibition)) ERR-EXHIBITION-ENDED)

        ;; Update or create visitor record
        (match existing-visit
            visit
            ;; Existing visitor - increment visit count
            (begin
                (map-set exhibition-visitors
                    { exhibition-id: exhibition-id, visitor: tx-sender }
                    {
                        visited-at: stacks-block-height,
                        visit-count: (+ (get visit-count visit) u1)
                    }
                )
                ;; Update total visits only
                (map-set exhibition-stats exhibition-id
                    (merge stats { total-visits: (+ (get total-visits stats) u1) })
                )
            )
            ;; New visitor
            (begin
                (map-set exhibition-visitors
                    { exhibition-id: exhibition-id, visitor: tx-sender }
                    {
                        visited-at: stacks-block-height,
                        visit-count: u1
                    }
                )
                ;; Update both total visitors and total visits
                (map-set exhibition-stats exhibition-id
                    {
                        total-visitors: (+ (get total-visitors stats) u1),
                        total-visits: (+ (get total-visits stats) u1)
                    }
                )
            )
        )

        (ok true)
    )
)

;; Close an exhibition early (only owner)
(define-public (close-exhibition (exhibition-id uint))
    (let
        (
            (exhibition (unwrap! (map-get? exhibitions exhibition-id) ERR-EXHIBITION-NOT-FOUND))
        )
        ;; Only exhibition owner can close
        (asserts! (is-eq tx-sender (get owner exhibition)) ERR-NOT-AUTHORIZED)
        (asserts! (get active exhibition) ERR-EXHIBITION-ENDED)

        ;; Mark as inactive
        (map-set exhibitions exhibition-id
            (merge exhibition { active: false })
        )

        (ok true)
    )
)

;; Read-Only Functions

;; Get exhibition details
(define-read-only (get-exhibition (exhibition-id uint))
    (ok (map-get? exhibitions exhibition-id))
)

;; Get booth details
(define-read-only (get-booth (exhibition-id uint) (booth-id uint))
    (ok (map-get? booths { exhibition-id: exhibition-id, booth-id: booth-id }))
)

;; Get exhibitor's booth in an exhibition
(define-read-only (get-exhibitor-booth (exhibition-id uint) (exhibitor principal))
    (ok (map-get? exhibitor-booths { exhibition-id: exhibition-id, exhibitor: exhibitor }))
)

;; Get visitor information
(define-read-only (get-visitor-info (exhibition-id uint) (visitor principal))
    (ok (map-get? exhibition-visitors { exhibition-id: exhibition-id, visitor: visitor }))
)

;; Get exhibition statistics
(define-read-only (get-exhibition-stats (exhibition-id uint))
    (ok (map-get? exhibition-stats exhibition-id))
)

;; Get current exhibition count
(define-read-only (get-exhibition-counter)
    (ok (var-get exhibition-counter))
)

;; Check if exhibition is currently active and running
(define-read-only (is-exhibition-live (exhibition-id uint))
    (match (map-get? exhibitions exhibition-id)
        exhibition
        (ok (and
            (get active exhibition)
            (>= stacks-block-height (get start-block exhibition))
            (< stacks-block-height (get end-block exhibition))
        ))
        (ok false)
    )
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok CONTRACT-OWNER)
)
