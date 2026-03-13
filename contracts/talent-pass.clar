;; NFT Talent Pass - Professional Credential System
;; A verifiable NFT-based resume system for job seekers

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-authorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-transfer-failed (err u105))

;; Data Variables
(define-data-var last-token-id uint u0)

;; NFT Definition
(define-non-fungible-token talent-pass uint)

;; Data Maps

;; Basic profile information for each talent pass
(define-map talent-pass-profiles
    uint
    {
        owner: principal,
        full-name: (string-ascii 100),
        bio: (string-utf8 500),
        professional-title: (string-ascii 100),
        created-at: uint,
        metadata-uri: (string-ascii 256)
    }
)

;; Skills associated with each talent pass
(define-map talent-pass-skills
    { pass-id: uint, skill-id: uint }
    {
        skill-name: (string-ascii 50),
        proficiency-level: uint,
        years-experience: uint,
        verified: bool,
        added-at: uint
    }
)

;; Track skill count per pass
(define-map skill-counter
    uint
    uint
)

;; Endorsements for specific skills
(define-map skill-endorsements
    { pass-id: uint, skill-id: uint, endorsement-id: uint }
    {
        endorser: principal,
        endorser-name: (string-ascii 100),
        comment: (string-utf8 300),
        endorsed-at: uint
    }
)

;; Track endorsement count per skill
(define-map endorsement-counter
    { pass-id: uint, skill-id: uint }
    uint
)

;; Employment history entries
(define-map employment-history
    { pass-id: uint, job-id: uint }
    {
        company-name: (string-ascii 100),
        position: (string-ascii 100),
        start-date: uint,
        end-date: uint,
        description: (string-utf8 500),
        is-current: bool
    }
)

;; Track employment count per pass
(define-map employment-counter
    uint
    uint
)

;; Achievements and certifications
(define-map achievements
    { pass-id: uint, achievement-id: uint }
    {
        title: (string-ascii 100),
        description: (string-utf8 300),
        issued-by: (string-ascii 100),
        date-achieved: uint,
        verification-url: (string-ascii 256)
    }
)

;; Track achievement count per pass
(define-map achievement-counter
    uint
    uint
)

;; Private Functions

(define-private (get-next-token-id)
    (let ((current-id (var-get last-token-id)))
        (var-set last-token-id (+ current-id u1))
        current-id
    )
)

;; Public Functions

;; Mint a new talent pass NFT
(define-public (mint-talent-pass 
    (full-name (string-ascii 100))
    (bio (string-utf8 500))
    (professional-title (string-ascii 100))
    (metadata-uri (string-ascii 256)))
    (let 
        (
            (token-id (get-next-token-id))
        )
        (try! (nft-mint? talent-pass token-id tx-sender))
        (map-set talent-pass-profiles token-id {
            owner: tx-sender,
            full-name: full-name,
            bio: bio,
            professional-title: professional-title,
            created-at: stacks-block-height,
            metadata-uri: metadata-uri
        })
        (map-set skill-counter token-id u0)
        (map-set employment-counter token-id u0)
        (map-set achievement-counter token-id u0)
        (ok token-id)
    )
)

;; Add a skill to a talent pass
(define-public (add-skill
    (pass-id uint)
    (skill-name (string-ascii 50))
    (proficiency-level uint)
    (years-experience uint))
    (let
        (
            (pass-owner (unwrap! (nft-get-owner? talent-pass pass-id) err-not-found))
            (current-skill-count (default-to u0 (map-get? skill-counter pass-id)))
        )
        (asserts! (is-eq tx-sender pass-owner) err-not-authorized)
        (asserts! (<= proficiency-level u100) err-invalid-input)
        (map-set talent-pass-skills 
            { pass-id: pass-id, skill-id: current-skill-count }
            {
                skill-name: skill-name,
                proficiency-level: proficiency-level,
                years-experience: years-experience,
                verified: false,
                added-at: stacks-block-height
            }
        )
        (map-set skill-counter pass-id (+ current-skill-count u1))
        (map-set endorsement-counter { pass-id: pass-id, skill-id: current-skill-count } u0)
        (ok current-skill-count)
    )
)

