;; title: teaching-curriculum
;; version: 1.0.0
;; summary: IP registry for educational curriculum and course content ownership
;; description: A smart contract that enables educators to register, manage, and protect
;; intellectual property rights for educational curriculum and course materials.

;; traits
;;

;; token definitions
;;

;; constants
;;

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-CURRICULUM-NOT-FOUND (err u101))
(define-constant ERR-CURRICULUM-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-PARAMETERS (err u103))
(define-constant ERR-TRANSFER-FAILED (err u104))
(define-constant ERR-LICENSE-NOT-FOUND (err u105))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; data vars
;;

;; Counter for curriculum IDs
(define-data-var curriculum-id-nonce uint u0)

;; Counter for license IDs
(define-data-var license-id-nonce uint u0)

;; data maps
;;

;; Map to store curriculum metadata
(define-map curriculums
    { curriculum-id: uint }
    {
        owner: principal,
        title: (string-ascii 256),
        description: (string-utf8 1024),
        content-hash: (string-ascii 64),
        subject-area: (string-ascii 64),
        grade-level: (string-ascii 32),
        created-at: uint,
        updated-at: uint,
        is-active: bool
    }
)

;; Map to track curriculum ownership by principal
(define-map owner-curriculums
    { owner: principal, curriculum-id: uint }
    { exists: bool }
)

;; Map to store licenses granted for curriculum usage
(define-map licenses
    { license-id: uint }
    {
        curriculum-id: uint,
        licensee: principal,
        licensor: principal,
        license-type: (string-ascii 32),
        granted-at: uint,
        expires-at: uint,
        is-active: bool
    }
)

;; Map to track licenses by curriculum
(define-map curriculum-licenses
    { curriculum-id: uint, license-id: uint }
    { exists: bool }
)

;; public functions
;;

;; Register new curriculum
(define-public (register-curriculum
    (title (string-ascii 256))
    (description (string-utf8 1024))
    (content-hash (string-ascii 64))
    (subject-area (string-ascii 64))
    (grade-level (string-ascii 32)))
    (let
        (
            (new-id (+ (var-get curriculum-id-nonce) u1))
            (caller tx-sender)
        )
        ;; Validate inputs
        (asserts! (> (len title) u0) ERR-INVALID-PARAMETERS)
        (asserts! (> (len content-hash) u0) ERR-INVALID-PARAMETERS)

        ;; Store curriculum data
        (map-set curriculums
            { curriculum-id: new-id }
            {
                owner: caller,
                title: title,
                description: description,
                content-hash: content-hash,
                subject-area: subject-area,
                grade-level: grade-level,
                created-at: block-height,
                updated-at: block-height,
                is-active: true
            }
        )

        ;; Link curriculum to owner
        (map-set owner-curriculums
            { owner: caller, curriculum-id: new-id }
            { exists: true }
        )

        ;; Increment nonce
        (var-set curriculum-id-nonce new-id)

        (ok new-id)
    )
)

;; Update curriculum metadata
(define-public (update-curriculum
    (curriculum-id uint)
    (title (string-ascii 256))
    (description (string-utf8 1024))
    (subject-area (string-ascii 64))
    (grade-level (string-ascii 32)))
    (let
        (
            (curriculum (unwrap! (map-get? curriculums { curriculum-id: curriculum-id }) ERR-CURRICULUM-NOT-FOUND))
            (caller tx-sender)
        )
        ;; Only owner can update
        (asserts! (is-eq caller (get owner curriculum)) ERR-NOT-AUTHORIZED)

        ;; Validate inputs
        (asserts! (> (len title) u0) ERR-INVALID-PARAMETERS)

        ;; Update curriculum
        (map-set curriculums
            { curriculum-id: curriculum-id }
            (merge curriculum {
                title: title,
                description: description,
                subject-area: subject-area,
                grade-level: grade-level,
                updated-at: block-height
            })
        )

        (ok true)
    )
)

;; Transfer curriculum ownership
(define-public (transfer-ownership (curriculum-id uint) (new-owner principal))
    (let
        (
            (curriculum (unwrap! (map-get? curriculums { curriculum-id: curriculum-id }) ERR-CURRICULUM-NOT-FOUND))
            (caller tx-sender)
        )
        ;; Only current owner can transfer
        (asserts! (is-eq caller (get owner curriculum)) ERR-NOT-AUTHORIZED)

        ;; Remove old owner mapping
        (map-delete owner-curriculums { owner: caller, curriculum-id: curriculum-id })

        ;; Update curriculum owner
        (map-set curriculums
            { curriculum-id: curriculum-id }
            (merge curriculum {
                owner: new-owner,
                updated-at: block-height
            })
        )

        ;; Add new owner mapping
        (map-set owner-curriculums
            { owner: new-owner, curriculum-id: curriculum-id }
            { exists: true }
        )

        (ok true)
    )
)

