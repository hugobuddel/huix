;;; GNU Guix --- Functional package management for GNU
;;; Copyright © 2013, 2015 Andreas Enge <andreas@enge.fr>
;;; Copyright © 2013-2022 Ludovic Courtès <ludo@gnu.org>
;;; Copyright © 2014-2026 Mark H Weaver <mhw@netris.org>
;;; Copyright © 2015 Sou Bunnbu <iyzsong@gmail.com>
;;; Copyright © 2016-2019, 2021, 2024, 2025 Efraim Flashner <efraim@flashner.co.il>
;;; Copyright © 2016 Alex Griffin <a@ajgrf.com>
;;; Copyright © 2017, 2023 Clément Lassieur <clement@lassieur.org>
;;; Copyright © 2017, 2018 Nikita <nikita@n0.is>
;;; Copyright © 2017, 2018, 2020 Tobias Geerinckx-Rice <me@tobias.gr>
;;; Copyright © 2018, 2020, 2025 Ricardo Wurmus <rekado@elephly.net>
;;; Copyright © 2019 Ivan Petkov <ivanppetkov@gmail.com>
;;; Copyright © 2020, 2024 Oleg Pykhalov <go.wigust@gmail.com>
;;; Copyright © 2020 Jakub Kądziołka <kuba@kadziolka.net>
;;; Copyright © 2019, 2020 Adrian Malacoda <malacoda@monarch-pass.net>
;;; Copyright © 2020-2023 Jonathan Brielmaier <jonathan.brielmaier@web.de>
;;; Copyright © 2020, 2022 Marius Bakke <marius@gnu.org>
;;; Copyright © 2021 Brice Waegeneire <brice@waegenei.re>
;;; Copyright © 2021 Maxime Devos <maximedevos@telenet.be>
;;; Copyright © 2021-2023, 2025 Maxim Cournoyer <maxim@guixotic.coop>
;;; Copyright © 2021 Baptiste Strazzul <bstrazzull@hotmail.fr>
;;; Copyright © 2022 SeerLite <seerlite@disroot.org>
;;; Copyright © 2024 Aleksandr Vityazev <avityazew@gmail.com>
;;;
;;; This file is part of GNU Guix.
;;;
;;; GNU Guix is free software; you can redistribute it and/or modify it
;;; under the terms of the GNU General Public License as published by
;;; the Free Software Foundation; either version 3 of the License, or (at
;;; your option) any later version.
;;;
;;; GNU Guix is distributed in the hope that it will be useful, but
;;; WITHOUT ANY WARRANTY; without even the implied warranty of
;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;;; GNU General Public License for more details.
;;;
;;; You should have received a copy of the GNU General Public License
;;; along with GNU Guix.  If not, see <http://www.gnu.org/licenses/>.

;;; Adapted for Huix on 2026-12-14 from GNU Guix:
;;; Repository: https://codeberg.org/guix/guix
;;; File: gnu/packages/gnuzilla.scm
;;; Commit: 4ca759d2d727c8bb518b5fc2bd9eea8bd62ead71
;;; Branch: adanskana/update-icedove
;;; Icedove 153.9.0 update by Ada Stevenson <adanskana@gmail.com>.
;;; Pull request: https://codeberg.org/guix/guix/pulls/13096
;;; Fixes: https://codeberg.org/guix/guix/issues/13092
;;;
;;; Local changes: isolate the update in this module; inherit Guix's packages
;;; and reuse its matching IceCat source and localization wrapper.  Check
;;; the IceCat version when generating sources and clarify the source comments.
;;; Retain the PR's source revisions, hashes, version and build ID.  Replace the
;;; inherited configure phase to use that build ID on Guix versions that
;;; still package Icedove 153.8.0.  The original Guix notices above are retained
;;; for the extracted material; Ada's update is credited separately above.
;;;
;;; Remove this module when PR #13096 (or an equivalent fix) is available in
;;; the Guix revision used with Huix.  Check that Icedove's comm and locale
;;; sources match its IceCat base, rather than checking the version alone.