;; Update skill proficiency level
(define-public (update-skill-level
    (pass-id uint)
    (skill-id uint)
    (new-proficiency uint)
    (new-years uint))
    (let
        (
            (pass-owner (unwrap! (nft-get-owner? talent-pass pass-id) err-not-found))
            (skill (unwrap! (map-get? talent-pass-skills { pass-id: pass-id, skill-id: skill-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender pass-owner) err-not-authorized)
        (asserts! (<= new-proficiency u100) err-invalid-input)
        (map-set talent-pass-skills
            { pass-id: pass-id, skill-id: skill-id }
            (merge skill {
                proficiency-level: new-proficiency,
                years-experience: new-years
            })
        )
        (ok true)
    )
)

;; Add an endorsement to a skill
(define-public (add-endorsement
    (pass-id uint)
    (skill-id uint)
    (endorser-name (string-ascii 100))
    (comment (string-utf8 300)))
    (let
        (
            (skill (unwrap! (map-get? talent-pass-skills { pass-id: pass-id, skill-id: skill-id }) err-not-found))
            (current-endorsement-count (default-to u0 (map-get? endorsement-counter { pass-id: pass-id, skill-id: skill-id })))
        )
        (map-set skill-endorsements
            { pass-id: pass-id, skill-id: skill-id, endorsement-id: current-endorsement-count }
            {
                endorser: tx-sender,
                endorser-name: endorser-name,
                comment: comment,
                endorsed-at: stacks-block-height
            }
        )
        (map-set endorsement-counter 
            { pass-id: pass-id, skill-id: skill-id }
            (+ current-endorsement-count u1)
        )
        (ok current-endorsement-count)
    )
)

;; Add employment history entry
(define-public (add-employment
    (pass-id uint)
    (company-name (string-ascii 100))
    (position (string-ascii 100))
    (start-date uint)
    (end-date uint)
    (description (string-utf8 500))
    (is-current bool))
    (let
        (
            (pass-owner (unwrap! (nft-get-owner? talent-pass pass-id) err-not-found))
            (current-job-count (default-to u0 (map-get? employment-counter pass-id)))
        )
        (asserts! (is-eq tx-sender pass-owner) err-not-authorized)
        (map-set employment-history
            { pass-id: pass-id, job-id: current-job-count }
            {
                company-name: company-name,
                position: position,
                start-date: start-date,
                end-date: end-date,
                description: description,
                is-current: is-current
            }
        )
        (map-set employment-counter pass-id (+ current-job-count u1))
        (ok current-job-count)
    )
)

;; Add achievement or certification
(define-public (add-achievement
    (pass-id uint)
    (title (string-ascii 100))
    (description (string-utf8 300))
    (issued-by (string-ascii 100))
    (date-achieved uint)
    (verification-url (string-ascii 256)))
    (let
        (
            (pass-owner (unwrap! (nft-get-owner? talent-pass pass-id) err-not-found))
            (current-achievement-count (default-to u0 (map-get? achievement-counter pass-id)))
        )
        (asserts! (is-eq tx-sender pass-owner) err-not-authorized)
        (map-set achievements
            { pass-id: pass-id, achievement-id: current-achievement-count }
            {
                title: title,
                description: description,
                issued-by: issued-by,
                date-achieved: date-achieved,
                verification-url: verification-url
            }
        )
        (map-set achievement-counter pass-id (+ current-achievement-count u1))
        (ok current-achievement-count)
    )
)

;; Transfer talent pass to new owner
(define-public (transfer-pass (pass-id uint) (new-owner principal))
    (let
        (
            (current-owner (unwrap! (nft-get-owner? talent-pass pass-id) err-not-found))
        )
        (asserts! (is-eq tx-sender current-owner) err-not-authorized)
        (try! (nft-transfer? talent-pass pass-id current-owner new-owner))
        (ok true)
    )
)

;; Read-only Functions

;; Get talent pass owner
(define-read-only (get-pass-owner (pass-id uint))
    (ok (nft-get-owner? talent-pass pass-id))
)

;; Get talent pass URI
(define-read-only (get-pass-uri (pass-id uint))
    (ok (some (concat "ipfs://" (get metadata-uri (unwrap! (map-get? talent-pass-profiles pass-id) err-not-found)))))
)

;; Get profile information
(define-read-only (get-pass-profile (pass-id uint))
    (ok (map-get? talent-pass-profiles pass-id))
)

;; Get specific skill details
(define-read-only (get-skill (pass-id uint) (skill-id uint))
    (ok (map-get? talent-pass-skills { pass-id: pass-id, skill-id: skill-id }))
)

;; Get skill count for a pass
(define-read-only (get-skill-count (pass-id uint))
    (ok (default-to u0 (map-get? skill-counter pass-id)))
)

;; Get specific endorsement
(define-read-only (get-endorsement (pass-id uint) (skill-id uint) (endorsement-id uint))
    (ok (map-get? skill-endorsements { pass-id: pass-id, skill-id: skill-id, endorsement-id: endorsement-id }))
)

;; Get endorsement count for a skill
(define-read-only (get-endorsement-count (pass-id uint) (skill-id uint))
    (ok (default-to u0 (map-get? endorsement-counter { pass-id: pass-id, skill-id: skill-id })))
)

;; Get employment history entry
(define-read-only (get-employment (pass-id uint) (job-id uint))
    (ok (map-get? employment-history { pass-id: pass-id, job-id: job-id }))
)

;; Get employment count
(define-read-only (get-employment-count (pass-id uint))
    (ok (default-to u0 (map-get? employment-counter pass-id)))
)

;; Get achievement details
(define-read-only (get-achievement (pass-id uint) (achievement-id uint))
    (ok (map-get? achievements { pass-id: pass-id, achievement-id: achievement-id }))
)

;; Get achievement count
(define-read-only (get-achievement-count (pass-id uint))
    (ok (default-to u0 (map-get? achievement-counter pass-id)))
)

;; Get total number of talent passes minted
(define-read-only (get-total-passes)
    (ok (var-get last-token-id))
)

;; Get last token ID
(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

