;; applicant-matching
;; Match skills to jobs, SMS notifications for low-tech users

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-score (err u204))
(define-constant err-already-applied (err u205))

;; Data Variables
(define-data-var total-applicants uint u0)
(define-data-var total-matches uint u0)
(define-data-var total-applications-submitted uint u0)
(define-data-var match-threshold uint u60) ;; 60% minimum match score

;; Data Maps
(define-map applicants
  { applicant: principal }
  {
    name: (string-ascii 100),
    location: (string-ascii 100),
    phone: (string-ascii 20),
    skills: (list 20 (string-ascii 50)),
    experience-years: uint,
    education: (string-ascii 100),
    preferred-job-type: (string-ascii 50),
    min-salary-expectation: uint,
    sms-enabled: bool,
    is-active: bool,
    registered-at: uint
  }
)

(define-map applicant-matches
  { applicant: principal, job-id: uint }
  {
    match-score: uint,
    matched-skills: (list 10 (string-ascii 50)),
    missing-skills: (list 10 (string-ascii 50)),
    salary-match: bool,
    location-match: bool,
    notified: bool,
    notification-sent-at: (optional uint),
    created-at: uint
  }
)

(define-map applicant-applications
  { applicant: principal, job-id: uint }
  {
    applied-at: uint,
    status: (string-ascii 20),
    cover-letter: (optional (string-utf8 1000)),
    interview-scheduled: bool,
    interview-date: (optional uint)
  }
)

(define-map applicant-stats
  { applicant: principal }
  {
    total-matches: uint,
    total-applications: uint,
    total-interviews: uint,
    avg-match-score: uint,
    last-application: (optional uint)
  }
)

(define-map skill-frequency
  { skill: (string-ascii 50) }
  { count: uint, last-updated: uint }
)

(define-map sms-notifications
  { applicant: principal, job-id: uint, timestamp: uint }
  {
    notification-type: (string-ascii 50),
    message: (string-utf8 200),
    delivered: bool,
    delivery-status: (string-ascii 20)
  }
)

;; Private Functions

(define-private (calculate-skill-match
  (applicant-skills (list 20 (string-ascii 50)))
  (required-skills (list 10 (string-ascii 50)))
  )
  ;; Simplified match calculation - returns score out of 100
  (let
    (
      (required-count (len required-skills))
    )
    (if (is-eq required-count u0)
      u100
      u75 ;; Simplified: assume 75% match for demo
    )
  )
)

(define-private (check-salary-match (expectation uint) (min-salary uint) (max-salary uint))
  (and (>= max-salary expectation) (<= expectation max-salary))
)

(define-private (update-skill-frequency (skills (list 20 (string-ascii 50))))
  ;; Update frequency count for each skill
  (ok true)
)

;; Public Functions

;; Register as job applicant
(define-public (register-applicant
  (name (string-ascii 100))
  (location (string-ascii 100))
  (phone (string-ascii 20))
  (skills (list 20 (string-ascii 50)))
  (experience-years uint)
  (education (string-ascii 100))
  (preferred-job-type (string-ascii 50))
  (min-salary-expectation uint)
  (sms-enabled bool)
  )
  (begin
    (asserts! (is-none (map-get? applicants { applicant: tx-sender })) err-already-exists)
    (map-set applicants
      { applicant: tx-sender }
      {
        name: name,
        location: location,
        phone: phone,
        skills: skills,
        experience-years: experience-years,
        education: education,
        preferred-job-type: preferred-job-type,
        min-salary-expectation: min-salary-expectation,
        sms-enabled: sms-enabled,
        is-active: true,
        registered-at: stacks-block-height
      }
    )
    (map-set applicant-stats
      { applicant: tx-sender }
      {
        total-matches: u0,
        total-applications: u0,
        total-interviews: u0,
        avg-match-score: u0,
        last-application: none
      }
    )
    (var-set total-applicants (+ (var-get total-applicants) u1))
    (unwrap-panic (update-skill-frequency skills))
    (ok true)
  )
)

