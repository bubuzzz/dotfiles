;;; config-ui.el --- -*- lexical-binding: t -*-

(defun config-ui-set (font)
  (menu-bar-mode -1)
  (when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
  (when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
  (add-to-list 'default-frame-alist (cons 'font font))
  (setq display-line-numbers-type 'relative
        dired-kill-when-opening-new-buffer t)
  (add-hook 'prog-mode-hook #'display-line-numbers-mode)
  (add-hook 'text-mode-hook #'display-line-numbers-mode))

(defun config-ui-document-set (modes column)
  "Highlight characters past COLUMN for MODES (built-in `whitespace-mode').
`fill-column' is set to COLUMN too, so M-q / auto-fill wrap at the limit."
  (dolist (mode modes)
    (add-hook (intern (format "%s-hook" mode))
              (lambda ()
                (setq-local fill-column column
                            whitespace-line-column nil ; nil = use fill-column
                            whitespace-style '(face lines-tail))
                (whitespace-mode 1)))))

(provide 'config-ui)
