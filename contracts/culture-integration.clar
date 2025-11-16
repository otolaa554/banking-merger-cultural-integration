;; Banking Merger Cultural Integration Smart Contract
;; Manages culture assessment, integration planning, employee engagement, and change management

(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ASSESSMENT-EXISTS (err u102))
(define-constant ERR-INVALID-SCORE (err u103))

(define-data-var merger-counter uint u0)
(define-data-var owner principal tx-sender)

(define-map merger-projects
  { merger-id: uint }
  { organization-a: (string-ascii 100),
    organization-b: (string-ascii 100),
    merger-date: uint,
    integration-status: (string-ascii 30),
    created-by: principal }
)

(define-map culture-assessments
  { merger-id: uint }
  { culture-alignment-score: uint,
    value-compatibility: uint,
    risk-level: uint,
    assessment-notes: (string-ascii 200),
    assessed-by: principal }
)

(define-map engagement-metrics
  { merger-id: uint }
  { employee-satisfaction: uint,
    retention-rate: uint,
    participation-score: uint,
    communication-effectiveness: uint }
)

(define-map integration-plans
  { merger-id: uint }
  { phase-count: uint,
    current-phase: uint,
    timeline-months: uint,
    plan-description: (string-ascii 200),
    plan-creator: principal }
)

(define-public (initiate-merger (org-a (string-ascii 100))
                                (org-b (string-ascii 100))
                                (merger-date uint))
  (let ((merge-id (var-get merger-counter)))
    (map-insert merger-projects
      { merger-id: merge-id }
      { organization-a: org-a,
        organization-b: org-b,
        merger-date: merger-date,
        integration-status: "planning",
        created-by: tx-sender })
    (var-set merger-counter (+ merge-id u1))
    (ok merge-id)))

(define-public (submit-culture-assessment (merger-id uint)
                                          (alignment-score uint)
                                          (value-compat uint)
                                          (risk uint)
                                          (notes (string-ascii 200)))
  (let ((merger (map-get? merger-projects { merger-id: merger-id })))
    (if (is-some merger)
      (if (and (<= alignment-score u100) (<= value-compat u100))
        (begin
          (map-insert culture-assessments
            { merger-id: merger-id }
            { culture-alignment-score: alignment-score,
              value-compatibility: value-compat,
              risk-level: risk,
              assessment-notes: notes,
              assessed-by: tx-sender })
          (ok true))
        ERR-INVALID-SCORE)
      ERR-NOT-FOUND)))

(define-public (record-engagement (merger-id uint)
                                  (satisfaction uint)
                                  (retention uint)
                                  (participation uint)
                                  (communication uint))
  (let ((merger (map-get? merger-projects { merger-id: merger-id })))
    (if (is-some merger)
      (if (and (<= satisfaction u100) (<= retention u100) (<= participation u100) (<= communication u100))
        (begin
          (map-insert engagement-metrics
            { merger-id: merger-id }
            { employee-satisfaction: satisfaction,
              retention-rate: retention,
              participation-score: participation,
              communication-effectiveness: communication })
          (ok true))
        ERR-INVALID-SCORE)
      ERR-NOT-FOUND)))

(define-public (create-integration-plan (merger-id uint)
                                        (phases uint)
                                        (months uint)
                                        (description (string-ascii 200)))
  (let ((merger (map-get? merger-projects { merger-id: merger-id })))
    (if (is-some merger)
      (begin
        (map-insert integration-plans
          { merger-id: merger-id }
          { phase-count: phases,
            current-phase: u1,
            timeline-months: months,
            plan-description: description,
            plan-creator: tx-sender })
        (ok true))
      ERR-NOT-FOUND)))

(define-read-only (get-merger (merger-id uint))
  (map-get? merger-projects { merger-id: merger-id }))

(define-read-only (get-culture-assessment (merger-id uint))
  (map-get? culture-assessments { merger-id: merger-id }))

(define-read-only (get-engagement-metrics (merger-id uint))
  (map-get? engagement-metrics { merger-id: merger-id }))

(define-read-only (get-integration-plan (merger-id uint))
  (map-get? integration-plans { merger-id: merger-id }))

(define-read-only (get-merger-count)
  (var-get merger-counter))