(define-module (huix packages icedove)
  #:use-module (gnu packages base)
  #:use-module (gnu packages compression)
  #:use-module ((gnu packages gnuzilla) #:prefix guix:)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module (guix hg-download)
  #:use-module (guix modules)
  #:use-module (guix packages)
  #:use-module (guix utils))

(define computed-origin-method (@@ (guix packages) computed-origin-method))

;; Check when the source is requested, allowing the rest of the channel to
;; load even after Guix moves to a different IceCat base.
(define (icedove-base-source)
  (unless (string=? (package-version guix:icecat-minimal) "153.9.0-gnu1")
    (error "Huix Icedove requires Guix IceCat 153.9.0-gnu1; review PR #13096"))
  (package-source guix:icecat-minimal))

;;; See <https://product-details.mozilla.org/1.0/thunderbird_versions.json>
;;; for the source of truth regarding Thunderbird releases.
;;; Please keep these version numbers in sync with icecat.
;;; Please also update thunderbird-comm-source and thunderbird-comm-l10n to
;;; the icedove version.
(define %icedove-version "153.9.0")
(define %icedove-build-id "20261207000000") ;must be of the form YYYYMMDDhhmmss

;; Provides the "comm" folder which is inserted into the icecat source.
;; Avoids the duplication of Icecat's source tarball.  Keep the changeset and
;; thunderbird-comm-l10n commit in sync with this Icedove release.
(define thunderbird-comm-source
  (origin
    (method hg-fetch)
    (uri (hg-reference
           (url "https://hg.mozilla.org/releases/comm-esr153")
           (changeset "4ece9c6f78bcb06ca1215873994a5cae37b7685b")))
    (file-name (string-append "thunderbird-" %icedove-version "-checkout"))
    (sha256
     (base32
      "1gd5qry43w2vq2c2nxnyg93vjifhhm3sqbi1mwwmfh0dyayms4xq"))))

(define thunderbird-comm-l10n
  ;; Use the PR's localization commit, selected from the
  ;; mail/locales/l10n-changesets.json file at thunderbird-comm-source's
  ;; changeset.
  (let* ((commit "87e7925839e5b4c497359cc1614a825d27c24289")
         (revision "0")
         (version (git-version %icedove-version revision commit)))
    (origin
      (method git-fetch)
      (uri (git-reference
             (url "https://github.com/thunderbird/thunderbird-l10n")
             (commit commit)))
      (file-name (git-file-name "thunderbird-l10n" version))
      (sha256
       (base32
        "1sgxv6vg4khjiqf1q2zn7g8ydk41bhf4wiy555ma14dgzm2whc0v")))))

(define icedove-source
  (let ((name (string-append "icedove-" %icedove-version)))
    (origin
      (method computed-origin-method)
      (file-name (string-append name ".tar.zst"))
      (sha256 #f)
      (uri
       (delay
         (with-imported-modules (source-module-closure '((guix build utils)))
           #~(begin
               (use-modules (guix build utils)
                            (sxml simple))

               (set-path-environment-variable
                "PATH" '("bin")
                (list #+(canonical-package tar)
                      #+(canonical-package zstd)))

               ;; Extract the base Icecat tarball, renaming its top-level
               ;; directory.
               (invoke "tar" "--transform" (string-append "s,[^/]*," #$name ",")
                       "-xf" #$(icedove-base-source))
               (chdir #$name)

               ;; Merge the Thunderdbird localization data.
               (copy-recursively #$thunderbird-comm-l10n "l10n")

               ;; Add the Thunderbird-specific "comm" directory.
               (mkdir "comm")
               (copy-recursively #$thunderbird-comm-source "comm")
               (for-each make-file-writable (find-files "comm"))
               (delete-file "sourcestamp.txt")

               ;; Adjust the application name.
               (substitute* "comm/mail/moz.configure"
                 (("\"MOZ_APP_NAME\", \"thunderbird\"")
                  "\"MOZ_APP_NAME\", \"icedove\""))

               ;; Remove branding to comply with Mozilla's trademark policy
               (with-directory-excursion "comm/mail/branding/nightly"
                 (delete-file "content/about-wordmark.svg")
                 (call-with-output-file "content/about-wordmark.svg"
                   (lambda (port)
                     (sxml->xml '(svg (@ (xmlns "http://www.w3.org/2000/svg")
                                         (viewBox "0 0 789.1 90.78")
                                         (width "333")
                                         (height "48")
                                         (fill "#fff"))
                                      (text (@ (x "400") (y "70")
                                               (text-anchor "middle")
                                               (font-size "90"))
                                            "Icedove Daily"))
                                port)))
                 (substitute* '("locales/en-US/brand.properties"
                                "locales/en-US/brand.ftl"
                                "locales/en-US/brand.dtd"
                                "configure.sh")
                   (("Thunderbird") "Icedove")
                   (("mozilla.org") "guix.gnu.org")))
               ;; Remove other mentions of Thunderbird in user-visible text.
               (with-directory-excursion "comm/mail/base/content"
                 (substitute* '("overrides/app-license-name.html")
                   (("Thunderbird") "Icedove")))
               (with-directory-excursion "comm/mail/components/"
                 (substitute* '("MailGlue.sys.mjs"
                                "extensions/schemas/addressBook.json"
                                "extensions/schemas/tabs.json"
                                "extensions/schemas/cloudFile.json"
                                "extensions/schemas/chrome_settings_overrides.json"
                                "extensions/schemas/windows.json"
                                "extensions/parent/ext-mail.js"
                                "im/messages/mail/Info.plist"
                                "enterprisepolicies/moz.build"
                                "enterprisepolicies/helpers/moz.build"
                                "enterprisepolicies/schemas/moz.build")
                   (("Thunderbird") "Icedove")))
               (substitute* '("devtools/startup/DevToolsStartup.sys.mjs"
                              "comm/mailnews/base/prefs/content/accountUtils.js"
                              "comm/mail/base/content/customizeToolbar.js"
                              "comm/suite/components/customizeToolbar.js")
                 (("AppConstants.MOZ_APP_NAME (.)= \"thunderbird" _ e)
                  (format #f "AppConstants.MOZ_APP_NAME ~a= \"icedove" e)))

               ;; Override addon URLs and settings
               (substitute* "comm/mail/app/profile/all-thunderbird.js"
                 (("(pref\\(\"extensions.webservice.discoverURL\").*" _ m)
                  (string-append m ", \"https://directory.fsf.org/wiki/Icedove\");"))
                 (("(pref\\(\"extensions.getAddons.search.url\").*" _ m)
                  (string-append m ", \"https://guix.gnu.org/packages\");"))
                 (("(pref\\(\"extensions.update.enabled\").*" _ m)
                  (string-append m ", false);"))
                 (("(pref\\(\"extensions.systemAddon.update.enabled\").*" _ m)
                  (string-append m ", false);"))
                 (("(pref\\(\"lightweightThemes.update.enabled\").*" _ m)
                  (string-append m ", false);"))
                 (("(pref\\(\"services.settings.server\").*" _ m)
                  (string-append m ", \"\");"))

                 ;; XXX: The autoDisableScopes is tweaked by the makeicecat
                 ;; script, but it doesn't know about Thunderbird.  This is
                 ;; necessary to allow picking up the extensions found in the
                 ;; system global application directory, such as the language
                 ;; packs.
                 (("\"extensions.autoDisableScopes\", 15")
                  "\"extensions.autoDisableScopes\", 3")

                 ;; Set the default locale to that of the operating system.
                 ((".*extensions.autoDisableScopes.*" anchor)
                  (string-append anchor
                                 "pref(\"intl.locale.requested\", \"\");\n")))

               ;; Fix more discrepancies caused by the fact that the
               ;; makeicecat script didn't run on the Thunderbird sources.
               (substitute* '("Cargo.lock"
                              "comm/rust/Cargo.lock"
                              "comm/rust/Cargo.toml"
                              "comm/rust/ews_xpcom/Cargo.toml"
                              "comm/rust/ews_xpcom/src/lib.rs"
                              "comm/rust/ews_xpcom/src/server_version.rs"
                              "gfx/qcms/Cargo.toml"
                              "toolkit/library/rust/shared/Cargo.toml")
                 (("IceCatGraphics") "FirefoxGraphics")
                 (("firefox-on-glean") "icecat-on-glean")
                 (("firefox_on_glean") "icecat_on_glean"))

               ;; Step out of the directory and create the tarball.
               (chdir "..")
               (format #t "Packing Icedove source tarball...~%")
               (force-output)
               (setenv "ZSTD_NBTHREADS" (number->string (parallel-job-count)))
               (invoke "tar" "cfa" #$output
                       "--mtime=@315619200" ;1980-01-02 UTC
                       "--owner=root:0"
                       "--group=root:0"
                       "--sort=name"
                       #$name))))))))

(define-public icedove-minimal
  (package
    (inherit guix:icedove-minimal)
    (version %icedove-version)
    (source icedove-source)
    (arguments
     (substitute-keyword-arguments (package-arguments guix:icedove-minimal)
       ((#:phases phases)
        #~(modify-phases #$phases
            (replace 'configure
              (lambda* (#:key native-inputs inputs configure-flags
                        #:allow-other-keys)
                (let* ((bash (which "bash"))
                       (abs-srcdir (getcwd))
                       (srcdir (string-append "../" (basename abs-srcdir)))
                       (flags `(,(string-append "--prefix=" #$output)
                                ,@configure-flags))
                       (mozconfig (string-append (getcwd) "/.mozconfig")))
                  (setenv "SHELL" bash)
                  (setenv "CONFIG_SHELL" bash)
                  (setenv "QA_CONFIGURE_OPTIONS" ".*")
                  (setenv "MOZBUILD_STATE_PATH"
                          (string-append (getcwd) "/mach_state"))
                  (setenv "MOZCONFIG"
                          (string-append (getcwd) "/.mozconfig"))

                  (setenv "AR" "llvm-ar")
                  (setenv "NM" "llvm-nm")
                  (setenv "CC" "clang")
                  (setenv "CXX" "clang++")

                  (setenv "MOZ_NOSPAM" "1")
                  (setenv "MACH_BUILD_PYTHON_NATIVE_PACKAGE_SOURCE" "system")
                  (setenv "GUIX_PYTHONPATH"
                          (string-append (getcwd)
                                         "/obj-x86_64-pc-linux-gnu/_virtualenvs/build"))

                  (setenv "MOZ_BUILD_DATE" #$%icedove-build-id) ; avoid timestamp
                  (setenv "MOZ_APP_NAME" "icedove")
                  ;; WM_CLASS (default is "$MOZ_APP_NAME-$MOZ_UPDATE_CHANNEL").
                  (setenv "MOZ_APP_REMOTINGNAME" "Icedove")

                  (setenv "LDFLAGS" (string-append "-Wl,-rpath=" #$output
                                                   "/lib/icedove"))
                  (mkdir-p (string-append (getcwd) "/builddir"))
                  (with-output-to-file mozconfig
                    (lambda ()
                      (display
                       (string-append
                        "ac_add_options --allow-addon-sideload\n"
                        "ac_add_options --with-unsigned-addon-scopes=app,system\n"
                        "ac_add_options --disable-crashreporter\n"
                        "ac_add_options --disable-debug\n"
                        "ac_add_options --disable-debug-symbols\n"
                        "ac_add_options --disable-elf-hack\n"
                        "ac_add_options --disable-jit\n"
                        "ac_add_options --disable-necko-wifi\n"
                        "ac_add_options --disable-official-branding\n"
                        "ac_add_options --disable-tests\n"
                        "ac_add_options --disable-updater\n"
                        "ac_add_options --disable-webrtc\n"
                        "ac_add_options --enable-application=comm/mail\n"
                        "ac_add_options --enable-default-toolkit=\"cairo-gtk3\"\n"
                        "ac_add_options --enable-optimize\n"
                        "ac_add_options --enable-pulseaudio\n"
                        "ac_add_options --enable-release\n"
                        "ac_add_options --enable-rust-simd\n"
                        "ac_add_options --enable-strip\n"
                        "ac_add_options --enable-system-ffi\n"
                        "ac_add_options --enable-system-pixman\n"
                        "ac_add_options --prefix=" #$output "\n"
                        "ac_add_options --with-clang-path="
                        (search-input-file (or native-inputs inputs)
                                           "bin/clang") "\n"
                                           "ac_add_options --with-distribution-id=org.gnu\n"
                                           "ac_add_options --with-libclang-path="
                                           #$(this-package-native-input "clang") "/lib\n"
                                           "ac_add_options --with-system-bz2\n"
                                           "ac_add_options --with-system-icu\n"
                                           "ac_add_options --with-system-jpeg\n"
                                           "ac_add_options --with-system-libevent\n"
                                           "ac_add_options --with-system-nspr\n"
                                           "ac_add_options --with-system-nss\n"
                                           "ac_add_options --with-system-zlib\n"
                                           "ac_add_options --without-wasm-sandboxed-libraries\n"
                                           "mk_add_options MOZ_MAKE_FLAGS=-j"
                                           (number->string (parallel-job-count)) "\n"))))
                  (display (getcwd))
                  (newline)
                  (display "mach configure")
                  (invoke "./mach" "configure"))))))))))

;; Inherit the existing language list and build phases, using the same
;; updated source as the main package.
(define-public icedove-l10n
  (package
    (inherit guix:icedove-l10n)
    (version %icedove-version)
    (source icedove-source)))

;; Use Guix's wrapper constructor so it refers to the Huix packages above,
;; rather than retaining references to Guix's older minimal and l10n packages.
(define-public icedove
  (package
    (inherit
     ((@@ (gnu packages gnuzilla) make-mozilla-with-l10n)
      'icedove icedove-minimal icedove-l10n))))
