;; Car Dealership Registry - Vehicle Registry Contract
;; A transparent system for tracking used vehicle histories and dealership service records

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-mileage (err u105))
(define-constant err-not-verified (err u106))
(define-constant err-invalid-price (err u107))
(define-constant err-already-verified (err u108))
(define-constant err-invalid-year (err u109))

;; Data Variables
(define-data-var vehicle-counter uint u0)
(define-data-var service-counter uint u0)
(define-data-var transfer-counter uint u0)
(define-data-var dealership-counter uint u0)

;; Data Maps

;; Dealership registry
(define-map dealerships
  principal
  {
    name: (string-ascii 100),
    license-number: (string-ascii 50),
    verified: bool,
    registered-at: uint,
    total-vehicles: uint,
    total-services: uint,
    location: (string-ascii 100)
  }
)

;; Vehicle records
(define-map vehicles
  uint
  {
    vin: (string-ascii 17),
    make: (string-ascii 50),
    model: (string-ascii 50),
    year: uint,
    current-mileage: uint,
    current-owner: principal,
    dealership: principal,
    status: (string-ascii 20),
    registered-at: uint,
    last-updated: uint,
    price: uint
  }
)

;; VIN to vehicle ID mapping
(define-map vin-to-vehicle-id
  (string-ascii 17)
  uint
)

;; Service records
(define-map service-records
  uint
  {
    vehicle-id: uint,
    dealership: principal,
    service-type: (string-ascii 50),
    description: (string-ascii 500),
    cost: uint,
    mileage-at-service: uint,
    performed-at: uint,
    technician: (string-ascii 100)
  }
)

;; Vehicle service history tracking
(define-map vehicle-service-history
  { vehicle-id: uint, service-index: uint }
  uint
)

;; Ownership transfer records
(define-map ownership-transfers
  uint
  {
    vehicle-id: uint,
    from-owner: principal,
    to-owner: principal,
    dealership: principal,
    transfer-price: uint,
    mileage-at-transfer: uint,
    transferred-at: uint
  }
)

;; Vehicle transfer history tracking
(define-map vehicle-transfer-history
  { vehicle-id: uint, transfer-index: uint }
  uint
)

;; Mileage update records
(define-map mileage-updates
  { vehicle-id: uint, update-index: uint }
  {
    previous-mileage: uint,
    new-mileage: uint,
    updated-by: principal,
    updated-at: uint
  }
)

;; Vehicle stats
(define-map vehicle-stats
  uint
  {
    total-services: uint,
    total-transfers: uint,
    total-mileage-updates: uint
  }
)

;; Read-only functions

(define-read-only (get-vehicle (vehicle-id uint))
  (map-get? vehicles vehicle-id)
)

(define-read-only (get-vehicle-by-vin (vin (string-ascii 17)))
  (match (map-get? vin-to-vehicle-id vin)
    vehicle-id (map-get? vehicles vehicle-id)
    none
  )
)

(define-read-only (get-dealership (dealership principal))
  (map-get? dealerships dealership)
)

(define-read-only (is-dealership-verified (dealership principal))
  (match (map-get? dealerships dealership)
    dealer-info (get verified dealer-info)
    false
  )
)

(define-read-only (get-service-record (service-id uint))
  (map-get? service-records service-id)
)

(define-read-only (get-vehicle-service-record (vehicle-id uint) (service-index uint))
  (match (map-get? vehicle-service-history { vehicle-id: vehicle-id, service-index: service-index })
    service-id (map-get? service-records service-id)
    none
  )
)

(define-read-only (get-transfer-record (transfer-id uint))
  (map-get? ownership-transfers transfer-id)
)

(define-read-only (get-vehicle-transfer-record (vehicle-id uint) (transfer-index uint))
  (match (map-get? vehicle-transfer-history { vehicle-id: vehicle-id, transfer-index: transfer-index })
    transfer-id (map-get? ownership-transfers transfer-id)
    none
  )
)

(define-read-only (get-mileage-update (vehicle-id uint) (update-index uint))
  (map-get? mileage-updates { vehicle-id: vehicle-id, update-index: update-index })
)

(define-read-only (get-vehicle-stats (vehicle-id uint))
  (map-get? vehicle-stats vehicle-id)
)

(define-read-only (get-vehicle-counter)
  (var-get vehicle-counter)
)

