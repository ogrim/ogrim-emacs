;; -*- lexical-binding: t; -*-

;;;;;;;;;;;;;;
;; org-mode ;;
;;;;;;;;;;;;;;

(defvar my/timetable "
| timestamp | timer dag | timer aktivitet | aktivitet |
|-----------+-----------+-----------------+-----------|
|           |           |                 |           |
|           |           |                 |           |
|           |           |                 |           |
|           |           |                 |           |
|           |           |                 |           |
|           |           |                 |           |
| sum       |           |                 |           |
#+TBLFM: @8$2=vsum(@2$2..@7$2)::@8$3=vsum(@2$3..@7$3)::@8$4=@8$2-2.5")

(defun my/insert-timetable ()
  (interactive)
  (insert my/timetable))

(defun my/timestamp-range-hours ()
  "Return hours spanned by the timestamp range at point.
Handles both <a>--<b> ranges and <date HH:MM-HH:MM>."
  (let ((ts (org-element-context)))
    (unless (eq (org-element-type ts) 'timestamp)
      (user-error "Not on a timestamp"))
    (/ (float-time (time-subtract (org-timestamp-to-time ts t)
                                  (org-timestamp-to-time ts)))
       3600.0)))

(defun my/timerange-insert-hours (&optional lunch)
  "Write hours of the range at point into the next table field.
With prefix arg LUNCH, subtract 0.5 h."
  (interactive "P")
  (let ((hours (- (my/timestamp-range-hours) (if lunch 0.5 0))))
    (org-table-next-field)
    (org-table-get-field nil (format " %.2f " hours))
    (org-table-next-field)))

(defun my/timerange-insert-hours-minus-lunch ()
  (interactive)
  (my/timerange-insert-hours t))

(defun my/org-agenda-skip-unless-tags (tags)
  "Agenda skip function: skip entries lacking all of TAGS (inherited count)."
  (unless (seq-intersection tags (org-get-tags))
    (or (outline-next-heading) (point-max))))
 
(defun my/unfill-paragraph ()
  (interactive)
  (let ((fill-column most-positive-fixnum))
    (fill-paragraph nil)))
 
(defun my/unfill-region (beg end)
  (interactive "r")
  (let ((fill-column most-positive-fixnum))
    (fill-region beg end nil)))

;;;;;;;;;;;;;;;;;

(use-package org
  :straight (:type built-in)
  :bind (:map org-mode-map
         ("C-c w" . my/insert-week-number)
         ("C-c h" . my/timerange-insert-hours)
         ("C-c j" . my/timerange-insert-hours-minus-lunch)
         ("C-c t" . my/insert-timetable)
         ("M-Q"   . my/unfill-paragraph)
         ("C-M-i" . completion-at-point))
  :custom
  (org-directory (my/path-in-home "work/org"))
  (org-agenda-files (list (my/path-in-home "work/org/notes.org")))
  (org-todo-keywords '((sequence "TODO" "DONE")))
  (org-tag-alist '(("telefon" . ?t) ("epost" . ?e) ("hjemma" . ?h) ("data" . ?d)))
  (org-log-done 'time)
  (org-return-follows-link t)
  (org-indent-mode-turns-on-hiding-stars nil)
  (org-agenda-start-on-weekday 1))

                                        ;(setq org-log-done t)

(use-package calendar
  :straight (:type built-in)
  :custom (calendar-week-start-day 1))


(use-package org-tempo
  :straight nil
  :after org)

(use-package org-roam
  :straight t
  :ensure t
  :custom
  (org-roam-directory (my/path-in-home "work/org/roam-notes"))
  (org-roam-completion-everywhere nil)
  :bind (("C-c n l" . org-roam-buffer-toggle)
         ("C-c n f" . org-roam-node-find)
         ("C-c n i" . org-roam-node-insert))
  :config
  ;(org-roam-setup)
  (org-roam-db-autosync-mode)
;  (setq org-roam-db-update-on-save t)
  (setq org-link-shell-confirm-function 'my/confirm-with-enter)
  (org-link-set-parameters
   "explorer"
   :follow (lambda (path)
             (cond
              ((eq system-type 'windows-nt)
               (w32-shell-execute "open" path))
              ((eq system-type 'gnu/linux)
               (start-process "xdg-open" nil "xdg-open" path))
              (t
               (error "Unsupported system: %S" system-type)))))
  )
