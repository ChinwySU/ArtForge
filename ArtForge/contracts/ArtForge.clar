;; ArtForge - Algorithmic Art Generation Platform Smart Contract
;; A decentralized platform for creating and minting algorithmically generated NFTs on Stacks

;; Note: This contract implements SIP-009 NFT standard functions
;; For production, you would typically use: (use-trait nft-trait .nft-trait)

;; Constants
(define-constant PLATFORM_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED_ACCESS (err u401))
(define-constant ERR_DUPLICATE_ENTRY (err u402))
(define-constant ERR_TOKEN_NOT_EXISTS (err u403))
(define-constant ERR_BALANCE_INSUFFICIENT (err u404))
(define-constant ERR_GENERATOR_NOT_FOUND (err u405))
(define-constant ERR_COLLECTION_LIMIT_EXCEEDED (err u406))

;; Data Variables
(define-data-var current-token-counter uint u1)
(define-data-var commission-rate uint u500) ;; 5% in basis points
(define-data-var collection-size-limit uint u10000)

;; Data Maps
(define-map creator-token-balance principal uint)
(define-map artwork-metadata-uri uint (string-ascii 256))
(define-map artwork-generator-id uint (string-ascii 64))
(define-map artwork-random-seed uint uint)
(define-map artwork-original-creator uint principal)
(define-map artwork-royalty-rate uint uint) ;; Royalty percentage in basis points

;; Art Generator registry
(define-map art-generators (string-ascii 64) {
    developer: principal,
    generator-name: (string-ascii 64),
    generator-info: (string-ascii 256),
    usage-cost: uint,
    is-enabled: bool
})

(define-map generator-mint-count (string-ascii 64) uint)

;; NFT Implementation
(define-non-fungible-token artforge-creation uint)

;; Get last token ID
(define-read-only (get-current-token-id)
    (ok (- (var-get current-token-counter) u1))
)

;; Get token URI
(define-read-only (get-artwork-uri (artwork-id uint))
    (ok (map-get? artwork-metadata-uri artwork-id))
)

;; Get NFT owner
(define-read-only (get-artwork-owner (artwork-id uint))
    (ok (nft-get-owner? artforge-creation artwork-id))
)

;; Transfer NFT
(define-public (transfer-artwork (artwork-id uint) (current-owner principal) (new-owner principal))
    (begin
        (asserts! (is-eq tx-sender current-owner) ERR_UNAUTHORIZED_ACCESS)
        (asserts! (is-some (nft-get-owner? artforge-creation artwork-id)) ERR_TOKEN_NOT_EXISTS)
        (nft-transfer? artforge-creation artwork-id current-owner new-owner)
    )
)

;; Register a new art generation algorithm
(define-public (register-art-generator 
    (generator-key (string-ascii 64))
    (generator-name (string-ascii 64))
    (generator-info (string-ascii 256))
    (usage-cost uint))
    (let ((existing-generator (map-get? art-generators generator-key)))
        (asserts! (is-none existing-generator) ERR_DUPLICATE_ENTRY)
        (ok (map-set art-generators generator-key {
            developer: tx-sender,
            generator-name: generator-name,
            generator-info: generator-info,
            usage-cost: usage-cost,
            is-enabled: true
        }))
    )
)

;; Get art generator details
(define-read-only (get-art-generator (generator-key (string-ascii 64)))
    (map-get? art-generators generator-key)
)