(define-read-only (get-service-counter)
  (var-get service-counter)
)

(define-read-only (get-transfer-counter)
  (var-get transfer-counter)
)

(define-read-only (get-dealership-counter)
  (var-get dealership-counter)
)

;; Public functions

;; Register a new dealership
(define-public (register-dealership (name (string-ascii 100)) (license-number (string-ascii 50)) (location (string-ascii 100)))
  (let
    (
      (dealership-info {
        name: name,
        license-number: license-number,
        verified: false,
        registered-at: stacks-block-height,
        total-vehicles: u0,
        total-services: u0,
        location: location
      })
    )
    (asserts! (is-none (map-get? dealerships tx-sender)) err-already-exists)
    (map-set dealerships tx-sender dealership-info)
    (var-set dealership-counter (+ (var-get dealership-counter) u1))
    (ok true)
  )
)

;; Verify a dealership (owner only)
(define-public (verify-dealership (dealership principal))
  (let
    (
      (dealership-info (unwrap! (map-get? dealerships dealership) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get verified dealership-info)) err-already-verified)
    (map-set dealerships dealership (merge dealership-info { verified: true }))
    (ok true)
  )
)

;; Register a new vehicle
(define-public (register-vehicle 
  (vin (string-ascii 17))
  (make (string-ascii 50))
  (model (string-ascii 50))
  (year uint)
  (mileage uint)
  (owner principal)
  (price uint)
)
  (let
    (
      (vehicle-id (+ (var-get vehicle-counter) u1))
      (dealership-info (unwrap! (map-get? dealerships tx-sender) err-not-found))
      (vehicle-info {
        vin: vin,
        make: make,
        model: model,
        year: year,
        current-mileage: mileage,
        current-owner: owner,
        dealership: tx-sender,
        status: "available",
        registered-at: stacks-block-height,
        last-updated: stacks-block-height,
        price: price
      })
    )
    (asserts! (get verified dealership-info) err-not-verified)
    (asserts! (is-none (map-get? vin-to-vehicle-id vin)) err-already-exists)
    (asserts! (> year u1900) err-invalid-year)
    (asserts! (> price u0) err-invalid-price)
    
    (map-set vehicles vehicle-id vehicle-info)
    (map-set vin-to-vehicle-id vin vehicle-id)
    (map-set vehicle-stats vehicle-id { total-services: u0, total-transfers: u0, total-mileage-updates: u0 })
    (map-set dealerships tx-sender (merge dealership-info { total-vehicles: (+ (get total-vehicles dealership-info) u1) }))
    (var-set vehicle-counter vehicle-id)
    (ok vehicle-id)
  )
)

;; Add service record
(define-public (add-service-record
  (vehicle-id uint)
  (service-type (string-ascii 50))
  (description (string-ascii 500))
  (cost uint)
  (technician (string-ascii 100))
)
  (let
    (
      (service-id (+ (var-get service-counter) u1))
      (vehicle-info (unwrap! (map-get? vehicles vehicle-id) err-not-found))
      (dealership-info (unwrap! (map-get? dealerships tx-sender) err-not-found))
      (stats (unwrap! (map-get? vehicle-stats vehicle-id) err-not-found))
      (service-info {
        vehicle-id: vehicle-id,
        dealership: tx-sender,
        service-type: service-type,
        description: description,
        cost: cost,
        mileage-at-service: (get current-mileage vehicle-info),
        performed-at: stacks-block-height,
        technician: technician
      })
    )
    (asserts! (get verified dealership-info) err-not-verified)
    
    (map-set service-records service-id service-info)
    (map-set vehicle-service-history 
      { vehicle-id: vehicle-id, service-index: (get total-services stats) }
      service-id
    )
    (map-set vehicle-stats vehicle-id (merge stats { total-services: (+ (get total-services stats) u1) }))
    (map-set dealerships tx-sender (merge dealership-info { total-services: (+ (get total-services dealership-info) u1) }))
    (map-set vehicles vehicle-id (merge vehicle-info { last-updated: stacks-block-height }))
    (var-set service-counter service-id)
    (ok service-id)
  )
)

