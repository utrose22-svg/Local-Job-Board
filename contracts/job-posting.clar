;; job-posting
;; Post jobs with requirements, location, and salary ranges

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-closed (err u103))
(define-constant err-invalid-salary (err u104))
(define-constant err-invalid-deadline (err u105))

;; Data Variables
(define-data-var job-nonce uint u0)
(define-data-var total-jobs uint u0)
(define-data-var total-active-jobs uint u0)
(define-data-var total-applications uint u0)

;; Data Maps
(define-map jobs
  { job-id: uint }
  {
    employer: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    location: (string-ascii 100),
    job-type: (string-ascii 50),
    min-salary: uint,
    max-salary: uint,
    currency: (string-ascii 10),
    required-skills: (list 10 (string-ascii 50)),
    preferred-skills: (list 10 (string-ascii 50)),
    experience-years: uint,
    status: (string-ascii 20),
    created-at: uint,
    deadline: uint,
    is-active: bool
  }
)

(define-map job-metrics
  { job-id: uint }
  {
    total-views: uint,
    total-applications: uint,
    total-matches: uint,
    avg-match-score: uint,
    last-application: (optional uint)
  }
)

(define-map employer-jobs
  { employer: principal, job-id: uint }
  { posted-at: uint }
)

(define-map location-jobs
  { location: (string-ascii 100), job-id: uint }
  { is-active: bool }
)

(define-map job-applications
  { job-id: uint, applicant: principal }
  {
    applied-at: uint,
    status: (string-ascii 20),
    match-score: uint,
    cover-letter: (optional (string-utf8 1000))
  }
)

(define-map employer-stats
  { employer: principal }
  {
    total-jobs-posted: uint,
    active-jobs: uint,
    total-applications-received: uint,
    avg-time-to-fill: uint,
    last-posted: (optional uint)
  }
)

;; Private Functions

(define-private (is-job-employer (job-id uint) (user principal))
  (match (map-get? jobs { job-id: job-id })
    job (is-eq (get employer job) user)
    false
  )
)

(define-private (update-employer-stats (employer principal) (increment-active bool))
  (let
    (
      (stats (default-to
        { total-jobs-posted: u0, active-jobs: u0, total-applications-received: u0,
          avg-time-to-fill: u0, last-posted: none }
        (map-get? employer-stats { employer: employer })
      ))
    )
    (map-set employer-stats
      { employer: employer }
      {
        total-jobs-posted: (+ (get total-jobs-posted stats) u1),
        active-jobs: (if increment-active
          (+ (get active-jobs stats) u1)
          (get active-jobs stats)
        ),
        total-applications-received: (get total-applications-received stats),
        avg-time-to-fill: (get avg-time-to-fill stats),
        last-posted: (some stacks-block-height)
      }
    )
    (ok true)
  )
)

;; Public Functions

;; Create a new job posting
(define-public (create-job
  (title (string-ascii 100))
  (description (string-utf8 500))
  (location (string-ascii 100))
  (job-type (string-ascii 50))
  (min-salary uint)
  (max-salary uint)
  (currency (string-ascii 10))
  (required-skills (list 10 (string-ascii 50)))
  (preferred-skills (list 10 (string-ascii 50)))
  (experience-years uint)
  (deadline uint)
  )
  (let
    (
      (job-id (+ (var-get job-nonce) u1))
    )
    (asserts! (> max-salary min-salary) err-invalid-salary)
    (asserts! (> deadline stacks-block-height) err-invalid-deadline)
    (var-set job-nonce job-id)
    (var-set total-jobs (+ (var-get total-jobs) u1))
    (var-set total-active-jobs (+ (var-get total-active-jobs) u1))
    (map-set jobs
      { job-id: job-id }
      {
        employer: tx-sender,
        title: title,
        description: description,
        location: location,
        job-type: job-type,
        min-salary: min-salary,
        max-salary: max-salary,
        currency: currency,
        required-skills: required-skills,
        preferred-skills: preferred-skills,
        experience-years: experience-years,
        status: "open",
        created-at: stacks-block-height,
        deadline: deadline,
        is-active: true
      }
    )
    (map-set job-metrics
      { job-id: job-id }
      {
        total-views: u0,
        total-applications: u0,
        total-matches: u0,
        avg-match-score: u0,
        last-application: none
      }
    )
    (map-set employer-jobs
      { employer: tx-sender, job-id: job-id }
      { posted-at: stacks-block-height }
    )
    (map-set location-jobs
      { location: location, job-id: job-id }
      { is-active: true }
    )
    (unwrap-panic (update-employer-stats tx-sender true))
    (ok job-id)
  )
)

