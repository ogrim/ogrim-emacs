;; -*- lexical-binding: t; -*-

(defun my/cape-prog ()
  (add-hook 'completion-at-point-functions #'cape-keyword nil t))

(defun my/cape-org ()
  (add-hook 'completion-at-point-functions #'cape-elisp-block nil t))

(use-package cape
  :straight t
  :init
  (defalias 'my/cape-words (cape-capf-super #'cape-dabbrev #'cape-dict))
  ;; cape-file only triggers on path-like input, so it can go first
  (add-hook 'completion-at-point-functions #'cape-file 10)
  (add-hook 'completion-at-point-functions #'my/cape-words 20)
  (add-hook 'prog-mode-hook #'my/cape-prog)
  (add-hook 'org-mode-hook  #'my/cape-org))

