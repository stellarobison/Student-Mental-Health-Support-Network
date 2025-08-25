;; Appointment Scheduling Contract
;; Handles student appointment booking and management

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-APPOINTMENT-EXISTS (err u201))
(define-constant ERR-APPOINTMENT-NOT-FOUND (err u202))
(define-constant ERR-COUNSELOR-UNAVAILABLE (err u203))
(define-constant ERR-INVALID-TIME (err u204))
(define-constant ERR-APPOINTMENT-PAST (err u205))

;; Appointment status constants
(define-constant STATUS-SCHEDULED u1)
(define-constant STATUS-CONFIRMED u2)
(define-constant STATUS-COMPLETED u3)
(define-constant STATUS-CANCELLED u4)
(define-constant STATUS-NO-SHOW u5)

;; Data structures
(define-map appointments
  { appointment-id: uint }
  {
    student-id: principal,
    counselor-id: principal,
    scheduled-date: uint,
    scheduled-time: uint,
    duration: uint,
    status: uint,
    notes: (string-ascii 500),
    created-at: uint,
    updated-at: uint
  }
)

(define-map student-appointments
  { student-id: principal, appointment-id: uint }
  { is-active: bool }
)

(define-map counselor-appointments
  { counselor-id: principal, appointment-id: uint }
  { is-active: bool }
)

(define-data-var next-appointment-id uint u1)
(define-data-var contract-owner principal tx-sender)

;; Helper functions
(define-private (is-authorized-student (student-id principal))
  (is-eq tx-sender student-id)
)

(define-private (is-authorized-counselor (counselor-id principal))
  (is-eq tx-sender counselor-id)
)

(define-private (is-valid-status (status uint))
  (and (>= status u1) (<= status u5))
)

(define-private (is-future-appointment (date uint) (time uint))
  (or
    (> date block-height)
    (and (is-eq date block-height) (> time u1200))
  )
)

;; Public functions

;; Book a new appointment
(define-public (book-appointment
  (counselor-id principal)
  (scheduled-date uint)
  (scheduled-time uint)
  (duration uint)
  (notes (string-ascii 500))
)
  (let ((appointment-id (var-get next-appointment-id)))
    (asserts! (is-future-appointment scheduled-date scheduled-time) ERR-APPOINTMENT-PAST)
    (asserts! (> duration u0) ERR-INVALID-TIME)
    (asserts! (<= duration u240) ERR-INVALID-TIME)

    ;; Check if counselor is available (simplified check)
    (asserts! (is-none (get-conflicting-appointment counselor-id scheduled-date scheduled-time duration)) ERR-COUNSELOR-UNAVAILABLE)

    (map-set appointments
      { appointment-id: appointment-id }
      {
        student-id: tx-sender,
        counselor-id: counselor-id,
        scheduled-date: scheduled-date,
        scheduled-time: scheduled-time,
        duration: duration,
        status: STATUS-SCHEDULED,
        notes: notes,
        created-at: block-height,
        updated-at: block-height
      }
    )

    (map-set student-appointments
      { student-id: tx-sender, appointment-id: appointment-id }
      { is-active: true }
    )

    (map-set counselor-appointments
      { counselor-id: counselor-id, appointment-id: appointment-id }
      { is-active: true }
    )

    (var-set next-appointment-id (+ appointment-id u1))
    (ok appointment-id)
  )
)

;; Update appointment status
(define-public (update-appointment-status
  (appointment-id uint)
  (new-status uint)
)
  (let ((appointment (unwrap! (map-get? appointments { appointment-id: appointment-id }) ERR-APPOINTMENT-NOT-FOUND)))
    (asserts! (is-valid-status new-status) ERR-INVALID-TIME)
    (asserts!
      (or
        (is-authorized-student (get student-id appointment))
        (is-authorized-counselor (get counselor-id appointment))
        (is-eq tx-sender (var-get contract-owner))
      )
      ERR-NOT-AUTHORIZED
    )

    (map-set appointments
      { appointment-id: appointment-id }
      (merge appointment {
        status: new-status,
        updated-at: block-height
      })
    )

    (ok true)
  )
)

;; Cancel appointment
(define-public (cancel-appointment (appointment-id uint))
  (let ((appointment (unwrap! (map-get? appointments { appointment-id: appointment-id }) ERR-APPOINTMENT-NOT-FOUND)))
    (asserts!
      (or
        (is-authorized-student (get student-id appointment))
        (is-authorized-counselor (get counselor-id appointment))
      )
      ERR-NOT-AUTHORIZED
    )

    (map-set appointments
      { appointment-id: appointment-id }
      (merge appointment {
        status: STATUS-CANCELLED,
        updated-at: block-height
      })
    )

    (ok true)
  )
)

;; Reschedule appointment
(define-public (reschedule-appointment
  (appointment-id uint)
  (new-date uint)
  (new-time uint)
)
  (let ((appointment (unwrap! (map-get? appointments { appointment-id: appointment-id }) ERR-APPOINTMENT-NOT-FOUND)))
    (asserts!
      (or
        (is-authorized-student (get student-id appointment))
        (is-authorized-counselor (get counselor-id appointment))
      )
      ERR-NOT-AUTHORIZED
    )
    (asserts! (is-future-appointment new-date new-time) ERR-APPOINTMENT-PAST)

    ;; Check availability for new time
    (asserts!
      (is-none (get-conflicting-appointment (get counselor-id appointment) new-date new-time (get duration appointment)))
      ERR-COUNSELOR-UNAVAILABLE
    )

    (map-set appointments
      { appointment-id: appointment-id }
      (merge appointment {
        scheduled-date: new-date,
        scheduled-time: new-time,
        status: STATUS-SCHEDULED,
        updated-at: block-height
      })
    )

    (ok true)
  )
)

;; Read-only functions

;; Get appointment details
(define-read-only (get-appointment (appointment-id uint))
  (map-get? appointments { appointment-id: appointment-id })
)

;; Check for conflicting appointments (simplified implementation)
(define-read-only (get-conflicting-appointment (counselor-id principal) (date uint) (time uint) (duration uint))
  ;; This is a simplified check - in a real implementation, you'd iterate through all appointments
  ;; For now, we'll return none to allow booking
  none
)

;; Get appointments for a student
(define-read-only (get-student-appointment-count (student-id principal))
  ;; Simplified count - in real implementation, iterate through student-appointments map
  u0
)

;; Get appointments for a counselor
(define-read-only (get-counselor-appointment-count (counselor-id principal))
  ;; Simplified count - in real implementation, iterate through counselor-appointments map
  u0
)
