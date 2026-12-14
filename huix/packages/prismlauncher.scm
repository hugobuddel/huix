;;; GNU Guix --- Functional package management for GNU
;;; Copyright © 2019 Jelle Licht <jlicht@fsfe.org>
;;; Copyright © 2019 Alex Griffin <a@ajgrf.com>
;;; Copyright © 2021 Pierre Langlois <pierre.langlois@gmx.com>
;;;
;;; This file is not part of GNU Guix.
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

;;; Adapted for Huix on 2026-12-14 from games/packages/minecraft.scm:
;;; Repository: https://gitlab.com/hugobuddel/guix-games.git
;;; Branch: fix-mouse-in-minecraft-26.3
;;; Commit: 40635b358e4707e7554b2edefffa0c892baa3857
;;; SDL3 workaround by Hugo Buddelmeijer <hugo@buddelmeijer.nl>.
;;; Upstream base: https://gitlab.com/guix-gaming-channels/games.git
;;; Base commit: 5d344c4a2102b1e55dbd8c50099232d41f98a5ca
;;; Tracking issue: https://gitlab.com/guix-gaming-channels/games/-/issues/83
;;; Minecraft report: https://mojira.dev/MC-312114
;;;
;;; Local changes: inherit the games channel's package, source, metadata and
;;; build phases.  Add the SDL3 preload in a separate phase after patch-paths,
;;; keeping it idempotent when the base package already has the workaround.
;;; The original file's copyright and GPL notices above are retained.
;;;
;;; Remove this module when the upstream games channel used with Huix includes
;;; the SDL3 mouse-capture fix for Minecraft 26.3, or an equivalent solution.

(define-module (huix packages prismlauncher)
  #:use-module ((games packages minecraft) #:prefix games:)
  #:use-module (gnu packages sdl)
  #:use-module (guix packages)
  #:use-module (guix utils))

(define-public prismlauncher
  (package
    (inherit games:prismlauncher)
    (inputs
     (modify-inputs (package-inputs games:prismlauncher)
       (delete "sdl3")
       (prepend sdl3)))
    (arguments
     (substitute-keyword-arguments (package-arguments games:prismlauncher)
       ((#:phases phases)
        `(modify-phases ,phases
           (add-after 'patch-paths 'preload-sdl3
             (lambda* (#:key inputs outputs #:allow-other-keys)
               (use-modules (ice-9 textual-ports))
               (let* ((bin (string-append (assoc-ref outputs "out")
                                          "/bin/prismlauncher"))
                      (sdl (string-append (assoc-ref inputs "sdl3")
                                          "/lib/libSDL3.so")))
                 ;; A user may already be using the branch with this fix.
                 (unless (string-contains (call-with-input-file bin get-string-all)
                                          sdl)
                   (wrap-program bin
                     `("LD_PRELOAD" ":" prefix (,sdl)))))))))))))
