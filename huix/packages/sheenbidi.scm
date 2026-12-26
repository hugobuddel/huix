;;; Huix --- Hugo's Guix channel
;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;
;;; Upstream: Muhammad Tayyab Akram's SheenBidi, tag v2.9.0.
;;; https://github.com/Tehreer/SheenBidi/tree/v2.9.0
;;; Uses upstream CMake rules unchanged; upstream notices remain in the source.
;;; Snapshot also used by FreeBSD games/vvvvvv/distinfo, VVVVVV 2.4.4
;;; (metadata only, no port code copied):
;;; https://github.com/freebsd/freebsd-ports/blob/main/games/vvvvvv/distinfo
;;; Tag v2.9.0 resolves to 83f77108a2873600283f6da4b326a2dca7a3a7a6.
;;; Git checkout hash computed on 2026-12-14 from a clean detached checkout
;;; of that commit with: guix hash -S nar -x CHECKOUT.

(define-module (huix packages sheenbidi)
  #:use-module (guix build-system cmake)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages))

(define-public sheenbidi
  (package
    (name "sheenbidi")
    (version "2.9.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
              (url "https://github.com/Tehreer/SheenBidi")
              (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "07y31lrvdj4xb4g9lyfln8bnxlx3siiadk0ri9fzcs5l2ys6v0kp"))))
    (build-system cmake-build-system)
    (arguments
     (list
      ;; Upstream installs the library only in the Release configuration.
      #:build-type "Release"
      ;; The small suite runs quickly in sequence, without ctest's load gate.
      #:parallel-tests? #f
      #:configure-flags
      #~(list "-DBUILD_SHARED_LIBS=ON"
              ;; Upstream enables its test suite in non-unity mode.
              "-DSB_CONFIG_UNITY=OFF")))
    (home-page "https://github.com/Tehreer/SheenBidi")
    (synopsis "Unicode bidirectional text algorithm implementation")
    (description
     "SheenBidi implements the Unicode Bidirectional Algorithm for laying out
text containing left-to-right and right-to-left scripts.  It provides a C API
for resolving paragraphs, reordering lines, and locating mirrored characters.")
    (license license:asl2.0)))
