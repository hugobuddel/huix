;;; Huix --- Hugo's Guix channel
;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;
;;; Upstream: Mashpoe's C-HashMap, unversioned commit below.
;;; https://github.com/Mashpoe/c-hashmap
;;; Build/install rules written for Huix from upstream map.c, map.h and
;;; readme.md.  The original BSD copyright and license are installed unchanged.
;;; Snapshot also used by FreeBSD games/vvvvvv/distinfo, VVVVVV 2.4.4
;;; (metadata only, no port code copied):
;;; https://github.com/freebsd/freebsd-ports/blob/main/games/vvvvvv/distinfo
;;; Git checkout hash computed on 2026-12-14 from a clean detached checkout
;;; of the commit below with: guix hash -S nar -x CHECKOUT.

(define-module (huix packages c-hashmap)
  #:use-module (guix build-system gnu)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages)
  #:use-module (guix utils))

(define-public c-hashmap
  (let ((commit "dedf70e0a769bc52a17a36da840d96770fc26d12")
        (revision "0"))
    (package
      (name "c-hashmap")
      (version (git-version "0.0.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
                (url "https://github.com/Mashpoe/c-hashmap")
                (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "003b5287a1rlglmx94lp4i9fbiqpkhkxyi8adhpz2709xxiq8spi"))))
      (build-system gnu-build-system)
      (arguments
       (list
        #:phases
        #~(modify-phases %standard-phases
            (delete 'configure)
            (replace 'build
              (lambda _
                (invoke #$(cc-for-target) "-std=c99" "-O2" "-fPIC" "-shared"
                        "-Wl,-soname,libc-hashmap.so.0"
                        "-o" "libc-hashmap.so.0" "map.c")
                (symlink "libc-hashmap.so.0" "libc-hashmap.so")))
            (replace 'check
              (lambda* (#:key tests? #:allow-other-keys)
                (when tests?
                  ;; Exercise the installed API/ABI, not the map internals.
                  (call-with-output-file "check.c"
                    (lambda (port)
                      (display "#include <assert.h>
#include \"map.h\"
int main(void) {
  hashmap *m = hashmap_create();
  uintptr_t value = 0;
  assert(m);
  hashmap_set(m, \"key\", 3, 42);
  assert(hashmap_get(m, \"key\", 3, &value) && value == 42);
  hashmap_free(m);
  return 0;
}
" port)))
                  (invoke #$(cc-for-target) "check.c" "-L." "-lc-hashmap"
                          "-Wl,-rpath,$ORIGIN" "-o" "check")
                  (invoke "./check"))))
            (replace 'install
              (lambda _
                (let ((lib (string-append #$output "/lib")))
                  (install-file "libc-hashmap.so.0" lib)
                  (symlink "libc-hashmap.so.0"
                           (string-append lib "/libc-hashmap.so")))
                (install-file "map.h"
                              (string-append #$output "/include/c-hashmap"))
                (install-file "readme.md"
                              (string-append #$output
                                             "/share/doc/c-hashmap")))))))
      (home-page "https://github.com/Mashpoe/c-hashmap")
      (synopsis "Hash map library for C with binary keys")
      (description
       "C-HashMap associates arbitrary byte-string keys with pointer or integer
values.  Its C API supports lookup, insertion, iteration, and callbacks for
managing key and value ownership.")
      (license license:bsd-3))))
