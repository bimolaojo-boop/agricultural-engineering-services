;; Agricultural Engineering Services Platform
;; Farm infrastructure management for irrigation, drainage, structures, and project coordination

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-data (err u103))

(define-map irrigation-designs
  { design-id: uint }
  {
    farm-location: (string-utf8 100),
    system-type: (string-ascii 30),
    coverage-acres: uint,
    water-source: (string-utf8 50),
    estimated-cost: uint,
    engineer: principal,
    status: (string-ascii 20),
    design-date: uint
  }
)

(define-map drainage-plans
  { plan-id: uint }
  {
    farm-location: (string-utf8 100),
    drainage-type: (string-ascii 30),
    area-acres: uint,
    soil-type: (string-utf8 50),
    estimated-cost: uint,
    planner: principal,
    status: (string-ascii 20),
    plan-date: uint
  }
)

(define-map structure-projects
  { structure-id: uint }
  {
    farm-location: (string-utf8 100),
    structure-type: (string-ascii 50),
    specifications: (string-utf8 200),
    estimated-cost: uint,
    engineer: principal,
    status: (string-ascii 20),
    created-date: uint
  }
)

(define-map project-management
  { project-id: uint }
  {
    project-name: (string-utf8 150),
    client: principal,
    project-type: (string-ascii 30),
    budget: uint,
    start-date: uint,
    deadline: uint,
    manager: principal,
    status: (string-ascii 20)
  }
)

(define-data-var design-nonce uint u0)
(define-data-var plan-nonce uint u0)
(define-data-var structure-nonce uint u0)
(define-data-var project-nonce uint u0)

(define-read-only (get-irrigation-design (design-id uint))
  (map-get? irrigation-designs { design-id: design-id })
)

(define-read-only (get-drainage-plan (plan-id uint))
  (map-get? drainage-plans { plan-id: plan-id })
)

(define-read-only (get-structure-project (structure-id uint))
  (map-get? structure-projects { structure-id: structure-id })
)

(define-read-only (get-project (project-id uint))
  (map-get? project-management { project-id: project-id })
)

(define-public (create-irrigation-design
  (farm-location (string-utf8 100))
  (system-type (string-ascii 30))
  (coverage-acres uint)
  (water-source (string-utf8 50))
  (estimated-cost uint))
  (let
    ((design-id (+ (var-get design-nonce) u1)))
    (asserts! (> coverage-acres u0) err-invalid-data)
    (map-set irrigation-designs
      { design-id: design-id }
      {
        farm-location: farm-location,
        system-type: system-type,
        coverage-acres: coverage-acres,
        water-source: water-source,
        estimated-cost: estimated-cost,
        engineer: tx-sender,
        status: "draft",
        design-date: stacks-block-height
      }
    )
    (var-set design-nonce design-id)
    (ok design-id)
  )
)

(define-public (update-irrigation-status (design-id uint) (new-status (string-ascii 20)))
  (let
    ((design (unwrap! (get-irrigation-design design-id) err-not-found)))
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get engineer design))) err-unauthorized)
    (map-set irrigation-designs
      { design-id: design-id }
      (merge design { status: new-status })
    )
    (ok true)
  )
)

(define-public (create-drainage-plan
  (farm-location (string-utf8 100))
  (drainage-type (string-ascii 30))
  (area-acres uint)
  (soil-type (string-utf8 50))
  (estimated-cost uint))
  (let
    ((plan-id (+ (var-get plan-nonce) u1)))
    (asserts! (> area-acres u0) err-invalid-data)
    (map-set drainage-plans
      { plan-id: plan-id }
      {
        farm-location: farm-location,
        drainage-type: drainage-type,
        area-acres: area-acres,
        soil-type: soil-type,
        estimated-cost: estimated-cost,
        planner: tx-sender,
        status: "draft",
        plan-date: stacks-block-height
      }
    )
    (var-set plan-nonce plan-id)
    (ok plan-id)
  )
)

(define-public (update-drainage-status (plan-id uint) (new-status (string-ascii 20)))
  (let
    ((plan (unwrap! (get-drainage-plan plan-id) err-not-found)))
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get planner plan))) err-unauthorized)
    (map-set drainage-plans
      { plan-id: plan-id }
      (merge plan { status: new-status })
    )
    (ok true)
  )
)

(define-public (create-structure-project
  (farm-location (string-utf8 100))
  (structure-type (string-ascii 50))
  (specifications (string-utf8 200))
  (estimated-cost uint))
  (let
    ((structure-id (+ (var-get structure-nonce) u1)))
    (map-set structure-projects
      { structure-id: structure-id }
      {
        farm-location: farm-location,
        structure-type: structure-type,
        specifications: specifications,
        estimated-cost: estimated-cost,
        engineer: tx-sender,
        status: "planning",
        created-date: stacks-block-height
      }
    )
    (var-set structure-nonce structure-id)
    (ok structure-id)
  )
)

(define-public (update-structure-status (structure-id uint) (new-status (string-ascii 20)))
  (let
    ((structure (unwrap! (get-structure-project structure-id) err-not-found)))
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get engineer structure))) err-unauthorized)
    (map-set structure-projects
      { structure-id: structure-id }
      (merge structure { status: new-status })
    )
    (ok true)
  )
)

(define-public (initiate-project
  (project-name (string-utf8 150))
  (client principal)
  (project-type (string-ascii 30))
  (budget uint)
  (deadline uint))
  (let
    ((project-id (+ (var-get project-nonce) u1)))
    (asserts! (> budget u0) err-invalid-data)
    (map-set project-management
      { project-id: project-id }
      {
        project-name: project-name,
        client: client,
        project-type: project-type,
        budget: budget,
        start-date: stacks-block-height,
        deadline: deadline,
        manager: tx-sender,
        status: "active"
      }
    )
    (var-set project-nonce project-id)
    (ok project-id)
  )
)

(define-public (update-project-status (project-id uint) (new-status (string-ascii 20)))
  (let
    ((project (unwrap! (get-project project-id) err-not-found)))
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get manager project))) err-unauthorized)
    (map-set project-management
      { project-id: project-id }
      (merge project { status: new-status })
    )
    (ok true)
  )
)

