;;; Huix --- Hugo's Guix channel
;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;
;;; Huix packaging adapts the upstream master desktop CMake build by Ethan Lee
;;; and contributors: https://github.com/TerryCavanagh/VVVVVV/tree/master
;;; Master snapshot: 2a4e1c1b15576adf9c1e2944393a7842baba7be7.
;;;
;;; Git checkout hash computed on 2026-12-14 from a clean, nonrecursive
;;; detached checkout of Hugo's clone at the master commit, using:
;;; guix hash -S nar -x CHECKOUT
;;;
;;; The asset checksum is published by MacPorts, games/VVVVVV/Portfile,
;;; version 2.4.4 (maintainer i0ntempest), and FreeBSD games/vvvvvv/distinfo:
;;; https://github.com/macports/macports-ports/blob/master/games/VVVVVV/Portfile
;;; https://github.com/freebsd/freebsd-ports/blob/main/games/vvvvvv/distinfo
;;; No package-definition code is copied from those ports.  The asset hash
;;; was verified against the cached upstream archive on 2026-12-14.
;;;
;;; VVVVVV is copyright Terry Cavanagh; music is by Magnus Pålsson.  Its
;;; source and assets have separate nonfree terms, unrelated to this module's
;;; GPL license.  Keep upstream notices in installed files and data.zip intact.

