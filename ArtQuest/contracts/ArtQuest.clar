;; ArtQuest
;; A creative journey and artistic milestone smart contract with inspiration-based rewards

(define-non-fungible-token creative-milestone uint)
(define-non-fungible-token inspiration-crystal uint)

(define-map art-journeys 
    { journey-id: uint } 
    { 
        quest-title: (string-ascii 50),
        launch-moment: uint,
        max-artists: uint,
        current-artists: uint,
        inspiration-value: uint,
        medium-tags: (list 10 (string-ascii 20))
    }
)

(define-map artist-milestones 
    { artist: principal } 
    { milestones: (list 100 uint) }
)

(define-map artist-inspiration
    { artist: principal }
    { 
        total-inspiration: uint,
        spent-inspiration: uint,
        medium-harmonies: (list 10 uint)
    }
)

(define-map journey-artists
    { journey-id: uint }
    { artists: (list 1000 principal) }
)

(define-map medium-synergies
    { medium-tag: (string-ascii 20) }
    { synergy-boost: uint }
)

(define-data-var milestone-counter uint u0)
(define-data-var journey-counter uint u0)

;; Error constants
(define-constant ERR-PERMISSION-DENIED (err u100))
(define-constant ERR-JOURNEY-COMPLETE (err u101))
(define-constant ERR-ALREADY-EMBARKED (err u102))
(define-constant ERR-INSUFFICIENT-INSPIRATION (err u103))
(define-constant ERR-INSPIRATION-GRANT-FAILED (err u104))
(define-constant ERR-INVALID-JOURNEY-PARAMS (err u105))
(define-constant ERR-MEDIUM-NOT-EXISTS (err u106))
(define-constant ERR-INVALID-MEDIUM-TAG (err u107))

;; Validation Constants
(define-constant MAX-QUEST-TITLE-LENGTH u50)
(define-constant MAX-ARTISTS u1000)
(define-constant MAX-INSPIRATION-VALUE u10000)
(define-constant MAX-MEDIUM-TAGS u10)
(define-constant MAX-SYNERGY-BOOST u5)
(define-constant MAX-MEDIUM-TAG-LENGTH u20)

;; Administrative Functions

(define-public (forge-medium-synergy 
    (medium-tag (string-ascii 20)) 
    (boost uint))
    (begin
        ;; Validate medium-tag
        (asserts! 
            (and 
                (> (len medium-tag) u0)
                (<= (len medium-tag) MAX-MEDIUM-TAG-LENGTH))
            ERR-INVALID-MEDIUM-TAG)

        ;; Validate boost
        (asserts! 
            (and 
                (> boost u0)
                (<= boost MAX-SYNERGY-BOOST))
            ERR-INVALID-JOURNEY-PARAMS)

        (try! (validate-quest-master))
        (map-set medium-synergies 
            { medium-tag: medium-tag }
            { synergy-boost: boost })
        (ok medium-tag)))

