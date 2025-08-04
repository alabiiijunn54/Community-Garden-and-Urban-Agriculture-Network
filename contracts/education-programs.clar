;; Educational Program Coordination Contract
;; Schedules gardening classes and workshops for community members

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-INVALID-INPUT (err u501))
(define-constant ERR-PROGRAM-NOT-FOUND (err u502))
(define-constant ERR-PROGRAM-FULL (err u503))
(define-constant ERR-ALREADY-REGISTERED (err u504))
(define-constant ERR-NOT-REGISTERED (err u505))
(define-constant ERR-PROGRAM-COMPLETED (err u506))

;; Data Variables
(define-data-var next-program-id uint u1)
(define-data-var next-instructor-id uint u1)
(define-data-var next-session-id uint u1)

;; Data Maps
(define-map educational-programs
  { program-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 300),
    category: (string-ascii 50), ;; "basic-gardening", "advanced-techniques", "pest-management", "composting", "harvesting"
    difficulty-level: (string-ascii 20), ;; "beginner", "intermediate", "advanced"
    duration-hours: uint,
    max-participants: uint,
    materials-provided: bool,
    prerequisites: (optional (string-ascii 200)),
    created-date: uint,
    active: bool
  }
)

(define-map instructors
  { instructor-id: uint }
  {
    address: principal,
    name: (string-ascii 50),
    bio: (string-ascii 300),
    specializations: (list 5 (string-ascii 50)),
    years-experience: uint,
    rating: uint, ;; 0-100 scale
    total-sessions: uint,
    active: bool,
    registration-date: uint
  }
)

(define-map program-sessions
  { session-id: uint }
  {
    program-id: uint,
    instructor-id: uint,
    scheduled-date: uint,
    start-time: uint,
    location: (string-ascii 100),
    current-participants: uint,
    max-participants: uint,
    status: (string-ascii 20), ;; "scheduled", "in-progress", "completed", "cancelled"
    materials-needed: (optional (string-ascii 200)),
    notes: (optional (string-ascii 300))
  }
)

(define-map session-registrations
  { participant: principal, session-id: uint }
  {
    registration-date: uint,
    attendance-status: (string-ascii 20), ;; "registered", "attended", "no-show", "cancelled"
    completion-certificate: bool,
    feedback-rating: (optional uint),
    feedback-comments: (optional (string-ascii 200))
  }
)

(define-map participant-progress
  { participant: principal }
  {
    programs-completed: uint,
    total-hours: uint,
    certificates-earned: uint,
    skill-level: (string-ascii 20), ;; "novice", "intermediate", "advanced", "expert"
    specializations: (list 5 (string-ascii 50)),
    last-activity: uint
  }
)

(define-map skill-sharing-sessions
  { session-id: uint }
  {
    host: principal,
    topic: (string-ascii 100),
    description: (string-ascii 300),
    scheduled-date: uint,
    duration-hours: uint,
    max-participants: uint,
    current-participants: uint,
    skill-level-required: (string-ascii 20),
    location: (string-ascii 100),
    status: (string-ascii 20)
  }
)

;; Public Functions