(define-module (huix packages vvvvvv)
  #:use-module (gnu packages audio)
  #:use-module (gnu packages game-development)
  #:use-module (gnu packages image)
  #:use-module (gnu packages sdl)
  #:use-module (gnu packages xml)
  #:use-module (guix build-system cmake)
  #:use-module (guix build-system copy)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages)
  #:use-module (huix packages c-hashmap)
  #:use-module (huix packages sheenbidi)
  #:use-module (nonguix download)
  #:use-module ((nonguix licenses) #:prefix non-license:))

(define-public vvvvvv-data
  (package
    (name "vvvvvv-data")
    ;; Upstream does not version this archive.  Its contents are hash-pinned.
    (version "0")
    (source
     (origin
       ;; Disable substitution of the download as well as the package output.
       (method unredistributable-url-fetch)
       (uri "https://thelettervsixtim.es/makeandplay/data.zip")
       (file-name "vvvvvv-data.zip")
       (sha256
        (base32 "1sn0xj9n5b2h488lcjhnhkal11p3axkffdk1ynljsiznjjaq0ry7"))))
    (build-system copy-build-system)
    (arguments
     (list
      #:substitutable? #f
      #:phases
      #~(modify-phases %standard-phases
          ;; PhysicsFS reads data.zip directly; do not extract or alter it.
          (delete 'unpack)
          (replace 'install
            (lambda* (#:key source #:allow-other-keys)
              (let ((data (string-append #$output "/share/vvvvvv"))
                    (doc (string-append #$output "/share/doc/vvvvvv-data")))
                (mkdir-p data)
                (copy-file source (string-append data "/data.zip"))
                (mkdir-p doc)
                (call-with-output-file (string-append doc "/README")
                  (lambda (port)
                    (display "VVVVVV assets by Terry Cavanagh and contributors.
Music by Magnus Pålsson.  Downloaded unchanged for personal use from:
https://thelettervsixtim.es/makeandplay/data.zip
Terms: https://thelettervsixtim.es/makeandplay/
Do not redistribute the assets without the required permission.
" port)))))))))
    (home-page "https://thelettervsixtim.es/makeandplay/")
    (synopsis "Graphics and music for VVVVVV")
    (description
     "This package provides the unmodified VVVVVV graphics and music archive
offered with the Make and Play edition.  The archive is intended for personal
use and is installed separately from the game engine.  Redistribution requires
permission from the rights holders.")
    (license
     (non-license:undistributable
      "https://thelettervsixtim.es/makeandplay/"))))

(define-public vvvvvv
  (package
    (name "vvvvvv")
    (version "2.5.0-0.2a4e1c1")
    (source
     (origin
       (method git-fetch)
       ;; All private libraries are unbundled below; no submodules are needed.
       (uri (git-reference
             (url "https://github.com/TerryCavanagh/VVVVVV")
             (commit "2a4e1c1b15576adf9c1e2944393a7842baba7be7")))
       (file-name (git-file-name name version))
       (sha256
        (base32 "13m29vn6p056hkbw625yc89wwaf40fp8ppn5x66jvkjblm6fqv01"))
       (patches
        (list
         (local-file-absolute-file-name
          (local-file "patches/vvvvvv-unbundle.patch"))))
       (modules '((guix build utils)))
       (snippet
        #~(begin
            (use-modules (guix build utils))
            (delete-file-recursively "third_party")
            (delete-file "desktop_version/src/lodepng_wrapper.c")
))))
    (build-system cmake-build-system)
    (arguments
     (list
      #:substitutable? #f
      #:tests? #f                       ;upstream defines no test target
      #:configure-flags
      #~(list "-DBUNDLE_DEPENDENCIES=OFF"
              "-DOFFICIAL_BUILD=OFF"
              "-DSTEAM=OFF"
              "-DGOG=OFF"
              "-DMAKEANDPLAY=OFF"       ;retain the main campaign
              "-DGIT_FOUND=OFF"
              "-DCMAKE_BUILD_WITH_INSTALL_RPATH=ON"
              (string-append "-DCMAKE_CXX_FLAGS=-I"
                             #$(this-package-input "faudio") "/include")
              (string-append "-DCMAKE_INSTALL_RPATH="
                             #$(file-append sdl3 "/lib") ";"
                             #$(file-append physfs "/lib") ";"
                             #$(file-append tinyxml2 "/lib") ";"
                             #$(file-append faudio "/lib") ";"
                             #$(file-append lodepng/c "/lib") ";"
                             #$(file-append c-hashmap "/lib") ";"
                             #$(file-append physfs-sdl3 "/lib") ";"
                             #$(file-append sheenbidi "/lib")))
      #:phases
      #~(modify-phases %standard-phases
          (add-before 'configure 'prepare-desktop-build
            (lambda* (#:key inputs #:allow-other-keys)
              ;; Reuse the header from the same FAudio source revision Guix
              ;; packages, without installing this internal header system-wide.
              (copy-file (search-input-file inputs "src/stb_vorbis.h")
                         "desktop_version/src/stb_vorbis.h")
              ;; Preserve the source tree root for installing credits later.
              (substitute* "desktop_version/src/ReleaseVersion.h"
                (("RELEASE_VERSION \"[^\"]*\"")
                 (string-append "RELEASE_VERSION \"v" #$version "-huix\"")))
              ;; Upstream overrides the CMake cache with a relative RPATH.
              ;; Use immutable Guix library paths instead.
              (substitute* "desktop_version/CMakeLists.txt"
                ;; Guix validates DT_RUNPATH, not the legacy DT_RPATH that
                ;; this linker option forces, even with correct paths.
                (("-Wl,--disable-new-dtags") "")
                (((string-append
                   "[sS][eE][tT]\\(CMAKE_(SKIP_BUILD_RPATH|BUILD_WITH_INSTALL_RPATH|"
                   "INSTALL_RPATH|INSTALL_RPATH_USE_LINK_PATH) [^\n]*\\)\n"))
                 ""))
              (let ((port (open-file "desktop_version/CMakeLists.txt" "a")))
                (display "\ninstall(TARGETS VVVVVV RUNTIME DESTINATION libexec/vvvvvv)\n"
                         port)
                (close-port port))
              (chdir "desktop_version")))
          (add-after 'install 'install-data-and-notices
            (lambda _
              ;; Upstream has no resource install rules.  The CMake rule
              ;; above installs the executable; these files go beside it.
              (let* ((root "..")
                     (game (string-append #$output "/libexec/vvvvvv"))
                     (bin (string-append #$output "/bin"))
                     (doc (string-append #$output "/share/doc/vvvvvv")))
                (mkdir-p bin)
                (symlink "../libexec/vvvvvv/VVVVVV"
                         (string-append bin "/vvvvvv"))
                (symlink #$(file-append vvvvvv-data "/share/vvvvvv/data.zip")
                         (string-append game "/data.zip"))
                (for-each
                 (lambda (dir)
                   (copy-recursively (string-append root "/desktop_version/" dir)
                                     (string-append game "/" dir)))
                 '("fonts" "lang"))
                (for-each
                 (lambda (file)
                   (install-file (string-append root "/" file) doc))
                 '("LICENSE.md" "License exceptions.md" "README.md"))
                (call-with-output-file (string-append doc "/HUIX-BUILD.txt")
                  (lambda (port)
                    (display "Unofficial Huix build, based on the VVVVVV source code.
VVVVVV is copyright Terry Cavanagh. See README.md for upstream credits.
" port)))))))))
    ;; Once one input is explicitly named, Guix treats the whole list as
    ;; name/value tuples.  Keep the package inputs named as well as the
    ;; source-only input, which is consumed by prepare-desktop-build.
    (inputs (list (list "c-hashmap" c-hashmap)
                  (list "faudio" faudio)
                  (list "lodepng/c" lodepng/c)
                  (list "physfs" physfs)
                  (list "physfs-sdl3" physfs-sdl3)
                  (list "sdl3" sdl3)
                  (list "sheenbidi" sheenbidi)
                  (list "tinyxml2" tinyxml2)
                  (list "vvvvvv-data" vvvvvv-data)
                  (list "faudio-source" (package-source faudio))))
    (home-page "https://thelettervsixtim.es/")
    (synopsis "Gravity-flipping platform game")
    (description
     "VVVVVV is a platform game by Terry Cavanagh with music by Magnus
Pålsson.  Instead of jumping, the player reverses gravity to explore a space
station and rescue its crew.  This unofficial build includes the main campaign
and uses the separately downloaded graphics and music for personal use.")
    (license
     (list
      (non-license:nonfree
       "https://github.com/TerryCavanagh/VVVVVV/blob/master/LICENSE.md")
      license:public-domain))))
