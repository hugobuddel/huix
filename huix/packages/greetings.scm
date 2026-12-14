;;; Huix --- Hugo's Guix channel

(define-module (huix packages greetings)
  #:use-module ((guix build-system gnu) #:select (gnu-build-system))
  #:use-module ((guix download) #:select (url-fetch))
  #:use-module ((guix licenses) #:select (gpl3+))
  #:use-module ((guix packages) #:select (base32 origin package)))

(define-public hullo
  (package
    (name "hullo")
    (version "2.12.3")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://mirror.koetsier.org/gnu//hello/hello-" version ".tar.gz"))
       (sha256
        (base32 "183a6rxnhixiyykd7qis0y9g9cfqhpkk872a245y3zl28can0pqd"))))
    (build-system gnu-build-system)
    (synopsis "Test based on hello.")
    (description "Hullo prints hello.")
    (home-page "https://www.gnu.org/software/hello/")
    (license gpl3+)))
