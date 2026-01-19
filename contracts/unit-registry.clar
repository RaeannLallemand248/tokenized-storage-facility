;; title: unit-registry
;; version: 1.0.0
;; summary: Tokenizes and manages storage units for rental
;; description: A smart contract for tokenizing storage units, managing rentals,
;; tracking unit specifications, handling facility partnerships, and coordinating access control.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-rented (err u103))
(define-constant err-not-available (err u104))
(define-constant err-invalid-rental (err u105))
(define-constant err-facility-not-found (err u106))
(define-constant err-unit-occupied (err u107))

;; Data Variables
(define-data-var unit-nonce uint u0)
(define-data-var facility-nonce uint u0)
(define-data-var rental-nonce uint u0)

;; Data Maps
(define-map storage-units
  { unit-id: uint }
  {
    facility-id: uint,
    unit-name: (string-utf8 200),
    size-sqft: uint,
    unit-type: (string-ascii 50),
    location: (string-utf8 300),
    features: (string-utf8 500),
    price-per-month: uint,
    is-available: bool,
    is-climate-controlled: bool,
    floor-level: uint,
    access-code: (optional (string-ascii 20))
  }
)

(define-map facilities
  { facility-id: uint }
  {
    owner: principal,
    facility-name: (string-utf8 200),
    address: (string-utf8 500),
    total-units: uint,
    available-units: uint,
    is-active: bool,
    created-at: uint
  }
)

(define-map rentals
  { rental-id: uint }
  {
    unit-id: uint,
    renter: principal,
    start-block: uint,
    end-block: uint,
    monthly-rate: uint,
    is-active: bool,
    access-granted: bool
  }
)

(define-map unit-rentals
  { unit-id: uint }
  { current-rental-id: (optional uint), rental-count: uint }
)

(define-map renter-history
  { renter: principal, unit-id: uint }
  { rental-ids: (list 50 uint) }
)

(define-map access-logs
  { unit-id: uint, renter: principal, access-time: uint }
  { access-type: (string-ascii 20), granted: bool }
)

(define-map facility-managers
  { facility-id: uint, manager: principal }
  { is-authorized: bool, added-at: uint }
)

;; Public Functions

;; Register a new storage facility
(define-public (register-facility (name (string-utf8 200))
                                  (address (string-utf8 500))
                                  (total-units uint))
  (let
    (
      (new-facility-id (+ (var-get facility-nonce) u1))
    )
    (map-set facilities
      { facility-id: new-facility-id }
      {
        owner: tx-sender,
        facility-name: name,
        address: address,
        total-units: total-units,
        available-units: total-units,
        is-active: true,
        created-at: stacks-block-height
      }
    )
    (var-set facility-nonce new-facility-id)
    (ok new-facility-id)
  )
)

;; Register a storage unit
(define-public (register-unit (facility-id uint)
                             (name (string-utf8 200))
                             (size uint)
                             (unit-type (string-ascii 50))
                             (location (string-utf8 300))
                             (features (string-utf8 500))
                             (price uint)
                             (climate-controlled bool)
                             (floor uint))
  (let
    (
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) err-facility-not-found))
      (new-unit-id (+ (var-get unit-nonce) u1))
    )
    (asserts! (is-eq (get owner facility) tx-sender) err-unauthorized)
    (asserts! (get is-active facility) err-not-available)
    (map-set storage-units
      { unit-id: new-unit-id }
      {
        facility-id: facility-id,
        unit-name: name,
        size-sqft: size,
        unit-type: unit-type,
        location: location,
        features: features,
        price-per-month: price,
        is-available: true,
        is-climate-controlled: climate-controlled,
        floor-level: floor,
        access-code: none
      }
    )
    (map-set unit-rentals
      { unit-id: new-unit-id }
      { current-rental-id: none, rental-count: u0 }
    )
    (var-set unit-nonce new-unit-id)
    (ok new-unit-id)
  )
)

;; Rent a storage unit
(define-public (rent-unit (unit-id uint) (duration-months uint))
  (let
    (
      (unit (unwrap! (map-get? storage-units { unit-id: unit-id }) err-not-found))
      (unit-rental (unwrap! (map-get? unit-rentals { unit-id: unit-id }) err-not-found))
      (new-rental-id (+ (var-get rental-nonce) u1))
      (blocks-per-month u4320) ;; Approximate blocks in 30 days
      (rental-blocks (* duration-months blocks-per-month))
    )
    (asserts! (get is-available unit) err-not-available)
    (asserts! (is-none (get current-rental-id unit-rental)) err-already-rented)
    
    ;; Create rental record
    (map-set rentals
      { rental-id: new-rental-id }
      {
        unit-id: unit-id,
        renter: tx-sender,
        start-block: stacks-block-height,
        end-block: (+ stacks-block-height rental-blocks),
        monthly-rate: (get price-per-month unit),
        is-active: true,
        access-granted: true
      }
    )
    
    ;; Update unit availability
    (map-set storage-units
      { unit-id: unit-id }
      (merge unit { is-available: false })
    )
    
    ;; Update unit rental tracking
    (map-set unit-rentals
      { unit-id: unit-id }
      {
        current-rental-id: (some new-rental-id),
        rental-count: (+ (get rental-count unit-rental) u1)
      }
    )
    
    (var-set rental-nonce new-rental-id)
    (ok new-rental-id)
  )
)