;; Transfer vehicle ownership
(define-public (transfer-ownership
  (vehicle-id uint)
  (new-owner principal)
  (transfer-price uint)
)
  (let
    (
      (transfer-id (+ (var-get transfer-counter) u1))
      (vehicle-info (unwrap! (map-get? vehicles vehicle-id) err-not-found))
      (dealership-info (unwrap! (map-get? dealerships tx-sender) err-not-found))
      (stats (unwrap! (map-get? vehicle-stats vehicle-id) err-not-found))
      (transfer-info {
        vehicle-id: vehicle-id,
        from-owner: (get current-owner vehicle-info),
        to-owner: new-owner,
        dealership: tx-sender,
        transfer-price: transfer-price,
        mileage-at-transfer: (get current-mileage vehicle-info),
        transferred-at: stacks-block-height
      })
    )
    (asserts! (get verified dealership-info) err-not-verified)
    (asserts! (is-eq (get dealership vehicle-info) tx-sender) err-unauthorized)
    
    (map-set ownership-transfers transfer-id transfer-info)
    (map-set vehicle-transfer-history
      { vehicle-id: vehicle-id, transfer-index: (get total-transfers stats) }
      transfer-id
    )
    (map-set vehicle-stats vehicle-id (merge stats { total-transfers: (+ (get total-transfers stats) u1) }))
    (map-set vehicles vehicle-id (merge vehicle-info { 
      current-owner: new-owner,
      status: "sold",
      last-updated: stacks-block-height,
      price: transfer-price
    }))
    (var-set transfer-counter transfer-id)
    (ok transfer-id)
  )
)

;; Update vehicle mileage
(define-public (update-mileage (vehicle-id uint) (new-mileage uint))
  (let
    (
      (vehicle-info (unwrap! (map-get? vehicles vehicle-id) err-not-found))
      (dealership-info (unwrap! (map-get? dealerships tx-sender) err-not-found))
      (stats (unwrap! (map-get? vehicle-stats vehicle-id) err-not-found))
      (current-mileage (get current-mileage vehicle-info))
    )
    (asserts! (get verified dealership-info) err-not-verified)
    (asserts! (is-eq (get dealership vehicle-info) tx-sender) err-unauthorized)
    (asserts! (>= new-mileage current-mileage) err-invalid-mileage)
    
    (map-set mileage-updates
      { vehicle-id: vehicle-id, update-index: (get total-mileage-updates stats) }
      {
        previous-mileage: current-mileage,
        new-mileage: new-mileage,
        updated-by: tx-sender,
        updated-at: stacks-block-height
      }
    )
    (map-set vehicle-stats vehicle-id (merge stats { total-mileage-updates: (+ (get total-mileage-updates stats) u1) }))
    (map-set vehicles vehicle-id (merge vehicle-info { 
      current-mileage: new-mileage,
      last-updated: stacks-block-height
    }))
    (ok true)
  )
)

;; Update vehicle status
(define-public (update-vehicle-status (vehicle-id uint) (new-status (string-ascii 20)))
  (let
    (
      (vehicle-info (unwrap! (map-get? vehicles vehicle-id) err-not-found))
      (dealership-info (unwrap! (map-get? dealerships tx-sender) err-not-found))
    )
    (asserts! (get verified dealership-info) err-not-verified)
    (asserts! (is-eq (get dealership vehicle-info) tx-sender) err-unauthorized)
    
    (map-set vehicles vehicle-id (merge vehicle-info { 
      status: new-status,
      last-updated: stacks-block-height
    }))
    (ok true)
  )
)

;; Update vehicle price
(define-public (update-vehicle-price (vehicle-id uint) (new-price uint))
  (let
    (
      (vehicle-info (unwrap! (map-get? vehicles vehicle-id) err-not-found))
      (dealership-info (unwrap! (map-get? dealerships tx-sender) err-not-found))
    )
    (asserts! (get verified dealership-info) err-not-verified)
    (asserts! (is-eq (get dealership vehicle-info) tx-sender) err-unauthorized)
    (asserts! (> new-price u0) err-invalid-price)
    
    (map-set vehicles vehicle-id (merge vehicle-info { 
      price: new-price,
      last-updated: stacks-block-height
    }))
    (ok true)
  )
)

;; Unverify a dealership (owner only)
(define-public (unverify-dealership (dealership principal))
  (let
    (
      (dealership-info (unwrap! (map-get? dealerships dealership) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get verified dealership-info) err-not-verified)
    (map-set dealerships dealership (merge dealership-info { verified: false }))
    (ok true)
  )
)

;; title: vehicle-registry
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