;; Mint a new algorithmic artwork NFT
(define-public (create-algorithmic-artwork 
    (generator-key (string-ascii 64))
    (random-seed uint)
    (metadata-uri (string-ascii 256))
    (creator-royalty-rate uint))
    (let (
        (artwork-id (var-get current-token-counter))
        (generator-details (unwrap! (map-get? art-generators generator-key) ERR_GENERATOR_NOT_FOUND))
        (generator-cost (get usage-cost generator-details))
        (generator-developer (get developer generator-details))
        (platform-commission (/ (* generator-cost (var-get commission-rate)) u10000))
        (developer-earnings (- generator-cost platform-commission))
    )
        ;; Check if collection size limit reached
        (asserts! (< artwork-id (var-get collection-size-limit)) ERR_COLLECTION_LIMIT_EXCEEDED)
        
        ;; Check if generator is enabled
        (asserts! (get is-enabled generator-details) ERR_GENERATOR_NOT_FOUND)
        
        ;; Check if royalty rate is valid (max 10%)
        (asserts! (<= creator-royalty-rate u1000) ERR_UNAUTHORIZED_ACCESS)
        
        ;; Process payment to generator developer and platform
        (if (> generator-cost u0)
            (begin
                (try! (stx-transfer? developer-earnings tx-sender generator-developer))
                (try! (stx-transfer? platform-commission tx-sender PLATFORM_OWNER))
            )
            true
        )
        
        ;; Mint the NFT artwork
        (try! (nft-mint? artforge-creation artwork-id tx-sender))
        
        ;; Store artwork metadata
        (map-set artwork-metadata-uri artwork-id metadata-uri)
        (map-set artwork-generator-id artwork-id generator-key)
        (map-set artwork-random-seed artwork-id random-seed)
        (map-set artwork-original-creator artwork-id tx-sender)
        (map-set artwork-royalty-rate artwork-id creator-royalty-rate)
        
        ;; Update tracking counters
        (var-set current-token-counter (+ artwork-id u1))
        (map-set generator-mint-count generator-key 
            (+ (default-to u0 (map-get? generator-mint-count generator-key)) u1))
        (map-set creator-token-balance tx-sender 
            (+ (default-to u0 (map-get? creator-token-balance tx-sender)) u1))
        
        (ok artwork-id)
    )
)

;; Get artwork metadata and details
(define-read-only (get-artwork-details (artwork-id uint))
    (let (
        (generator-key (map-get? artwork-generator-id artwork-id))
        (random-seed (map-get? artwork-random-seed artwork-id))
        (original-creator (map-get? artwork-original-creator artwork-id))
        (royalty-rate (map-get? artwork-royalty-rate artwork-id))
    )
        (ok {
            generator: generator-key,
            seed: random-seed,
            creator: original-creator,
            royalty: royalty-rate
        })
    )
)

;; Get creator's artwork count
(define-read-only (get-creator-artwork-count (creator principal))
    (default-to u0 (map-get? creator-token-balance creator))
)

;; Get generator usage statistics
(define-read-only (get-generator-usage-stats (generator-key (string-ascii 64)))
    (default-to u0 (map-get? generator-mint-count generator-key))
)

;; Admin function to update platform commission rate
(define-public (update-commission-rate (new-rate uint))
    (begin
        (asserts! (is-eq tx-sender PLATFORM_OWNER) ERR_UNAUTHORIZED_ACCESS)
        (asserts! (<= new-rate u2000) ERR_UNAUTHORIZED_ACCESS) ;; Max 20%
        (ok (var-set commission-rate new-rate))
    )
)

;; Admin function to toggle generator availability
(define-public (toggle-generator-availability (generator-key (string-ascii 64)))
    (let ((generator-details (unwrap! (map-get? art-generators generator-key) ERR_GENERATOR_NOT_FOUND)))
        (asserts! (or 
            (is-eq tx-sender PLATFORM_OWNER) 
            (is-eq tx-sender (get developer generator-details))
        ) ERR_UNAUTHORIZED_ACCESS)
        (ok (map-set art-generators generator-key 
            (merge generator-details { is-enabled: (not (get is-enabled generator-details)) })
        ))
    )
)

;; Get platform overview statistics
(define-read-only (get-platform-overview)
    (ok {
        total-artworks-created: (- (var-get current-token-counter) u1),
        collection-size-limit: (var-get collection-size-limit),
        current-commission-rate: (var-get commission-rate)
    })
)