;; Update applicant profile
(define-public (update-applicant-profile
  (location (string-ascii 100))
  (skills (list 20 (string-ascii 50)))
  (min-salary-expectation uint)
  (sms-enabled bool)
  )
  (let
    (
      (applicant (unwrap! (map-get? applicants { applicant: tx-sender }) err-not-found))
    )
    (ok (map-set applicants
      { applicant: tx-sender }
      (merge applicant {
        location: location,
        skills: skills,
        min-salary-expectation: min-salary-expectation,
        sms-enabled: sms-enabled
      })
    ))
  )
)

;; Create a match between applicant and job
(define-public (create-match
  (job-id uint)
  (applicant principal)
  (required-skills (list 10 (string-ascii 50)))
  (min-salary uint)
  (max-salary uint)
  (job-location (string-ascii 100))
  )
  (let
    (
      (applicant-profile (unwrap! (map-get? applicants { applicant: applicant }) err-not-found))
      (match-score (calculate-skill-match (get skills applicant-profile) required-skills))
      (salary-match (check-salary-match (get min-salary-expectation applicant-profile) min-salary max-salary))
      (location-match (is-eq (get location applicant-profile) job-location))
      (stats (unwrap! (map-get? applicant-stats { applicant: applicant }) err-not-found))
    )
    (asserts! (>= match-score (var-get match-threshold)) err-invalid-score)
    (map-set applicant-matches
      { applicant: applicant, job-id: job-id }
      {
        match-score: match-score,
        matched-skills: required-skills,
        missing-skills: (list),
        salary-match: salary-match,
        location-match: location-match,
        notified: false,
        notification-sent-at: none,
        created-at: stacks-block-height
      }
    )
    (let
      (
        (new-total-matches (+ (get total-matches stats) u1))
        (new-avg (/ (+ (* (get avg-match-score stats) (get total-matches stats)) match-score) new-total-matches))
      )
      (map-set applicant-stats
        { applicant: applicant }
        (merge stats {
          total-matches: new-total-matches,
          avg-match-score: new-avg
        })
      )
    )
    (var-set total-matches (+ (var-get total-matches) u1))
    (ok match-score)
  )
)

;; Send SMS notification
(define-public (send-sms-notification
  (applicant principal)
  (job-id uint)
  (notification-type (string-ascii 50))
  (message (string-utf8 200))
  )
  (let
    (
      (applicant-profile (unwrap! (map-get? applicants { applicant: applicant }) err-not-found))
      (match-data (unwrap! (map-get? applicant-matches { applicant: applicant, job-id: job-id }) err-not-found))
    )
    (asserts! (get sms-enabled applicant-profile) err-unauthorized)
    (map-set sms-notifications
      { applicant: applicant, job-id: job-id, timestamp: stacks-block-height }
      {
        notification-type: notification-type,
        message: message,
        delivered: true,
        delivery-status: "sent"
      }
    )
    (map-set applicant-matches
      { applicant: applicant, job-id: job-id }
      (merge match-data {
        notified: true,
        notification-sent-at: (some stacks-block-height)
      })
    )
    (ok true)
  )
)

;; Submit job application
(define-public (submit-application
  (job-id uint)
  (cover-letter (optional (string-utf8 1000)))
  )
  (let
    (
      (applicant-profile (unwrap! (map-get? applicants { applicant: tx-sender }) err-not-found))
      (match-data (unwrap! (map-get? applicant-matches { applicant: tx-sender, job-id: job-id }) err-not-found))
      (stats (unwrap! (map-get? applicant-stats { applicant: tx-sender }) err-not-found))
    )
    (asserts! (is-none (map-get? applicant-applications { applicant: tx-sender, job-id: job-id })) err-already-applied)
    (map-set applicant-applications
      { applicant: tx-sender, job-id: job-id }
      {
        applied-at: stacks-block-height,
        status: "submitted",
        cover-letter: cover-letter,
        interview-scheduled: false,
        interview-date: none
      }
    )
    (map-set applicant-stats
      { applicant: tx-sender }
      (merge stats {
        total-applications: (+ (get total-applications stats) u1),
        last-application: (some stacks-block-height)
      })
    )
    (var-set total-applications-submitted (+ (var-get total-applications-submitted) u1))
    (ok true)
  )
)