;; Grant a license for curriculum usage
(define-public (grant-license
    (curriculum-id uint)
    (licensee principal)
    (license-type (string-ascii 32))
    (duration uint))
    (let
        (
            (curriculum (unwrap! (map-get? curriculums { curriculum-id: curriculum-id }) ERR-CURRICULUM-NOT-FOUND))
            (caller tx-sender)
            (new-license-id (+ (var-get license-id-nonce) u1))
        )
        ;; Only owner can grant licenses
        (asserts! (is-eq caller (get owner curriculum)) ERR-NOT-AUTHORIZED)
        (asserts! (> (len license-type) u0) ERR-INVALID-PARAMETERS)

        ;; Create license
        (map-set licenses
            { license-id: new-license-id }
            {
                curriculum-id: curriculum-id,
                licensee: licensee,
                licensor: caller,
                license-type: license-type,
                granted-at: block-height,
                expires-at: (+ block-height duration),
                is-active: true
            }
        )

        ;; Link license to curriculum
        (map-set curriculum-licenses
            { curriculum-id: curriculum-id, license-id: new-license-id }
            { exists: true }
        )

        ;; Increment license nonce
        (var-set license-id-nonce new-license-id)

        (ok new-license-id)
    )
)

;; Revoke a license
(define-public (revoke-license (license-id uint))
    (let
        (
            (license (unwrap! (map-get? licenses { license-id: license-id }) ERR-LICENSE-NOT-FOUND))
            (caller tx-sender)
        )
        ;; Only licensor can revoke
        (asserts! (is-eq caller (get licensor license)) ERR-NOT-AUTHORIZED)

        ;; Deactivate license
        (map-set licenses
            { license-id: license-id }
            (merge license { is-active: false })
        )

        (ok true)
    )
)

;; Deactivate a curriculum (soft delete)
(define-public (deactivate-curriculum (curriculum-id uint))
    (let
        (
            (curriculum (unwrap! (map-get? curriculums { curriculum-id: curriculum-id }) ERR-CURRICULUM-NOT-FOUND))
            (caller tx-sender)
        )
        ;; Only owner can deactivate
        (asserts! (is-eq caller (get owner curriculum)) ERR-NOT-AUTHORIZED)

        ;; Set as inactive
        (map-set curriculums
            { curriculum-id: curriculum-id }
            (merge curriculum {
                is-active: false,
                updated-at: block-height
            })
        )

        (ok true)
    )
)

;; Reactivate a curriculum
(define-public (reactivate-curriculum (curriculum-id uint))
    (let
        (
            (curriculum (unwrap! (map-get? curriculums { curriculum-id: curriculum-id }) ERR-CURRICULUM-NOT-FOUND))
            (caller tx-sender)
        )
        ;; Only owner can reactivate
        (asserts! (is-eq caller (get owner curriculum)) ERR-NOT-AUTHORIZED)

        ;; Set as active
        (map-set curriculums
            { curriculum-id: curriculum-id }
            (merge curriculum {
                is-active: true,
                updated-at: block-height
            })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get curriculum details
(define-read-only (get-curriculum (curriculum-id uint))
    (ok (map-get? curriculums { curriculum-id: curriculum-id }))
)

;; Get license details
(define-read-only (get-license (license-id uint))
    (ok (map-get? licenses { license-id: license-id }))
)

;; Check if principal owns a curriculum
(define-read-only (is-curriculum-owner (owner principal) (curriculum-id uint))
    (default-to false
        (get exists (map-get? owner-curriculums { owner: owner, curriculum-id: curriculum-id }))
    )
)

;; Check if a license is valid (exists, active, and not expired)
(define-read-only (is-license-valid (license-id uint))
    (match (map-get? licenses { license-id: license-id })
        license (and
            (get is-active license)
            (< block-height (get expires-at license))
        )
        false
    )
)

;; Get current curriculum ID nonce
(define-read-only (get-curriculum-nonce)
    (ok (var-get curriculum-id-nonce))
)

;; Get current license ID nonce
(define-read-only (get-license-nonce)
    (ok (var-get license-id-nonce))
)

;; Check if curriculum exists and is active
(define-read-only (is-curriculum-active (curriculum-id uint))
    (match (map-get? curriculums { curriculum-id: curriculum-id })
        curriculum (get is-active curriculum)
        false
    )
)

;; private functions
;;