(define-public (create-art-journey 
    (quest-title (string-ascii 50)) 
    (launch-moment uint) 
    (max-artists uint) 
    (inspiration-value uint)
    (medium-tags (list 10 (string-ascii 20))))
    ;; Input validation
    (begin
        ;; Validate quest title length
        (asserts! 
            (and 
                (> (len quest-title) u0)
                (<= (len quest-title) MAX-QUEST-TITLE-LENGTH))
            ERR-INVALID-JOURNEY-PARAMS)

        ;; Validate medium tags
        (asserts! 
            (<= (len medium-tags) MAX-MEDIUM-TAGS) 
            ERR-INVALID-JOURNEY-PARAMS)

        ;; Validate launch moment (ensure it's a future date)
        (asserts! (> launch-moment stacks-block-height) ERR-INVALID-JOURNEY-PARAMS)

        ;; Validate max artists
        (asserts! 
            (and 
                (> max-artists u0)
                (<= max-artists MAX-ARTISTS))
            ERR-INVALID-JOURNEY-PARAMS)

        ;; Validate inspiration value
        (asserts! 
            (and 
                (> inspiration-value u0)
                (<= inspiration-value MAX-INSPIRATION-VALUE))
            ERR-INVALID-JOURNEY-PARAMS)

        ;; Proceed with journey creation
        (let ((journey-id (+ (var-get journey-counter) u1)))
            (try! (validate-quest-master))
            (map-set art-journeys 
                { journey-id: journey-id }
                {
                    quest-title: quest-title,
                    launch-moment: launch-moment,
                    max-artists: max-artists,
                    current-artists: u0,
                    inspiration-value: inspiration-value,
                    medium-tags: medium-tags
                })
            (var-set journey-counter journey-id)
            (ok journey-id))))

(define-public (embark-on-journey (journey-id uint))
    (let ((journey (unwrap! (map-get? art-journeys { journey-id: journey-id }) (err u404)))
          (current-count (get current-artists journey))
          (max-count (get max-artists journey)))
        
        ;; Check if journey is full
        (asserts! (< current-count max-count) ERR-JOURNEY-COMPLETE)
        
        ;; Check if artist has already embarked
        (asserts! (has-not-embarked tx-sender journey-id) ERR-ALREADY-EMBARKED)
        
        ;; Mint milestone and calculate medium inspiration
        (let ((milestone-id (+ (var-get milestone-counter) u1))
              (inspiration-result (calculate-medium-inspiration 
                  tx-sender 
                  (get inspiration-value journey) 
                  (get medium-tags journey))))
            
            ;; Ensure inspiration was granted successfully
            (unwrap! inspiration-result ERR-INSPIRATION-GRANT-FAILED)
            
            ;; Update milestone counter
            (var-set milestone-counter milestone-id)
            
            ;; Mint NFT milestone
            (try! (nft-mint? creative-milestone milestone-id tx-sender))
            
            ;; Update artist milestones
            (map-set artist-milestones
                { artist: tx-sender }
                { milestones: (append-milestone (default-to (list) (get milestones (map-get? artist-milestones { artist: tx-sender }))) milestone-id) })
            
            ;; Update journey artists
            (map-set art-journeys 
                { journey-id: journey-id }
                (merge journey { current-artists: (+ current-count u1) }))
            
            (ok milestone-id))))

(define-public (channel-inspiration (points uint))
    (let ((artist-info (unwrap! (map-get? artist-inspiration { artist: tx-sender }) (err u404)))
          (available-inspiration (- (get total-inspiration artist-info) (get spent-inspiration artist-info))))
        
        ;; Check if artist has enough inspiration
        (asserts! (>= available-inspiration points) ERR-INSUFFICIENT-INSPIRATION)
        
        ;; Update spent inspiration
        (map-set artist-inspiration
            { artist: tx-sender }
            { 
                total-inspiration: (get total-inspiration artist-info),
                spent-inspiration: (+ (get spent-inspiration artist-info) points),
                medium-harmonies: (get medium-harmonies artist-info)
            })
        
        (ok points)))

;; Helper Functions

(define-private (validate-quest-master)
    (ok (asserts! (is-eq tx-sender contract-caller) ERR-PERMISSION-DENIED)))

(define-private (has-not-embarked (artist principal) (journey-id uint))
    (is-none (index-of 
        (default-to (list) 
            (get artists (map-get? journey-artists { journey-id: journey-id })))
        artist)))

(define-private (append-milestone (milestones (list 100 uint)) (milestone-id uint))
    (unwrap! (as-max-len? (append milestones milestone-id) u100) milestones))

(define-private (calculate-medium-inspiration 
    (artist principal) 
    (base-inspiration uint)
    (journey-mediums (list 10 (string-ascii 20))))
    (let ((current-inspiration (default-to 
            { 
                total-inspiration: u0, 
                spent-inspiration: u0, 
                medium-harmonies: (list) 
            } 
            (map-get? artist-inspiration { artist: artist })))
          (medium-bonus (calculate-medium-bonus journey-mediums)))
        
        (map-set artist-inspiration
            { artist: artist }
            {
                total-inspiration: (+ 
                    (get total-inspiration current-inspiration) 
                    (* base-inspiration (+ u1 medium-bonus))),
                spent-inspiration: (get spent-inspiration current-inspiration),
                medium-harmonies: (append-harmony 
                    (get medium-harmonies current-inspiration) 
                    medium-bonus)
            })
        (ok base-inspiration)))

(define-private (calculate-medium-bonus (mediums (list 10 (string-ascii 20))))
    (fold 
        + 
        (map get-medium-boost mediums)
        u0))

(define-private (get-medium-boost (medium-tag (string-ascii 20)))
    (default-to u0 
        (get synergy-boost 
            (map-get? medium-synergies { medium-tag: medium-tag }))))

(define-private (append-harmony 
    (harmonies (list 10 uint)) 
    (boost uint))
    (unwrap! 
        (as-max-len? 
            (if (is-none (index-of harmonies boost))
                (append harmonies boost)
                harmonies) 
            u10) 
        harmonies))

;; Read-Only Functions

(define-read-only (get-artist-milestones (artist principal))
    (map-get? artist-milestones { artist: artist }))

(define-read-only (get-artist-inspiration (artist principal))
    (map-get? artist-inspiration { artist: artist }))

(define-read-only (get-journey-details (journey-id uint))
    (map-get? art-journeys { journey-id: journey-id }))

(define-read-only (get-medium-synergy (medium-tag (string-ascii 20)))
    (map-get? medium-synergies { medium-tag: medium-tag }))