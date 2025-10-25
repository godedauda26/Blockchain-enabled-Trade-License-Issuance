(define-constant trade-license .trade-license)

(define-map metadata
  uint
  {uri: (string-utf8 512), checksum: (buff 32)})

(define-constant err-unauthorized (err u401))

(define-public (set-metadata (license-id uint) (uri (string-utf8 512)) (checksum (buff 32)))
  (if (contract-call? trade-license can-manage-license license-id tx-sender)
      (begin
        (map-set metadata license-id {uri: uri, checksum: checksum})
        (ok true))
      err-unauthorized))

(define-read-only (get-metadata (license-id uint))
  (map-get? metadata license-id))

(define-read-only (has-metadata (license-id uint))
  (is-some (map-get? metadata license-id)))
