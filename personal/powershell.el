;; -*- lexical-binding: t; -*-

(use-package powershell
  :straight (powershell :type git :host github :repo "jschaf/powershell.el")
  :mode (("\\.ps1\\'"  . powershell-mode)
         ("\\.psm1\\'" . powershell-mode)
         ("\\.psd1\\'" . powershell-mode)))