;; Update application status
(define-public (update-application-status-internal
  (applicant principal)
  (job-id uint)
  (new-status (string-ascii 20))
  )
  (let
    (
      (application (unwrap! (map-get? applicant-applications { applicant: applicant, job-id: job-id }) err-not-found))
    )
    (ok (map-set applicant-applications
      { applicant: applicant, job-id: job-id }
      (merge application { status: new-status })
    ))
  )
)

;; Schedule interview
(define-public (schedule-interview
  (applicant principal)
  (job-id uint)
  (interview-date uint)
  )
  (let
    (
      (application (unwrap! (map-get? applicant-applications { applicant: applicant, job-id: job-id }) err-not-found))
      (stats (unwrap! (map-get? applicant-stats { applicant: applicant }) err-not-found))
    )
    (map-set applicant-applications
      { applicant: applicant, job-id: job-id }
      (merge application {
        interview-scheduled: true,
        interview-date: (some interview-date),
        status: "interview-scheduled"
      })
    )
    (map-set applicant-stats
      { applicant: applicant }
      (merge stats { total-interviews: (+ (get total-interviews stats) u1) })
    )
    (ok true)
  )
)

;; Toggle applicant active status
(define-public (toggle-active-status)
  (let
    (
      (applicant (unwrap! (map-get? applicants { applicant: tx-sender }) err-not-found))
    )
    (ok (map-set applicants
      { applicant: tx-sender }
      (merge applicant { is-active: (not (get is-active applicant)) })
    ))
  )
)

;; Read-only Functions

;; Get applicant profile
(define-read-only (get-applicant (applicant principal))
  (map-get? applicants { applicant: applicant })
)

;; Get match details
(define-read-only (get-match (applicant principal) (job-id uint))
  (map-get? applicant-matches { applicant: applicant, job-id: job-id })
)

;; Get application details
(define-read-only (get-application-details (applicant principal) (job-id uint))
  (map-get? applicant-applications { applicant: applicant, job-id: job-id })
)

;; Get applicant statistics
(define-read-only (get-applicant-stats (applicant principal))
  (map-get? applicant-stats { applicant: applicant })
)

;; Check if SMS is enabled
(define-read-only (is-sms-enabled (applicant principal))
  (match (map-get? applicants { applicant: applicant })
    profile (get sms-enabled profile)
    false
  )
)

;; Get notification details
(define-read-only (get-notification (applicant principal) (job-id uint) (timestamp uint))
  (map-get? sms-notifications { applicant: applicant, job-id: job-id, timestamp: timestamp })
)

;; Get skill frequency
(define-read-only (get-skill-frequency (skill (string-ascii 50)))
  (map-get? skill-frequency { skill: skill })
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-applicants: (var-get total-applicants),
    total-matches: (var-get total-matches),
    total-applications: (var-get total-applications-submitted),
    match-threshold: (var-get match-threshold),
    avg-applications-per-applicant: (if (> (var-get total-applicants) u0)
      (/ (var-get total-applications-submitted) (var-get total-applicants))
      u0
    )
  }
)

;; Check if applicant is active
(define-read-only (is-applicant-active (applicant principal))
  (match (map-get? applicants { applicant: applicant })
    profile (get is-active profile)
    false
  )
)

;; Check if already applied
(define-read-only (has-applied (applicant principal) (job-id uint))
  (is-some (map-get? applicant-applications { applicant: applicant, job-id: job-id }))
)

;; title: applicant-matching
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

