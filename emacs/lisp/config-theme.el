;;; config-theme.el --- -*- lexical-binding: t -*-

(defvar config-theme--ring nil)

(defun config-theme-appearance ()
  "Return the appearance, `dark' or `light', of the active theme."
  (alist-get (car custom-enabled-themes) config-theme--ring 'dark))

(defun config-theme-toggle ()
  (interactive)
  (let* ((themes (mapcar #'car config-theme--ring))
         (next (or (cadr (memq (car custom-enabled-themes) themes))
                   (car themes))))
    (mapc #'disable-theme custom-enabled-themes)
    (load-theme next t)
    (message "%s" next)))

(defun config-theme-set (themes)
  "Load the first theme in THEMES, an alist of (THEME . dark|light)."
  (require 'doom-themes)
  (setq doom-themes-enable-bold t
        doom-themes-enable-italic t)
  (doom-themes-org-config)

  (setq config-theme--ring themes)
  (load-theme (caar themes) t))

;; Per-theme face overrides: alist of (THEME . ((FACE . PLIST) ...)).
;; Stored as `face-override-spec' (as config-org.el does), so they apply
;; even to faces whose package loads later, and are swapped each time a
;; theme is enabled (startup and SPC t c).
(defvar config-theme--faces nil)

(defun config-theme--apply-faces (&rest _)
  (let ((current (alist-get (car custom-enabled-themes) config-theme--faces))
        (all (delete-dups (mapcan (lambda (e) (mapcar #'car (cdr e)))
                                  (copy-tree config-theme--faces)))))
    (dolist (face all) (put face 'face-override-spec nil))
    (dolist (f current) (put (car f) 'face-override-spec `((t ,(cdr f)))))
    (dolist (face all)
      (when (facep face)
        (dolist (frame (frame-list)) (face-spec-recalc face frame))))))

(defun config-theme-faces-set (faces)
  "FACES: alist of (THEME . ((FACE . PLIST) ...)) applied with that theme."
  (setq config-theme--faces faces)
  (add-hook 'enable-theme-functions #'config-theme--apply-faces)
  (config-theme--apply-faces))

(provide 'config-theme)
