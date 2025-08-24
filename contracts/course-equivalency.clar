;; Course Equivalency Mapping Contract
;; Manages course mappings, equivalency standards, and credit values across institutions

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-COURSE-NOT-FOUND (err u201))
(define-constant ERR-EQUIVALENCY-NOT-FOUND (err u202))
(define-constant ERR-ALREADY-EXISTS (err u203))
(define-constant ERR-INVALID-INPUT (err u204))
(define-constant ERR-INSTITUTION-NOT-FOUND (err u205))
(define-constant ERR-INVALID-CREDITS (err u206))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data structures
(define-map courses
  { course-id: uint }
  {
    institution-id: uint,
    course-code: (string-ascii 20),
    course-name: (string-ascii 200),
    description: (string-ascii 500),
    credit-hours: uint,
    academic-level: (string-ascii 20),
    department: (string-ascii 100),
    prerequisites: (list 10 uint),
    grading-scale: (string-ascii 20),
    language: (string-ascii 50),
    is-active: bool,
    created-at: uint,
    updated-at: uint
  }
)

(define-map course-equivalencies
  { equivalency-id: uint }
  {
    source-course-id: uint,
    target-course-id: uint,
    source-institution: uint,
    target-institution: uint,
    equivalency-type: (string-ascii 20),
    credit-ratio: uint,
    grade-conversion: (string-ascii 100),
    approval-status: (string-ascii 20),
    approved-by: (optional principal),
    valid-from: uint,
    valid-until: (optional uint),
    notes: (string-ascii 500),
    created-at: uint
  }
)

(define-map grading-systems
  { system-id: uint }
  {
    institution-id: uint,
    system-name: (string-ascii 50),
    scale-type: (string-ascii 20),
    max-grade: uint,
    min-grade: uint,
    passing-grade: uint,
    grade-points: (list 20 { grade: (string-ascii 5), points: uint }),
    is-default: bool,
    created-at: uint
  }
)

(define-map subject-areas
  { area-id: uint }
  {
    area-name: (string-ascii 100),
    area-code: (string-ascii 10),
    description: (string-ascii 300),
    parent-area: (optional uint),
    is-active: bool
  }
)

(define-map course-subject-mapping
  { course-id: uint, area-id: uint }
  {
    primary-subject: bool,
    weight: uint
  }
)

;; Counters
(define-data-var next-course-id uint u1)
(define-data-var next-equivalency-id uint u1)
(define-data-var next-system-id uint u1)
(define-data-var next-area-id uint u1)

;; Authorization helpers
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-institution-admin (institution-id uint))
  ;; This would check against the student-registry contract in a real implementation
  ;; For now, we'll use a simplified check
  (is-contract-owner)
)

;; Course management functions
(define-public (register-course
  (institution-id uint)
  (course-code (string-ascii 20))
  (course-name (string-ascii 200))
  (description (string-ascii 500))
  (credit-hours uint)
  (academic-level (string-ascii 20))
  (department (string-ascii 100))
  (prerequisites (list 10 uint))
  (grading-scale (string-ascii 20))
  (language (string-ascii 50))
)
  (let ((course-id (var-get next-course-id)))
    (asserts! (is-institution-admin institution-id) ERR-NOT-AUTHORIZED)
    (asserts! (> (len course-code) u0) ERR-INVALID-INPUT)
    (asserts! (> (len course-name) u0) ERR-INVALID-INPUT)
    (asserts! (and (> credit-hours u0) (<= credit-hours u20)) ERR-INVALID-CREDITS)

    (map-set courses
      { course-id: course-id }
      {
        institution-id: institution-id,
        course-code: course-code,
        course-name: course-name,
        description: description,
        credit-hours: credit-hours,
        academic-level: academic-level,
        department: department,
        prerequisites: prerequisites,
        grading-scale: grading-scale,
        language: language,
        is-active: true,
        created-at: block-height,
        updated-at: block-height
      }
    )

    (var-set next-course-id (+ course-id u1))
    (ok course-id)
  )
)

(define-public (update-course
  (course-id uint)
  (course-name (string-ascii 200))
  (description (string-ascii 500))
  (credit-hours uint)
  (prerequisites (list 10 uint))
)
  (let ((course (unwrap! (map-get? courses { course-id: course-id }) ERR-COURSE-NOT-FOUND)))
    (asserts! (is-institution-admin (get institution-id course)) ERR-NOT-AUTHORIZED)
    (asserts! (and (> credit-hours u0) (<= credit-hours u20)) ERR-INVALID-CREDITS)

    (map-set courses
      { course-id: course-id }
      (merge course
        {
          course-name: course-name,
          description: description,
          credit-hours: credit-hours,
          prerequisites: prerequisites,
          updated-at: block-height
        }
      )
    )
    (ok true)
  )
)

