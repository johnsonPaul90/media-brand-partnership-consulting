
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-input (err u101))
(define-constant err-brand-exists (err u102))
(define-constant err-brand-not-found (err u103))
(define-constant err-partnership-not-found (err u104))

(define-map brands
  { brand-id: (string-ascii 64) }
  { name: (string-ascii 128), category: (string-ascii 32), reach: uint, verified: bool }
)

(define-map partnerships
  { id: uint }
  { brand-a: (string-ascii 64), brand-b: (string-ascii 64), deal-value: uint, status: (string-ascii 16) }
)

(define-data-var partnership-counter uint u0)
(define-data-var total-partnerships uint u0)

(define-public (register-brand (brand-id (string-ascii 64)) (name (string-ascii 128)) (category (string-ascii 32)) (reach uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len brand-id) u0) err-invalid-input)
    (map-set brands
      { brand-id: brand-id }
      { name: name, category: category, reach: reach, verified: false }
    )
    (ok brand-id)
  )
)

(define-public (verify-brand (brand-id (string-ascii 64)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? brands { brand-id: brand-id })
      brand (begin
        (map-set brands
          { brand-id: brand-id }
          { name: (get name brand), category: (get category brand), reach: (get reach brand), verified: true }
        )
        (ok true)
      )
      err-brand-not-found
    )
  )
)

(define-public (create-partnership (brand-a (string-ascii 64)) (brand-b (string-ascii 64)) (deal-value uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> deal-value u0) err-invalid-input)
    (match (map-get? brands { brand-id: brand-a })
      brand-a-data (match (map-get? brands { brand-id: brand-b })
        brand-b-data (begin
          (let ((p-id (var-get partnership-counter)))
            (map-set partnerships
              { id: p-id }
              { brand-a: brand-a, brand-b: brand-b, deal-value: deal-value, status: "active" }
            )
            (var-set partnership-counter (+ p-id u1))
            (var-set total-partnerships (+ (var-get total-partnerships) u1))
            (ok p-id)
          )
        )
        err-brand-not-found
      )
      err-brand-not-found
    )
  )
)

(define-public (update-partnership-status (id uint) (new-status (string-ascii 16)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? partnerships { id: id })
      partnership (begin
        (map-set partnerships
          { id: id }
          { brand-a: (get brand-a partnership), brand-b: (get brand-b partnership), deal-value: (get deal-value partnership), status: new-status }
        )
        (ok true)
      )
      err-partnership-not-found
    )
  )
)

(define-read-only (get-brand (brand-id (string-ascii 64)))
  (match (map-get? brands { brand-id: brand-id })
    brand (ok brand)
    (err err-brand-not-found)
  )
)

(define-read-only (get-partnership (id uint))
  (match (map-get? partnerships { id: id })
    partnership (ok partnership)
    (err err-partnership-not-found)
  )
)

(define-read-only (get-total-partnerships)
  (ok (var-get total-partnerships))
)