;; End a rental and return unit
(define-public (end-rental (rental-id uint))
  (let
    (
      (rental (unwrap! (map-get? rentals { rental-id: rental-id }) err-not-found))
      (unit (unwrap! (map-get? storage-units { unit-id: (get unit-id rental) }) err-not-found))
    )
    (asserts! (is-eq (get renter rental) tx-sender) err-unauthorized)
    (asserts! (get is-active rental) err-invalid-rental)
    
    ;; Deactivate rental
    (map-set rentals
      { rental-id: rental-id }
      (merge rental { is-active: false, access-granted: false })
    )
    
    ;; Make unit available again
    (map-set storage-units
      { unit-id: (get unit-id rental) }
      (merge unit { is-available: true, access-code: none })
    )
    
    ;; Clear current rental
    (map-set unit-rentals
      { unit-id: (get unit-id rental) }
      { current-rental-id: none, rental-count: (get rental-count 
        (unwrap! (map-get? unit-rentals { unit-id: (get unit-id rental) }) err-not-found)) }
    )
    
    (ok true)
  )
)

;; Update unit price
(define-public (update-unit-price (unit-id uint) (new-price uint))
  (let
    (
      (unit (unwrap! (map-get? storage-units { unit-id: unit-id }) err-not-found))
      (facility (unwrap! (map-get? facilities { facility-id: (get facility-id unit) }) err-facility-not-found))
    )
    (asserts! (is-eq (get owner facility) tx-sender) err-unauthorized)
    (map-set storage-units
      { unit-id: unit-id }
      (merge unit { price-per-month: new-price })
    )
    (ok true)
  )
)

;; Set unit access code
(define-public (set-access-code (unit-id uint) (code (string-ascii 20)))
  (let
    (
      (unit (unwrap! (map-get? storage-units { unit-id: unit-id }) err-not-found))
      (unit-rental (unwrap! (map-get? unit-rentals { unit-id: unit-id }) err-not-found))
    )
    ;; Only facility owner or current renter can set access code
    (asserts! 
      (or 
        (is-facility-owner unit-id tx-sender)
        (is-current-renter unit-id tx-sender)
      )
      err-unauthorized
    )
    (map-set storage-units
      { unit-id: unit-id }
      (merge unit { access-code: (some code) })
    )
    (ok true)
  )
)

;; Update facility status
(define-public (update-facility-status (facility-id uint) (active bool))
  (let
    (
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) err-facility-not-found))
    )
    (asserts! (is-eq (get owner facility) tx-sender) err-unauthorized)
    (map-set facilities
      { facility-id: facility-id }
      (merge facility { is-active: active })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get storage unit information
(define-read-only (get-unit-info (unit-id uint))
  (ok (map-get? storage-units { unit-id: unit-id }))
)

;; Get facility information
(define-read-only (get-facility-info (facility-id uint))
  (ok (map-get? facilities { facility-id: facility-id }))
)

;; Get rental information
(define-read-only (get-rental-info (rental-id uint))
  (ok (map-get? rentals { rental-id: rental-id }))
)

;; Get current rental for a unit
(define-read-only (get-current-rental (unit-id uint))
  (ok (map-get? unit-rentals { unit-id: unit-id }))
)

;; Check if unit is available
(define-read-only (is-unit-available (unit-id uint))
  (match (map-get? storage-units { unit-id: unit-id })
    unit (ok (get is-available unit))
    (err err-not-found)
  )
)

;; Get unit count
(define-read-only (get-unit-count)
  (ok (var-get unit-nonce))
)

;; Get facility count
(define-read-only (get-facility-count)
  (ok (var-get facility-nonce))
)

;; Get rental count
(define-read-only (get-rental-count)
  (ok (var-get rental-nonce))
)

;; Private Functions

;; Check if sender is facility owner for a unit
(define-private (is-facility-owner (unit-id uint) (sender principal))
  (match (map-get? storage-units { unit-id: unit-id })
    unit
      (match (map-get? facilities { facility-id: (get facility-id unit) })
        facility (is-eq (get owner facility) sender)
        false
      )
    false
  )
)

;; Check if sender is current renter of a unit
(define-private (is-current-renter (unit-id uint) (sender principal))
  (match (map-get? unit-rentals { unit-id: unit-id })
    unit-rental
      (match (get current-rental-id unit-rental)
        rental-id
          (match (map-get? rentals { rental-id: rental-id })
            rental (and (is-eq (get renter rental) sender) (get is-active rental))
            false
          )
        false
      )
    false
  )
)