;; Create a new educational program (admin only)
(define-public (create-program
  (title (string-ascii 100))
  (description (string-ascii 300))
  (category (string-ascii 50))
  (difficulty (string-ascii 20))
  (duration-hours uint)
  (max-participants uint)
  (materials-provided bool)
  (prerequisites (optional (string-ascii 200))))
  (let
    (
      (program-id (var-get next-program-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> duration-hours u0) ERR-INVALID-INPUT)
    (asserts! (> max-participants u0) ERR-INVALID-INPUT)
    (asserts! (or (is-eq difficulty "beginner") (or (is-eq difficulty "intermediate") (is-eq difficulty "advanced"))) ERR-INVALID-INPUT)

    (map-set educational-programs
      { program-id: program-id }
      {
        title: title,
        description: description,
        category: category,
        difficulty-level: difficulty,
        duration-hours: duration-hours,
        max-participants: max-participants,
        materials-provided: materials-provided,
        prerequisites: prerequisites,
        created-date: current-time,
        active: true
      }
    )

    (var-set next-program-id (+ program-id u1))
    (ok program-id)
  )
)

;; Register as an instructor
(define-public (register-instructor
  (name (string-ascii 50))
  (bio (string-ascii 300))
  (specializations (list 5 (string-ascii 50)))
  (years-experience uint))
  (let
    (
      (instructor-id (var-get next-instructor-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (> years-experience u0) ERR-INVALID-INPUT)

    (map-set instructors
      { instructor-id: instructor-id }
      {
        address: tx-sender,
        name: name,
        bio: bio,
        specializations: specializations,
        years-experience: years-experience,
        rating: u80, ;; Starting rating
        total-sessions: u0,
        active: true,
        registration-date: current-time
      }
    )

    (var-set next-instructor-id (+ instructor-id u1))
    (ok instructor-id)
  )
)

;; Schedule a program session
(define-public (schedule-session
  (program-id uint)
  (instructor-id uint)
  (scheduled-date uint)
  (start-time uint)
  (location (string-ascii 100))
  (materials-needed (optional (string-ascii 200))))
  (let
    (
      (session-id (var-get next-session-id))
      (program-data (unwrap! (map-get? educational-programs { program-id: program-id }) ERR-PROGRAM-NOT-FOUND))
      (instructor-data (unwrap! (map-get? instructors { instructor-id: instructor-id }) ERR-PROGRAM-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (get active program-data) ERR-PROGRAM-NOT-FOUND)
    (asserts! (get active instructor-data) ERR-PROGRAM-NOT-FOUND)
    (asserts! (> scheduled-date current-time) ERR-INVALID-INPUT)
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-eq tx-sender (get address instructor-data))) ERR-NOT-AUTHORIZED)

    (map-set program-sessions
      { session-id: session-id }
      {
        program-id: program-id,
        instructor-id: instructor-id,
        scheduled-date: scheduled-date,
        start-time: start-time,
        location: location,
        current-participants: u0,
        max-participants: (get max-participants program-data),
        status: "scheduled",
        materials-needed: materials-needed,
        notes: none
      }
    )

    (var-set next-session-id (+ session-id u1))
    (ok session-id)
  )
)

;; Register for a program session
(define-public (register-for-session (session-id uint))
  (let
    (
      (session-data (unwrap! (map-get? program-sessions { session-id: session-id }) ERR-PROGRAM-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (existing-registration (map-get? session-registrations { participant: tx-sender, session-id: session-id }))
    )
    (asserts! (is-none existing-registration) ERR-ALREADY-REGISTERED)
    (asserts! (is-eq (get status session-data) "scheduled") ERR-PROGRAM-COMPLETED)
    (asserts! (< (get current-participants session-data) (get max-participants session-data)) ERR-PROGRAM-FULL)
    (asserts! (> (get scheduled-date session-data) current-time) ERR-INVALID-INPUT)

    ;; Create registration record
    (map-set session-registrations
      { participant: tx-sender, session-id: session-id }
      {
        registration-date: current-time,
        attendance-status: "registered",
        completion-certificate: false,
        feedback-rating: none,
        feedback-comments: none
      }
    )

    ;; Update session participant count
    (map-set program-sessions
      { session-id: session-id }
      (merge session-data { current-participants: (+ (get current-participants session-data) u1) })
    )

    (ok true)
  )
)

;; Mark attendance and completion
(define-public (mark-attendance (session-id uint) (participant principal) (attended bool) (certificate-earned bool))
  (let
    (
      (session-data (unwrap! (map-get? program-sessions { session-id: session-id }) ERR-PROGRAM-NOT-FOUND))
      (instructor-data (unwrap! (map-get? instructors { instructor-id: (get instructor-id session-data) }) ERR-PROGRAM-NOT-FOUND))
      (registration-data (unwrap! (map-get? session-registrations { participant: participant, session-id: session-id }) ERR-NOT-REGISTERED))
    )
    (asserts! (is-eq tx-sender (get address instructor-data)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status session-data) "completed") ERR-INVALID-INPUT)

    ;; Update registration record
    (map-set session-registrations
      { participant: participant, session-id: session-id }
      (merge registration-data {
        attendance-status: (if attended "attended" "no-show"),
        completion-certificate: certificate-earned
      })
    )

    ;; Update participant progress if attended
    (if attended
      (update-participant-progress participant session-id certificate-earned)
      true
    )

    (ok true)
  )
)

;; Submit session feedback
(define-public (submit-feedback (session-id uint) (rating uint) (comments (optional (string-ascii 200))))
  (let
    (
      (registration-data (unwrap! (map-get? session-registrations { participant: tx-sender, session-id: session-id }) ERR-NOT-REGISTERED))
    )
    (asserts! (is-eq (get attendance-status registration-data) "attended") ERR-NOT-AUTHORIZED)
    (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-INPUT)

    (map-set session-registrations
      { participant: tx-sender, session-id: session-id }
      (merge registration-data {
        feedback-rating: (some rating),
        feedback-comments: comments
      })
    )

    ;; Update instructor rating
    (update-instructor-rating (get instructor-id (unwrap-panic (map-get? program-sessions { session-id: session-id }))) rating)

    (ok true)
  )
)

;; Host a skill-sharing session
(define-public (host-skill-sharing
  (topic (string-ascii 100))
  (description (string-ascii 300))
  (scheduled-date uint)
  (duration-hours uint)
  (max-participants uint)
  (skill-level-required (string-ascii 20))
  (location (string-ascii 100)))
  (let
    (
      (session-id (var-get next-session-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (> duration-hours u0) ERR-INVALID-INPUT)
    (asserts! (> max-participants u0) ERR-INVALID-INPUT)
    (asserts! (> scheduled-date current-time) ERR-INVALID-INPUT)
    (asserts! (or (is-eq skill-level-required "novice") (or (is-eq skill-level-required "intermediate") (or (is-eq skill-level-required "advanced") (is-eq skill-level-required "expert")))) ERR-INVALID-INPUT)

    (map-set skill-sharing-sessions
      { session-id: session-id }
      {
        host: tx-sender,
        topic: topic,
        description: description,
        scheduled-date: scheduled-date,
        duration-hours: duration-hours,
        max-participants: max-participants,
        current-participants: u0,
        skill-level-required: skill-level-required,
        location: location,
        status: "scheduled"
      }
    )

    (var-set next-session-id (+ session-id u1))
    (ok session-id)
  )
)

;; Private Functions

;; Update participant progress
(define-private (update-participant-progress (participant principal) (session-id uint) (certificate-earned bool))
  (let
    (
      (session-data (unwrap-panic (map-get? program-sessions { session-id: session-id })))
      (program-data (unwrap-panic (map-get? educational-programs { program-id: (get program-id session-data) })))
      (current-progress (default-to
        { programs-completed: u0, total-hours: u0, certificates-earned: u0, skill-level: "novice", specializations: (list), last-activity: u0 }
        (map-get? participant-progress { participant: participant })
      ))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (new-skill-level (calculate-skill-level (+ (get programs-completed current-progress) u1) (+ (get total-hours current-progress) (get duration-hours program-data))))
    )
    (map-set participant-progress
      { participant: participant }
      (merge current-progress {
        programs-completed: (+ (get programs-completed current-progress) u1),
        total-hours: (+ (get total-hours current-progress) (get duration-hours program-data)),
        certificates-earned: (if certificate-earned (+ (get certificates-earned current-progress) u1) (get certificates-earned current-progress)),
        skill-level: new-skill-level,
        last-activity: current-time
      })
    )
  )
)

;; Calculate skill level based on programs completed and hours
(define-private (calculate-skill-level (programs-completed uint) (total-hours uint))
  (if (and (>= programs-completed u10) (>= total-hours u50))
    "expert"
    (if (and (>= programs-completed u5) (>= total-hours u25))
      "advanced"
      (if (and (>= programs-completed u2) (>= total-hours u10))
        "intermediate"
        "novice"
      )
    )
  )
)

;; Update instructor rating
(define-private (update-instructor-rating (instructor-id uint) (new-rating uint))
  (let
    (
      (instructor-data (unwrap-panic (map-get? instructors { instructor-id: instructor-id })))
      (current-rating (get rating instructor-data))
      (total-sessions (get total-sessions instructor-data))
      (updated-rating (/ (+ (* current-rating total-sessions) (* new-rating u20)) (+ total-sessions u1))) ;; Weight new rating
    )
    (map-set instructors
      { instructor-id: instructor-id }
      (merge instructor-data {
        rating: updated-rating,
        total-sessions: (+ total-sessions u1)
      })
    )
  )
)

;; Read-only Functions

;; Get program information
(define-read-only (get-program (program-id uint))
  (map-get? educational-programs { program-id: program-id })
)

;; Get instructor information
(define-read-only (get-instructor (instructor-id uint))
  (map-get? instructors { instructor-id: instructor-id })
)

;; Get session information
(define-read-only (get-session (session-id uint))
  (map-get? program-sessions { session-id: session-id })
)

;; Get registration information
(define-read-only (get-registration (participant principal) (session-id uint))
  (map-get? session-registrations { participant: participant, session-id: session-id })
)

;; Get participant progress
(define-read-only (get-participant-progress (participant principal))
  (map-get? participant-progress { participant: participant })
)

;; Get skill-sharing session
(define-read-only (get-skill-sharing-session (session-id uint))
  (map-get? skill-sharing-sessions { session-id: session-id })
)

;; Check if session has available spots
(define-read-only (session-has-spots (session-id uint))
  (match (map-get? program-sessions { session-id: session-id })
    session-data (< (get current-participants session-data) (get max-participants session-data))
    false
  )
)

;; Get total programs created
(define-read-only (get-total-programs)
  (- (var-get next-program-id) u1)
)

;; Get total instructors registered
(define-read-only (get-total-instructors)
  (- (var-get next-instructor-id) u1)
)

;; Get total sessions scheduled
(define-read-only (get-total-sessions)
  (- (var-get next-session-id) u1)
)
