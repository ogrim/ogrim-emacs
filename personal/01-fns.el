;; -*- lexical-binding: t; -*-

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Functions
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun first (list) (car list))
(defun second (list) (car (cdr list)))

(defun my-next-sentence ()
  (interactive)
  (re-search-forward "[.?!]")
  (if (looking-at "[    \n]+[A-Z]\\|\\\\")
      nil
    (my-next-sentence)))

(defun my-last-sentence ()
  (interactive)
  (re-search-backward "[.?!][   \n]+[A-Z]\\|\\.\\\\" nil t)
  (forward-char))

(defun turn-on-linum ()
  (unless (minibufferp)
    (linum-mode 1)))

(defun ukenummer ()
  (interactive)
  (insert (format-time-string "%V")))

(defun my/insert-week-number ()
  "Insert current ISO week number."
  (interactive)
  (insert (format-time-string "%V")))

(setq utf-translate-cjk-mode nil) ; disable CJK coding/encoding (Chinese/Japanese/Korean characters)
(set-language-environment 'utf-8)
(setq locale-coding-system 'utf-8)
(set-default-coding-systems 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-selection-coding-system 'utf-8)
(prefer-coding-system 'utf-8)
;(set-clipboard-coding-system 'utf-16le-dos)
(setq x-select-request-type '(UTF8_STRING COMPOUND_TEXT TEXT STRING))

(defun my/remove-dos-eol ()
  "Do not show ^M in files containing mixed UNIX and DOS line endings."
  (interactive)
  (setq buffer-display-table (make-display-table))
  (aset buffer-display-table ?\^M []))

(defun my/reload-and-remove-dos ()
  (interactive)
  (revert-buffer t t)
  (my/remove-dos-eol))

(defun my/search-selection (beg end)
  "search for selected text"
  (interactive "r")
  (let ((selection (buffer-substring-no-properties beg end)))
    (deactivate-mark)
    (swiper selection)))

(defun mp-toggle-window-dedication ()
  "Toggles window dedication in the selected window."
  (interactive)
  (set-window-dedicated-p (selected-window)
     (not (window-dedicated-p (selected-window)))))

(defun copy-file-path ()
  (interactive)
  (kill-new (buffer-file-name)))
;(global-set-key (kbd "C-c p") 'copy-file-path)

(defun my/kr (n)
  "Format N with space as thousands separator: 27022 -> \"27 022\"."
  (let ((s (number-to-string n)))
    (while (string-match "\\(.*[0-9]\\)\\([0-9][0-9][0-9]\\)" s)
      (setq s (replace-match "\\1 \\2" t nil s)))
    s))

(defun my/num (s)
  "Parse a field that may contain spaces: \"1 190\" -> 1190."
  (string-to-number (replace-regexp-in-string " " "" s)))

(defconst my/home
  (if (eq system-type 'windows-nt)
      (getenv "USERPROFILE")
    (or (getenv "HOME") "~")
))

(defun my/path-in-home (rel)
  (expand-file-name rel (file-name-as-directory my/home)))

(defun my/confirm-with-enter (prompt)
  "Confirm with Enter (default yes) or y/n (immediate)."
  (let* ((prompt-text (concat prompt " (Y/n): "))
         (char (read-char prompt-text)))
    (cond
     ((or (= char ?\r)   ; Return/Enter
          (= char ?\n)   ; Newline
          (= char ?y)
          (= char ?Y))
      (message "%sYes" prompt-text)
      t)
     ((or (= char ?n)
          (= char ?N))
      (message "%sNo" prompt-text)
      nil)
     (t
      (message "%sInvalid input, treating as No" prompt-text)
      nil))))
