;;; init.el --- -*- lexical-binding: t -*-

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(unless package-activated-list (package-initialize))

(defvar my/packages '(evil
    evil-collection
    general
    doom-themes
    kanagawa-themes
    vertico
    org-superstar
    evil-org
    olivetti
    markdown-mode
    pyvenv
    jupyter
    xclip
    denote
    dashboard))

(dolist (pkg my/packages)
  (unless (package-installed-p pkg)
    (package-initialize)
    (unless package-archive-contents (package-refresh-contents))
    (package-install pkg)
    (package-quickstart-refresh)))

(add-to-list 'load-path (locate-user-emacs-file "lisp"))

(setq custom-file (locate-user-emacs-file "custom.el"))
(when (file-exists-p custom-file) (load custom-file nil t))

;;; ---------------------------------------------------
;;; ------------------ Machine-local ------------------
;;; ---------------------------------------------------

(defvar my/local-file (locate-user-emacs-file "local.el"))
(when (file-exists-p my/local-file) (load my/local-file nil t))

;;; ---------------------------------------------------
;;; ------------------ Configuration ------------------
;;; ---------------------------------------------------

(defvar my/exec-paths
  '("~/.nodenv/shims"
    "~/.cargo/bin"
    "~/.local/bin"
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
    "/usr/local/bin")
  "Directories to add to `exec-path'.  Nonexistent ones are ignored.")

(defvar my/font "JetBrainsMono Nerd Font-16")

(defvar my/document-modes '(org-mode))
(defvar my/document-fill-column 80)

(defvar my/leader "SPC")

(defvar my/shortcuts
  '("h"  config-shortcut-show
    "ee" dired-jump
    "ff" find-file
    "fs" save-buffer
    "fd" config-sync-diff
    "fD" config-sync-diff-plain
    "bb" switch-to-buffer
    "bd" kill-current-buffer
    "pp" project-switch-project
    "pf" project-find-file
    "pb" project-switch-to-buffer
    "pd" project-dired
    "pa" config-project-add-current
    "pr" config-project-forget
    "va" pyvenv-activate
    "vd" pyvenv-deactivate
    "tc" config-theme-toggle
    "ns" config-notes-scratch
    "nt" config-notes-task
    "nn" denote
    "nc" denote-subdirectory
    "nf" denote-open-or-create
    "ni" denote-link
    "nb" denote-backlinks
    "nd" denote-dired
    "na" config-agenda-pending
    "nT" config-agenda-tasks
    "q"  save-buffers-kill-terminal))

(defvar my/mode-shortcuts
  '((org-mode-map
     "oj" my/org-insert-jupyter-python-block)))

(defvar my/completion-count 15)

(defvar my/completion-keys
  '(("DEL"   . vertico-directory-delete-char)
    ("M-DEL" . vertico-directory-delete-word)
    ("RET"   . vertico-directory-enter)))

(defvar my/project-list-file (expand-file-name "projects" my/cache-dir))
(defvar my/project-markers '(".project"))
(defvar my/project-switch-command 'project-dired)

(defvar my/themes
  '((kanagawa-dragon   . dark)
    (doom-homage-black . dark)
    (doom-tomorrow-day . light)))

;; Per-theme face overrides: (THEME (FACE . ATTRIBUTES) ...).
;; whitespace-line = text past the fill column.  For kanagawa-dragon: the
;; theme's own diff-delete red (winter-red bg, dragon-red text).
;; Softer: "#49443C" / "#c4b28a" (amber); quietest: "#393836" (grey bg).
(defvar my/theme-faces
  '((kanagawa-dragon
     (whitespace-line :background "#43242B" :foreground "#c4746e"))))

(defvar my/lsp-servers
  '(((python-mode python-ts-mode) . ("basedpyright-langserver" "--stdio"))))

(defvar my/lsp-keys
  '(("g d"   . xref-find-definitions)
    ("g r"   . xref-find-references)
    ("K"     . eldoc)
    ("C-c r" . eglot-rename)
    ("C-c a" . eglot-code-actions)))

(defvar my/org-image-width 600
  "On-screen width, in pixels, for inline images in org buffers.")

(defvar my/org-headline-bullets '("◉" "○" "✸" "✿" "♦"))

(defvar my/org-item-bullets
  '((?+ . ?•)
    (?- . ?◦)
    (?* . ?•)))

(defvar my/org-key-theme '(navigation insert textobjects additional calendar))

(defvar my/jupyter-header-args
  '((:session . "py")
    (:async . "yes")
    (:kernel . "python3")
    (:results . "raw drawer")
    (:pandoc . t)
    (:exports . "both")))

(defvar my/jupyter-resource-dir "./.ob-jupyter/")

