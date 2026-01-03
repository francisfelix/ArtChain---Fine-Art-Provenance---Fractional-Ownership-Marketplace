;; ArtChain - Fine Art Provenance & Fractional Ownership Marketplace
;; A decentralized platform for authenticating, tracking, and fractionally owning fine art

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-shares (err u105))
(define-constant err-artwork-not-verified (err u106))
(define-constant err-invalid-percentage (err u107))
(define-constant err-sale-not-active (err u108))
(define-constant err-invalid-price (err u109))
(define-constant err-not-approved (err u110))
(define-constant err-transfer-failed (err u111))
(define-constant err-auction-ended (err u112))
(define-constant err-auction-active (err u113))
(define-constant err-bid-too-low (err u114))

;; Data Variables
(define-data-var artwork-nonce uint u0)
(define-data-var sale-nonce uint u0)
(define-data-var auction-nonce uint u0)
(define-data-var transfer-nonce uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% in basis points

;; Artwork Status
(define-constant status-pending-verification u0)
(define-constant status-verified u1)
(define-constant status-disputed u2)
(define-constant status-archived u3)

;; Sale Types
(define-constant sale-type-fixed u1)
(define-constant sale-type-auction u2)

;; Data Maps

;; Artwork Registry - Complete provenance tracking
(define-map artworks
  { artwork-id: uint }
  {
    artist: principal,
    title: (string-utf8 200),
    description: (string-utf8 1000),
    creation-year: uint,
    medium: (string-ascii 100),
    dimensions: (string-ascii 100),
    ipfs-hash: (string-ascii 100), ;; Image/metadata storage
    certificate-hash: (string-ascii 100), ;; Authenticity certificate
    total-shares: uint,
    status: uint,
    verified-by: (optional principal),
    verification-timestamp: uint,
    current-valuation: uint,
    created-timestamp: uint
  }
)

;; Fractional Ownership - Track share distribution
(define-map share-balances
  { artwork-id: uint, owner: principal }
  { shares: uint }
)

;; Owner's artwork list for easy lookup
(define-map owner-artworks
  { owner: principal, index: uint }
  { artwork-id: uint }
)

(define-map owner-artwork-count
  { owner: principal }
  { count: uint }
)

;; Provenance History - Complete ownership chain
(define-map provenance-records
  { transfer-id: uint }
  {
    artwork-id: uint,
    from: principal,
    to: principal,
    shares-transferred: uint,
    price: uint,
    transfer-timestamp: uint,
    transfer-type: (string-ascii 50),
    notes: (string-utf8 500)
  }
)

;; Track transfers per artwork
(define-map artwork-transfer-history
  { artwork-id: uint, index: uint }
  { transfer-id: uint }
)

(define-map artwork-transfer-count
  { artwork-id: uint }
  { count: uint }
)

;; Fixed Price Sales
(define-map fixed-sales
  { sale-id: uint }
  {
    artwork-id: uint,
    seller: principal,
    shares-for-sale: uint,
    price-per-share: uint,
    is-active: bool,
    created-timestamp: uint
  }
)

;; Auction Sales
(define-map auctions
  { auction-id: uint }
  {
    artwork-id: uint,
    seller: principal,
    shares-for-sale: uint,
    starting-price: uint,
    current-bid: uint,
    highest-bidder: (optional principal),
    start-timestamp: uint,
    end-timestamp: uint,
    is-active: bool,
    minimum-increment: uint
  }
)

;; Bid history for auctions
(define-map auction-bids
  { auction-id: uint, index: uint }
  {
    bidder: principal,
    amount: uint,
    timestamp: uint
  }
)

(define-map auction-bid-count
  { auction-id: uint }
  { count: uint }
)

;; Expert Verifiers Registry
(define-map expert-verifiers
  { verifier: principal }
  {
    is-active: bool,
    specialization: (string-ascii 100),
    verification-count: uint,
    approval-timestamp: uint
  }
)

;; Artwork Appraisals
(define-map appraisals
  { artwork-id: uint, appraiser: principal }
  {
    valuation: uint,
    appraisal-timestamp: uint,
    notes: (string-utf8 500)
  }
)

;; Exhibition History
(define-map exhibitions
  { artwork-id: uint, index: uint }
  {
    venue: (string-utf8 200),
    location: (string-utf8 100),
    start-date: uint,
    end-date: uint,
    notes: (string-utf8 300)
  }
)

(define-map exhibition-count
  { artwork-id: uint }
  { count: uint }
)

;; Read-only Functions

(define-read-only (get-artwork (artwork-id uint))
  (map-get? artworks { artwork-id: artwork-id })
)

(define-read-only (get-share-balance (artwork-id uint) (owner principal))
  (default-to { shares: u0 } 
    (map-get? share-balances { artwork-id: artwork-id, owner: owner }))
)

(define-read-only (get-owner-artwork-count (owner principal))
  (default-to { count: u0 } (map-get? owner-artwork-count { owner: owner }))
)

(define-read-only (get-owner-artwork-at-index (owner principal) (index uint))
  (map-get? owner-artworks { owner: owner, index: index })
)

(define-read-only (get-transfer-count (artwork-id uint))
  (default-to { count: u0 } (map-get? artwork-transfer-count { artwork-id: artwork-id }))
)

(define-read-only (get-transfer-at-index (artwork-id uint) (index uint))
  (match (map-get? artwork-transfer-history { artwork-id: artwork-id, index: index })
    record (map-get? provenance-records { transfer-id: (get transfer-id record) })
    none
  )
)

(define-read-only (get-fixed-sale (sale-id uint))
  (map-get? fixed-sales { sale-id: sale-id })
)

(define-read-only (get-auction (auction-id uint))
  (map-get? auctions { auction-id: auction-id })
)

(define-read-only (is-expert-verifier (verifier principal))
  (match (map-get? expert-verifiers { verifier: verifier })
    expert (get is-active expert)
    false
  )
)

(define-read-only (get-appraisal (artwork-id uint) (appraiser principal))
  (map-get? appraisals { artwork-id: artwork-id, appraiser: appraiser })
)

(define-read-only (get-exhibition-count (artwork-id uint))
  (default-to { count: u0 } (map-get? exhibition-count { artwork-id: artwork-id }))
)

(define-read-only (get-exhibition-at-index (artwork-id uint) (index uint))
  (map-get? exhibitions { artwork-id: artwork-id, index: index })
)

(define-read-only (calculate-platform-fee (amount uint))
  (/ (* amount (var-get platform-fee-percentage)) u10000)
)

(define-read-only (is-auction-ended (auction-id uint) (current-timestamp uint))
  (match (map-get? auctions { auction-id: auction-id })
    auction-data (>= current-timestamp (get end-timestamp auction-data))
    true
  )
)

;; Public Functions

;; Register a new artwork with initial ownership
(define-public (register-artwork
  (title (string-utf8 200))
  (description (string-utf8 1000))
  (creation-year uint)
  (medium (string-ascii 100))
  (dimensions (string-ascii 100))
  (ipfs-hash (string-ascii 100))
  (certificate-hash (string-ascii 100))
  (total-shares uint)
  (initial-valuation uint)
  (created-timestamp uint))
  (let
    (
      (new-artwork-id (+ (var-get artwork-nonce) u1))
      (owner-count (get count (get-owner-artwork-count tx-sender)))
    )
    (asserts! (> total-shares u0) err-invalid-amount)
    (asserts! (> initial-valuation u0) err-invalid-price)
    
    ;; Create artwork record
    (map-set artworks
      { artwork-id: new-artwork-id }
      {
        artist: tx-sender,
        title: title,
        description: description,
        creation-year: creation-year,
        medium: medium,
        dimensions: dimensions,
        ipfs-hash: ipfs-hash,
        certificate-hash: certificate-hash,
        total-shares: total-shares,
        status: status-pending-verification,
        verified-by: none,
        verification-timestamp: u0,
        current-valuation: initial-valuation,
        created-timestamp: created-timestamp
      }
    )
    
    ;; Assign all shares to artist initially
    (map-set share-balances
      { artwork-id: new-artwork-id, owner: tx-sender }
      { shares: total-shares }
    )
    
    ;; Track artwork ownership
    (map-set owner-artworks
      { owner: tx-sender, index: owner-count }
      { artwork-id: new-artwork-id }
    )
    
    (map-set owner-artwork-count
      { owner: tx-sender }
      { count: (+ owner-count u1) }
    )
    
    ;; Initialize transfer count
    (map-set artwork-transfer-count
      { artwork-id: new-artwork-id }
      { count: u0 }
    )
    
    (var-set artwork-nonce new-artwork-id)
    (ok new-artwork-id)
  )
)

;; Verify artwork authenticity (by expert verifier)
(define-public (verify-artwork 
  (artwork-id uint)
  (verification-timestamp uint))
  (let
    (
      (artwork-data (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-not-found))
    )
    (asserts! (is-expert-verifier tx-sender) err-not-approved)
    
    (map-set artworks
      { artwork-id: artwork-id }
      (merge artwork-data {
        status: status-verified,
        verified-by: (some tx-sender),
        verification-timestamp: verification-timestamp
      })
    )
    
    ;; Update verifier stats
    (match (map-get? expert-verifiers { verifier: tx-sender })
      verifier-data
        (map-set expert-verifiers
          { verifier: tx-sender }
          (merge verifier-data { 
            verification-count: (+ (get verification-count verifier-data) u1)
          })
        )
      false
    )
    
    (ok true)
  )
)

;; Transfer shares between parties
(define-public (transfer-shares
  (artwork-id uint)
  (recipient principal)
  (shares uint)
  (price uint)
  (transfer-timestamp uint)
  (notes (string-utf8 500)))
  (let
    (
      (artwork-data (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-not-found))
      (sender-balance (get shares (get-share-balance artwork-id tx-sender)))
      (recipient-balance (get shares (get-share-balance artwork-id recipient)))
      (new-transfer-id (+ (var-get transfer-nonce) u1))
      (transfer-count (get count (get-transfer-count artwork-id)))
    )
    (asserts! (>= sender-balance shares) err-insufficient-shares)
    (asserts! (> shares u0) err-invalid-amount)
    
    ;; Update sender balance
    (map-set share-balances
      { artwork-id: artwork-id, owner: tx-sender }
      { shares: (- sender-balance shares) }
    )
    
    ;; Update recipient balance
    (map-set share-balances
      { artwork-id: artwork-id, owner: recipient }
      { shares: (+ recipient-balance shares) }
    )
    
    ;; Record provenance
    (map-set provenance-records
      { transfer-id: new-transfer-id }
      {
        artwork-id: artwork-id,
        from: tx-sender,
        to: recipient,
        shares-transferred: shares,
        price: price,
        transfer-timestamp: transfer-timestamp,
        transfer-type: "direct-transfer",
        notes: notes
      }
    )
    
    ;; Update transfer history
    (map-set artwork-transfer-history
      { artwork-id: artwork-id, index: transfer-count }
      { transfer-id: new-transfer-id }
    )
    
    (map-set artwork-transfer-count
      { artwork-id: artwork-id }
      { count: (+ transfer-count u1) }
    )
    
    (var-set transfer-nonce new-transfer-id)
    (ok new-transfer-id)
  )
)

;; Create a fixed-price sale listing
(define-public (create-fixed-sale
  (artwork-id uint)
  (shares-for-sale uint)
  (price-per-share uint)
  (created-timestamp uint))
  (let
    (
      (artwork-data (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-not-found))
      (seller-balance (get shares (get-share-balance artwork-id tx-sender)))
      (new-sale-id (+ (var-get sale-nonce) u1))
    )
    (asserts! (is-eq (get status artwork-data) status-verified) err-artwork-not-verified)
    (asserts! (>= seller-balance shares-for-sale) err-insufficient-shares)
    (asserts! (> shares-for-sale u0) err-invalid-amount)
    (asserts! (> price-per-share u0) err-invalid-price)
    
    (map-set fixed-sales
      { sale-id: new-sale-id }
      {
        artwork-id: artwork-id,
        seller: tx-sender,
        shares-for-sale: shares-for-sale,
        price-per-share: price-per-share,
        is-active: true,
        created-timestamp: created-timestamp
      }
    )
    
    (var-set sale-nonce new-sale-id)
    (ok new-sale-id)
  )
)

;; Purchase shares from fixed-price sale
(define-public (purchase-from-sale
  (sale-id uint)
  (shares-to-buy uint)
  (purchase-timestamp uint))
  (let
    (
      (sale-data (unwrap! (map-get? fixed-sales { sale-id: sale-id }) err-not-found))
      (seller-balance (get shares (get-share-balance (get artwork-id sale-data) (get seller sale-data))))
      (total-price (* shares-to-buy (get price-per-share sale-data)))
      (platform-fee (calculate-platform-fee total-price))
      (seller-payment (- total-price platform-fee))
    )
    (asserts! (get is-active sale-data) err-sale-not-active)
    (asserts! (<= shares-to-buy (get shares-for-sale sale-data)) err-invalid-amount)
    (asserts! (>= seller-balance shares-to-buy) err-insufficient-shares)
    
    ;; Transfer payment
    (try! (stx-transfer? total-price tx-sender (get seller sale-data)))
    
    ;; Transfer shares
    (try! (transfer-shares 
      (get artwork-id sale-data)
      tx-sender
      shares-to-buy
      total-price
      purchase-timestamp
      u"Purchase from fixed-price sale"))
    
    ;; Update or close sale
    (if (is-eq shares-to-buy (get shares-for-sale sale-data))
      (map-set fixed-sales
        { sale-id: sale-id }
        (merge sale-data { is-active: false }))
      (map-set fixed-sales
        { sale-id: sale-id }
        (merge sale-data { 
          shares-for-sale: (- (get shares-for-sale sale-data) shares-to-buy)
        }))
    )
    
    (ok true)
  )
)

;; Create an auction
(define-public (create-auction
  (artwork-id uint)
  (shares-for-sale uint)
  (starting-price uint)
  (start-timestamp uint)
  (duration-seconds uint)
  (minimum-increment uint))
  (let
    (
      (artwork-data (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-not-found))
      (seller-balance (get shares (get-share-balance artwork-id tx-sender)))
      (new-auction-id (+ (var-get auction-nonce) u1))
      (end-timestamp (+ start-timestamp duration-seconds))
    )
    (asserts! (is-eq (get status artwork-data) status-verified) err-artwork-not-verified)
    (asserts! (>= seller-balance shares-for-sale) err-insufficient-shares)
    (asserts! (> shares-for-sale u0) err-invalid-amount)
    (asserts! (> starting-price u0) err-invalid-price)
    (asserts! (> duration-seconds u0) err-invalid-amount)
    
    (map-set auctions
      { auction-id: new-auction-id }
      {
        artwork-id: artwork-id,
        seller: tx-sender,
        shares-for-sale: shares-for-sale,
        starting-price: starting-price,
        current-bid: u0,
        highest-bidder: none,
        start-timestamp: start-timestamp,
        end-timestamp: end-timestamp,
        is-active: true,
        minimum-increment: minimum-increment
      }
    )
    
    ;; Initialize bid count
    (map-set auction-bid-count
      { auction-id: new-auction-id }
      { count: u0 }
    )
    
    (var-set auction-nonce new-auction-id)
    (ok new-auction-id)
  )
)

;; Place a bid on an auction
(define-public (place-bid
  (auction-id uint)
  (bid-amount uint)
  (bid-timestamp uint))
  (let
    (
      (auction-data (unwrap! (map-get? auctions { auction-id: auction-id }) err-not-found))
      (bid-count (get count (default-to { count: u0 } (map-get? auction-bid-count { auction-id: auction-id }))))
      (min-bid (if (is-eq (get current-bid auction-data) u0)
                  (get starting-price auction-data)
                  (+ (get current-bid auction-data) (get minimum-increment auction-data))))
    )
    (asserts! (get is-active auction-data) err-sale-not-active)
    (asserts! (< bid-timestamp (get end-timestamp auction-data)) err-auction-ended)
    (asserts! (>= bid-timestamp (get start-timestamp auction-data)) err-sale-not-active)
    (asserts! (>= bid-amount min-bid) err-bid-too-low)
    
    ;; Return previous bid if exists
    (match (get highest-bidder auction-data)
      prev-bidder
        (try! (stx-transfer? (get current-bid auction-data) (as-contract tx-sender) prev-bidder))
      true
    )
    
    ;; Escrow new bid
    (try! (stx-transfer? bid-amount tx-sender (as-contract tx-sender)))
    
    ;; Update auction
    (map-set auctions
      { auction-id: auction-id }
      (merge auction-data {
        current-bid: bid-amount,
        highest-bidder: (some tx-sender)
      })
    )
    
    ;; Record bid
    (map-set auction-bids
      { auction-id: auction-id, index: bid-count }
      {
        bidder: tx-sender,
        amount: bid-amount,
        timestamp: bid-timestamp
      }
    )
    
    (map-set auction-bid-count
      { auction-id: auction-id }
      { count: (+ bid-count u1) }
    )
    
    (ok true)
  )
)

;; Finalize auction after end time
(define-public (finalize-auction
  (auction-id uint)
  (finalize-timestamp uint))
  (let
    (
      (auction-data (unwrap! (map-get? auctions { auction-id: auction-id }) err-not-found))
      (platform-fee (calculate-platform-fee (get current-bid auction-data)))
      (seller-payment (- (get current-bid auction-data) platform-fee))
    )
    (asserts! (get is-active auction-data) err-sale-not-active)
    (asserts! (>= finalize-timestamp (get end-timestamp auction-data)) err-auction-active)
    
    (match (get highest-bidder auction-data)
      winner
        (begin
          ;; Transfer payment to seller
          (try! (as-contract (stx-transfer? (get current-bid auction-data) tx-sender (get seller auction-data))))
          
          ;; Transfer shares to winner
          (try! (transfer-shares
            (get artwork-id auction-data)
            winner
            (get shares-for-sale auction-data)
            (get current-bid auction-data)
            finalize-timestamp
            u"Auction sale"))
          
          ;; Mark auction as complete
          (map-set auctions
            { auction-id: auction-id }
            (merge auction-data { is-active: false })
          )
          
          (ok true)
        )
      ;; No bids - just close auction
      (begin
        (map-set auctions
          { auction-id: auction-id }
          (merge auction-data { is-active: false })
        )
        (ok false)
      )
    )
  )
)

;; Add appraisal from expert
(define-public (add-appraisal
  (artwork-id uint)
  (valuation uint)
  (appraisal-timestamp uint)
  (notes (string-utf8 500)))
  (let
    (
      (artwork-data (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-not-found))
    )
    (asserts! (is-expert-verifier tx-sender) err-not-approved)
    (asserts! (> valuation u0) err-invalid-price)
    
    (map-set appraisals
      { artwork-id: artwork-id, appraiser: tx-sender }
      {
        valuation: valuation,
        appraisal-timestamp: appraisal-timestamp,
        notes: notes
      }
    )
    
    ;; Update artwork valuation
    (map-set artworks
      { artwork-id: artwork-id }
      (merge artwork-data { current-valuation: valuation })
    )
    
    (ok true)
  )
)

;; Add exhibition record
(define-public (add-exhibition
  (artwork-id uint)
  (venue (string-utf8 200))
  (location (string-utf8 100))
  (start-date uint)
  (end-date uint)
  (notes (string-utf8 300)))
  (let
    (
      (artwork-data (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-not-found))
      (exhibition-idx (get count (get-exhibition-count artwork-id)))
      (sender-balance (get shares (get-share-balance artwork-id tx-sender)))
    )
    ;; Only shareholders can add exhibitions
    (asserts! (> sender-balance u0) err-unauthorized)
    
    (map-set exhibitions
      { artwork-id: artwork-id, index: exhibition-idx }
      {
        venue: venue,
        location: location,
        start-date: start-date,
        end-date: end-date,
        notes: notes
      }
    )
    
    (map-set exhibition-count
      { artwork-id: artwork-id }
      { count: (+ exhibition-idx u1) }
    )
    
    (ok exhibition-idx)
  )
)

;; Cancel fixed sale
(define-public (cancel-fixed-sale (sale-id uint))
  (let
    (
      (sale-data (unwrap! (map-get? fixed-sales { sale-id: sale-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get seller sale-data)) err-unauthorized)
    (asserts! (get is-active sale-data) err-sale-not-active)
    
    (map-set fixed-sales
      { sale-id: sale-id }
      (merge sale-data { is-active: false })
    )
    
    (ok true)
  )
)

;; Admin Functions

;; Approve expert verifier
(define-public (approve-verifier
  (verifier principal)
  (specialization (string-ascii 100))
  (approval-timestamp uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set expert-verifiers
      { verifier: verifier }
      {
        is-active: true,
        specialization: specialization,
        verification-count: u0,
        approval-timestamp: approval-timestamp
      }
    )
    
    (ok true)
  )
)

;; Revoke verifier status
(define-public (revoke-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (match (map-get? expert-verifiers { verifier: verifier })
      verifier-data
        (begin
          (map-set expert-verifiers
            { verifier: verifier }
            (merge verifier-data { is-active: false })
          )
          (ok true)
        )
      err-not-found
    )
  )
)

;; Update platform fee
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u1000) err-invalid-percentage) ;; Max 10%
    
    (var-set platform-fee-percentage new-fee)
    (ok true)
  )
)

;; Dispute artwork (by verifier or owner)
(define-public (dispute-artwork (artwork-id uint))
  (let
    (
      (artwork-data (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-not-found))
    )
    (asserts! 
      (or 
        (is-eq tx-sender contract-owner)
        (is-expert-verifier tx-sender))
      err-unauthorized)
    
    (map-set artworks
      { artwork-id: artwork-id }
      (merge artwork-data { status: status-disputed })
    )
    
    (ok true)
  )
)