;; Equivalency management functions
(define-public (create-course-equivalency
  (source-course-id uint)
  (target-course-id uint)
  (equivalency-type (string-ascii 20))
  (credit-ratio uint)
  (grade-conversion (string-ascii 100))
  (valid-from uint)
  (valid-until (optional uint))
  (notes (string-ascii 500))
)
  (let (
    (equivalency-id (var-get next-equivalency-id))
    (source-course (unwrap! (map-get? courses { course-id: source-course-id }) ERR-COURSE-NOT-FOUND))
    (target-course (unwrap! (map-get? courses { course-id: target-course-id }) ERR-COURSE-NOT-FOUND))
  )
    (asserts! (or (is-contract-owner)
                  (is-institution-admin (get institution-id source-course))
                  (is-institution-admin (get institution-id target-course)))
              ERR-NOT-AUTHORIZED)
    (asserts! (and (> credit-ratio u0) (<= credit-ratio u500)) ERR-INVALID-INPUT) ;; Ratio as percentage (100 = 1:1)

    (map-set course-equivalencies
      { equivalency-id: equivalency-id }
      {
        source-course-id: source-course-id,
        target-course-id: target-course-id,
        source-institution: (get institution-id source-course),
        target-institution: (get institution-id target-course),
        equivalency-type: equivalency-type,
        credit-ratio: credit-ratio,
        grade-conversion: grade-conversion,
        approval-status: "pending",
        approved-by: none,
        valid-from: valid-from,
        valid-until: valid-until,
        notes: notes,
        created-at: block-height
      }
    )

    (var-set next-equivalency-id (+ equivalency-id u1))
    (ok equivalency-id)
  )
)

(define-public (approve-equivalency
  (equivalency-id uint)
  (approval-status (string-ascii 20))
)
  (let ((equivalency (unwrap! (map-get? course-equivalencies { equivalency-id: equivalency-id }) ERR-EQUIVALENCY-NOT-FOUND)))
    (asserts! (or (is-contract-owner)
                  (is-institution-admin (get source-institution equivalency))
                  (is-institution-admin (get target-institution equivalency)))
              ERR-NOT-AUTHORIZED)

    (map-set course-equivalencies
      { equivalency-id: equivalency-id }
      (merge equivalency
        {
          approval-status: approval-status,
          approved-by: (some tx-sender)
        }
      )
    )
    (ok true)
  )
)

;; Grading system management
(define-public (register-grading-system
  (institution-id uint)
  (system-name (string-ascii 50))
  (scale-type (string-ascii 20))
  (max-grade uint)
  (min-grade uint)
  (passing-grade uint)
  (grade-points (list 20 { grade: (string-ascii 5), points: uint }))
)
  (let ((system-id (var-get next-system-id)))
    (asserts! (is-institution-admin institution-id) ERR-NOT-AUTHORIZED)
    (asserts! (> (len system-name) u0) ERR-INVALID-INPUT)
    (asserts! (> max-grade min-grade) ERR-INVALID-INPUT)
    (asserts! (and (>= passing-grade min-grade) (<= passing-grade max-grade)) ERR-INVALID-INPUT)

    (map-set grading-systems
      { system-id: system-id }
      {
        institution-id: institution-id,
        system-name: system-name,
        scale-type: scale-type,
        max-grade: max-grade,
        min-grade: min-grade,
        passing-grade: passing-grade,
        grade-points: grade-points,
        is-default: false,
        created-at: block-height
      }
    )

    (var-set next-system-id (+ system-id u1))
    (ok system-id)
  )
)

;; Subject area management
(define-public (create-subject-area
  (area-name (string-ascii 100))
  (area-code (string-ascii 10))
  (description (string-ascii 300))
  (parent-area (optional uint))
)
  (let ((area-id (var-get next-area-id)))
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (> (len area-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len area-code) u0) ERR-INVALID-INPUT)

    (map-set subject-areas
      { area-id: area-id }
      {
        area-name: area-name,
        area-code: area-code,
        description: description,
        parent-area: parent-area,
        is-active: true
      }
    )

    (var-set next-area-id (+ area-id u1))
    (ok area-id)
  )
)

(define-public (map-course-to-subject
  (course-id uint)
  (area-id uint)
  (primary-subject bool)
  (weight uint)
)
  (let ((course (unwrap! (map-get? courses { course-id: course-id }) ERR-COURSE-NOT-FOUND)))
    (asserts! (is-institution-admin (get institution-id course)) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? subject-areas { area-id: area-id })) ERR-INVALID-INPUT)
    (asserts! (and (> weight u0) (<= weight u100)) ERR-INVALID-INPUT)

    (map-set course-subject-mapping
      { course-id: course-id, area-id: area-id }
      {
        primary-subject: primary-subject,
        weight: weight
      }
    )
    (ok true)
  )
)

;; Query functions for equivalency matching
(define-public (find-equivalent-courses
  (source-course-id uint)
  (target-institution uint)
)
  (let ((source-course (unwrap! (map-get? courses { course-id: source-course-id }) ERR-COURSE-NOT-FOUND)))
    ;; This would return a list of equivalent courses in a full implementation
    ;; For now, we return success to indicate the function exists
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-course (course-id uint))
  (map-get? courses { course-id: course-id })
)

(define-read-only (get-course-equivalency (equivalency-id uint))
  (map-get? course-equivalencies { equivalency-id: equivalency-id })
)

(define-read-only (get-grading-system (system-id uint))
  (map-get? grading-systems { system-id: system-id })
)

(define-read-only (get-subject-area (area-id uint))
  (map-get? subject-areas { area-id: area-id })
)

(define-read-only (get-course-subject-mapping (course-id uint) (area-id uint))
  (map-get? course-subject-mapping { course-id: course-id, area-id: area-id })
)

(define-read-only (calculate-equivalent-credits
  (source-credits uint)
  (credit-ratio uint)
)
  (/ (* source-credits credit-ratio) u100)
)

(define-read-only (get-next-course-id)
  (var-get next-course-id)
)

(define-read-only (get-next-equivalency-id)
  (var-get next-equivalency-id)
)