(defvar my/diagram-scale "3"
  "Puppeteer device-pixel-ratio for raster diagram output.
Multiplies the rendered pixel dimensions without changing the on-screen
size, which is capped by `org-image-actual-width' in config-org.")

(defvar my/mermaid-config-file
  (expand-file-name "mermaid-config.json" user-emacs-directory)
  "Mermaid theme config applied to every diagram.
Holds the defaults that would otherwise be repeated as a `%%{init:}%%'
directive at the top of each chart — currently note and box padding for
sequence diagrams. A per-chart directive still overrides it.")

(defvar my/diagram-backends
  `(("mermaid"
     :command ("mmdc" "-t" theme "-b" "white" "-s" ,my/diagram-scale
               "-c" ,my/mermaid-config-file
               "-i" input "-o" output)
     :themes ((dark . "default") (light . "default")))))

(defvar my/external-open-extensions
  '("png" "jpg" "jpeg" "gif" "svg" "webp")
  "File extensions whose org links open in the desktop image viewer.
PDFs are deliberately absent: they stay in Emacs.")

(defvar my/latex-pdf-process '("tectonic -X compile %f --outdir %o"))

(defvar my/notes-dir "~/notes/")
(defvar my/notes-keywords
  '("scratch"
    "blog"
    "programming"
    "project-management"
    "task"))

(defvar my/notes-quick
  '(("scratch" :daily t)
    ("task" :daily t)))

(defvar my/task-dir "task/"
  "Subdirectory of `my/notes-dir' holding the task notes.")

(defvar my/llm-endpoint "http://localhost:11434/api/chat")
(defvar my/llm-model "qwen2.5:7b")
(defvar my/llm-options '((temperature . 0.2) (num_ctx . 8192)))
(defvar my/llm-say '(:ex "say" :command ("espeak")))

(defvar my/llm-actions
  '((enhance
     :ex "enh[ance]"
     :header "=== Enhanced ==="
     :system "You are a careful editing assistant. Improve clarity, grammar, and flow while preserving meaning and formatting. Keep code blocks intact."
     :prefix "Improve the following text:\n\n")
    (summary
     :ex "sum[mary]"
     :header "=== Summary ==="
     :system "You are a world-class summarizer."
     :prefix "Summarize the following text into clear, concise bullet points. Use '-' bullets, no intro line:\n\n"
     :max-words 120)
    (explain
     :ex "exp[lain]"
     :header "=== Explain ==="
     :system "You are a world-class English teacher."
     :prefix "Explain the following words into a clear, simple English sentence to a 5 years old little girl who does not know English very well:\n\n"
     :cword t
     :max-words 120)))

(defvar my/dashboard-items nil)

(defvar my/dashboard-title-height 1.0)

(defvar my/dashboard-widgets
  '(dashboard-insert-newline
    dashboard-insert-newline
    dashboard-insert-banner-title
    dashboard-insert-newline
    dashboard-insert-init-info
    dashboard-insert-items))

;;; ---------------------------------------------------

(dolist (module '(config-path
                  config-cache
                  config-dashboard
                  config-ui
                  config-dired
                  config-evil
                  config-shortcut
                  config-completion
                  config-project
                  config-theme
                  config-statusline
                  config-lsp
                  config-diagram
                  config-open
                  config-sync
                  config-org
                  config-markdown
                  config-notes
                  config-agenda
                  config-latex
                  config-llm))
  (require module))

(config-path-set my/exec-paths)
(config-cache-set my/cache-dir)
(config-ui-set my/font)
(config-ui-document-set my/document-modes my/document-fill-column)
(config-dired-set)
(config-evil-set)
(config-dashboard-set my/dashboard-items my/dashboard-widgets my/dashboard-title-height)
(config-shortcut-set my/leader my/shortcuts my/mode-shortcuts)
(config-completion-set my/completion-count my/completion-keys)
(config-project-set my/project-list-file my/project-markers my/project-switch-command)
(config-theme-set my/themes)
(config-theme-faces-set my/theme-faces)
(config-statusline-set)
(config-lsp-set my/lsp-servers my/lsp-keys)
(config-org-set my/org-headline-bullets my/org-item-bullets my/org-key-theme
                my/org-image-width)
(config-org-notebook-set my/jupyter-header-args my/jupyter-resource-dir)
(config-diagram-set my/diagram-backends #'config-theme-appearance)
(config-open-set my/external-open-extensions)
(config-sync-set)
(config-org-diagram-set)
(config-markdown-set)
(config-markdown-view-set my/font)
(config-notes-set my/notes-dir my/notes-keywords my/notes-quick)
(config-agenda-set (expand-file-name my/task-dir my/notes-dir))
(config-latex-set my/latex-pdf-process)
(config-llm-set my/llm-endpoint my/llm-model my/llm-options my/llm-actions my/llm-say)
(put 'dired-find-alternate-file 'disabled nil)

;; Wide org tables: truncate rather than wrap, so column shrinking works
;; (C-c C-c on a table with a <n> width cookie; C-c TAB toggles a column).
;; Make sure nothing (e.g. visual-line-mode) wraps table rows mid-cell:
;; truncate long lines instead.  org-startup-truncated is t in config-org.el.
(setq org-startup-align-all-tables t)

(defun my/org-no-wrap ()
  "Truncate long lines in org instead of wrapping them."
  (visual-line-mode -1)
  (setq-local truncate-lines t
              word-wrap nil))

(add-hook 'org-mode-hook #'my/org-no-wrap 90)
