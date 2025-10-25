(define-data-var next-id uint u0)
(define-map licenses
  uint
  {owner: principal, expires-at: uint, contact: (string-utf8 256)})
(define-map delegates
  {owner: principal, agent: principal}
  bool)

(define-constant err-not-found (err u404))
(define-constant err-unauthorized (err u401))

(define-read-only (is-delegate (owner principal) (agent principal))
  (default-to false (map-get? delegates {owner: owner, agent: agent})))

(define-read-only (can-manage-license (license-id uint) (who principal))
  (let
    (
      (lic (map-get? licenses license-id))
    )
    (match lic
      license
      (or (is-eq who (get owner license)) (is-delegate (get owner license) who))
      false)))

(define-read-only (get-license (license-id uint))
  (map-get? licenses license-id))

(define-public (set-delegate (agent principal) (enabled bool))
  (begin
    (if enabled
        (map-set delegates {owner: tx-sender, agent: agent} true)
        (begin
          (map-delete delegates {owner: tx-sender, agent: agent})
          true))
    (ok true)))

(define-public (issue-license (expires-at uint) (contact (string-utf8 256)))
  (let
    (
      (new-id (+ u1 (var-get next-id)))
    )
    (begin
      (var-set next-id new-id)
      (map-set licenses new-id {owner: tx-sender, expires-at: expires-at, contact: contact})
      (ok new-id))))

(define-public (renew-license (license-id uint) (new-expires-at uint))
  (let
    (
      (lic (map-get? licenses license-id))
    )
    (match lic
      license
      (if (can-manage-license license-id tx-sender)
          (begin
            (map-set licenses license-id {owner: (get owner license), expires-at: new-expires-at, contact: (get contact license)})
            (ok true))
          err-unauthorized)
      err-not-found)))


(define-public (update-contact-info (license-id uint) (new-contact (string-utf8 256)))
  (let
    (
      (lic (map-get? licenses license-id))
    )
    (match lic
      license
      (if (can-manage-license license-id tx-sender)
          (begin
            (map-set licenses license-id {owner: (get owner license), expires-at: (get expires-at license), contact: new-contact})
            (ok true))
          err-unauthorized)
      err-not-found)))