;; Update job status
(define-public (update-job-status (job-id uint) (new-status (string-ascii 20)))
  (let
    (
      (job (unwrap! (map-get? jobs { job-id: job-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get employer job)) err-unauthorized)
    (ok (map-set jobs
      { job-id: job-id }
      (merge job { status: new-status })
    ))
  )
)

;; Close a job posting
(define-public (close-job (job-id uint))
  (let
    (
      (job (unwrap! (map-get? jobs { job-id: job-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get employer job)) err-unauthorized)
    (asserts! (get is-active job) err-already-closed)
    (map-set jobs
      { job-id: job-id }
      (merge job { is-active: false, status: "closed" })
    )
    (map-set location-jobs
      { location: (get location job), job-id: job-id }
      { is-active: false }
    )
    (var-set total-active-jobs (- (var-get total-active-jobs) u1))
    (ok true)
  )
)

;; Reopen a closed job
(define-public (reopen-job (job-id uint) (new-deadline uint))
  (let
    (
      (job (unwrap! (map-get? jobs { job-id: job-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get employer job)) err-unauthorized)
    (asserts! (not (get is-active job)) err-unauthorized)
    (asserts! (> new-deadline stacks-block-height) err-invalid-deadline)
    (map-set jobs
      { job-id: job-id }
      (merge job { is-active: true, status: "open", deadline: new-deadline })
    )
    (map-set location-jobs
      { location: (get location job), job-id: job-id }
      { is-active: true }
    )
    (var-set total-active-jobs (+ (var-get total-active-jobs) u1))
    (ok true)
  )
)

;; Record a job view
(define-public (record-view (job-id uint))
  (let
    (
      (job (unwrap! (map-get? jobs { job-id: job-id }) err-not-found))
      (metrics (unwrap! (map-get? job-metrics { job-id: job-id }) err-not-found))
    )
    (ok (map-set job-metrics
      { job-id: job-id }
      (merge metrics { total-views: (+ (get total-views metrics) u1) })
    ))
  )
)

;; Record a job application
(define-public (record-application
  (job-id uint)
  (match-score uint)
  (cover-letter (optional (string-utf8 1000)))
  )
  (let
    (
      (job (unwrap! (map-get? jobs { job-id: job-id }) err-not-found))
      (metrics (unwrap! (map-get? job-metrics { job-id: job-id }) err-not-found))
      (new-total-apps (+ (get total-applications metrics) u1))
      (new-avg-score (/ (+ (* (get avg-match-score metrics) (get total-applications metrics)) match-score) new-total-apps))
    )
    (asserts! (get is-active job) err-already-closed)
    (map-set job-applications
      { job-id: job-id, applicant: tx-sender }
      {
        applied-at: stacks-block-height,
        status: "pending",
        match-score: match-score,
        cover-letter: cover-letter
      }
    )
    (map-set job-metrics
      { job-id: job-id }
      (merge metrics {
        total-applications: new-total-apps,
        avg-match-score: new-avg-score,
        last-application: (some stacks-block-height)
      })
    )
    (var-set total-applications (+ (var-get total-applications) u1))
    (ok true)
  )
)

;; Update application status
(define-public (update-application-status
  (job-id uint)
  (applicant principal)
  (new-status (string-ascii 20))
  )
  (let
    (
      (job (unwrap! (map-get? jobs { job-id: job-id }) err-not-found))
      (application (unwrap! (map-get? job-applications { job-id: job-id, applicant: applicant }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get employer job)) err-unauthorized)
    (ok (map-set job-applications
      { job-id: job-id, applicant: applicant }
      (merge application { status: new-status })
    ))
  )
)

;; Read-only Functions

;; Get job details
(define-read-only (get-job (job-id uint))
  (map-get? jobs { job-id: job-id })
)

;; Get job metrics
(define-read-only (get-job-metrics (job-id uint))
  (map-get? job-metrics { job-id: job-id })
)

;; Get application details
(define-read-only (get-application (job-id uint) (applicant principal))
  (map-get? job-applications { job-id: job-id, applicant: applicant })
)

;; Check if user is employer of job
(define-read-only (is-employer (job-id uint) (user principal))
  (is-job-employer job-id user)
)

;; Get employer statistics
(define-read-only (get-employer-stats (employer principal))
  (map-get? employer-stats { employer: employer })
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-jobs: (var-get total-jobs),
    total-active-jobs: (var-get total-active-jobs),
    total-applications: (var-get total-applications),
    avg-applications-per-job: (if (> (var-get total-jobs) u0)
      (/ (var-get total-applications) (var-get total-jobs))
      u0
    )
  }
)

;; Check if job is active
(define-read-only (is-job-active (job-id uint))
  (match (map-get? jobs { job-id: job-id })
    job (get is-active job)
    false
  )
)

;; Check if location has active jobs
(define-read-only (has-active-jobs-in-location (location (string-ascii 100)) (job-id uint))
  (default-to false
    (get is-active (map-get? location-jobs { location: location, job-id: job-id }))
  )
)

;; title: job-posting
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

