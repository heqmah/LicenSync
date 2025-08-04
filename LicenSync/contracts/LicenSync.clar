;; LicenSync
;; Tokenizes music track ownership and performance rights as NFTs

;; Define NFT
(define-non-fungible-token studio-track uint)

;; Define constants
(define-constant studio-manager tx-sender)
(define-constant err-manager-only (err u400))
(define-constant err-not-track-owner (err u401))
(define-constant err-no-performance-deal (err u402))
(define-constant err-payment-insufficient (err u403))
(define-constant err-track-already-registered (err u404))

;; Define data variables
(define-data-var track-registry-count uint u0)
(define-data-var studio-cut-percentage uint u7) ;; 7% studio cut

;; Define maps
(define-map track-catalog
    uint
    {
        song-title: (string-utf8 100),
        audio-fingerprint: (buff 32),
        composer: principal,
        recording-date: uint,
        genre-category: (string-utf8 50),
        performance-royalty: uint
    }
)

(define-map performance-contracts
    uint
    {
        licensing-fee: uint,
        open-for-licensing: bool
    }
)

(define-map broadcast-licenses
    { track-id: uint, broadcaster: principal }
    { 
        license-expiry: uint,
        plays-remaining: uint
    }
)

;; Read-only functions
(define-read-only (get-track-info (track-id uint))
    (map-get? track-catalog track-id)
)

(define-read-only (check-performance-contract (track-id uint))
    (map-get? performance-contracts track-id)
)

(define-read-only (verify-broadcast-license (track-id uint) (broadcaster principal))
    (map-get? broadcast-licenses { track-id: track-id, broadcaster: broadcaster })
)

(define-read-only (identify-track-owner (track-id uint))
    (nft-get-owner? studio-track track-id)
)

;; Public functions
(define-public (record-new-track 
    (song-title (string-utf8 100))
    (audio-fingerprint (buff 32))
    (genre-category (string-utf8 50))
    (performance-royalty uint))
    (let
        (
            (track-id (+ (var-get track-registry-count) u1))
        )
        (try! (nft-mint? studio-track track-id tx-sender))
        (map-set track-catalog track-id {
            song-title: song-title,
            audio-fingerprint: audio-fingerprint,
            composer: tx-sender,
            recording-date: stacks-block-height,
            genre-category: genre-category,
            performance-royalty: performance-royalty
        })
        (var-set track-registry-count track-id)
        (ok track-id)
    )
)

(define-public (open-licensing-deal (track-id uint) (licensing-fee uint))
    (let
        (
            (track-owner (unwrap! (identify-track-owner track-id) err-not-track-owner))
        )
        (asserts! (is-eq tx-sender track-owner) err-not-track-owner)
        (map-set performance-contracts track-id { licensing-fee: licensing-fee, open-for-licensing: true })
        (ok true)
    )
)

(define-public (close-licensing-deal (track-id uint))
    (let
        (
            (track-owner (unwrap! (identify-track-owner track-id) err-not-track-owner))
        )
        (asserts! (is-eq tx-sender track-owner) err-not-track-owner)
        (map-set performance-contracts track-id { licensing-fee: u0, open-for-licensing: false })
        (ok true)
    )
)

(define-public (acquire-track-rights (track-id uint))
    (let
        (
            (licensing-deal (unwrap! (check-performance-contract track-id) err-no-performance-deal))
            (current-owner (unwrap! (identify-track-owner track-id) err-not-track-owner))
            (track-details (unwrap! (get-track-info track-id) err-no-performance-deal))
            (studio-commission (/ (* (get licensing-fee licensing-deal) (var-get studio-cut-percentage)) u100))
            (artist-payment (- (get licensing-fee licensing-deal) studio-commission))
        )
        (asserts! (get open-for-licensing licensing-deal) err-no-performance-deal)
        (try! (stx-transfer? studio-commission tx-sender studio-manager))
        (try! (stx-transfer? artist-payment tx-sender current-owner))
        (try! (nft-transfer? studio-track track-id current-owner tx-sender))
        (map-set performance-contracts track-id { licensing-fee: u0, open-for-licensing: false })
        (ok true)
    )
)

(define-public (secure-broadcast-license (track-id uint) (license-duration uint) (play-limit uint))
    (let
        (
            (track-details (unwrap! (get-track-info track-id) err-no-performance-deal))
            (current-owner (unwrap! (identify-track-owner track-id) err-not-track-owner))
            (total-royalty (* (get performance-royalty track-details) play-limit))
            (composer-royalty (/ (* total-royalty u70) u100)) ;; 70% to composer
            (owner-royalty (- total-royalty composer-royalty))
        )
        (try! (stx-transfer? composer-royalty tx-sender (get composer track-details)))
        (if (not (is-eq current-owner (get composer track-details)))
            (try! (stx-transfer? owner-royalty tx-sender current-owner))
            true
        )
        (map-set broadcast-licenses 
            { track-id: track-id, broadcaster: tx-sender }
            { 
                license-expiry: (+ stacks-block-height license-duration),
                plays-remaining: play-limit
            }
        )
        (ok true)
    )
)