;;; Huix --- Hugo's Guix channel
;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;
;;; Adapted from GNU Guix, gnu/packages/audio.scm, at commit
;;; 0ca1ed20dea3c0e63d80ce9ebba69cee0859a312 (2026-12-26).  This temporary
;;; copy makes the FAudio 26.12 SDL3 update available to Huix VVVVVV while
;;; https://codeberg.org/guix/guix/pulls/13355 is pending.
;;;
;;; Copyright © 2019 Rutger Helling
;;; Copyright © 2020 Ludovic Courtès
;;; Copyright © 2019, 2021 Tobias Geerinckx-Rice
;;; Copyright © 2026 Hugo Buddelmeijer

(define-module (huix packages faudio)
  #:use-module (gnu packages gstreamer)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages sdl)
  #:use-module (guix build-system cmake)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages))

(define-public faudio
  (package
    (name "faudio")
    (version "26.12")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
              (url "https://github.com/FNA-XNA/FAudio")
              (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0m849vmpxh1k0vpxwkm84kmwpvcsvfs030mcqz8giaxx7dlql6pc"))))
    (arguments
     (list
      #:configure-flags #~(list "-DGSTREAMER=ON")
      #:phases
      #~(modify-phases %standard-phases
          ;; The CMakeLists.txt in the tests is for Wine only.
          (replace 'check
            (lambda* (#:key tests? #:allow-other-keys)
              (when tests?
                (with-directory-excursion "../source/tests"
                  (setenv "LD_LIBRARY_PATH" "../../build")
                  (setenv "HOME" "/tmp") ;for .config/pulse
                  (invoke "gcc" "-g" "-Wall" "-I../include"
                          "-L../../build/" "-lFAudio"
                          "-o" "xaudio2" "xaudio2.c")
                  (invoke "./xaudio2"))))))))
    (build-system cmake-build-system)
    (native-inputs (list pkg-config))
    (inputs (list gstreamer gst-plugins-base sdl3))
    (home-page "https://github.com/FNA-XNA/FAudio")
    (synopsis "XAudio reimplementation")
    (description "FAudio is an XAudio reimplementation that focuses solely on
developing fully accurate DirectX Audio runtime libraries.")
    (license
     (list license:zlib
           ;; stb & utils/{ui,wav}common are dual-licenced under either of:
           license:expat
           license:public-domain))))
