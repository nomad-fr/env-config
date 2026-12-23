;; mu4e : begin

(require 'mu4e)

(global-set-key [f9] 'mu4e)

(add-to-list 'load-path "~/VersionControl/GitHub/mu4e-overview/mu4e-overview.el")

;; send mail using postfix
(setq send-mail-function 'sendmail-send-it)
(setq message-send-mail-function 'message-send-mail-with-sendmail)

(setq mu4e-maildirs (expand-file-name "~/.localsyncmail/"))

;; Bookmarks configuration
(setq mu4e-bookmarks
      `(
	( :name "Today NOT List"
          :query "date:today..now AND NOT maildir:/neuronfarm/IPGP/Listes/*"
	  :key ?t)
	( :name "Today List"
          :query "date:today..now AND maildir:/neuronfarm/IPGP/Listes/*"
	  :key ?b)
	( :name "All Till 4w NOT List"
          :query "date:4w..now AND NOT maildir:/neuronfarm/IPGP/Listes/*"
	  :key ?e)
	( :name  "Drafts     : NeuronFarm"
	  :query "flag:draft and maildir:/neuronfarm/Drafts/"
	  :key   ?d)
        ( :name "Drafts     : CNRS"
          :query "maildir:/cnrs/Brouillons"
          :key   ?D)
	( :name  "NeuronFarm :   Inbox"
	  :query "maildir:/neuronfarm/Inbox"
	  :key   ?i)
	( :name  "IPGP       : ~ Inbox"
	  :query "maildir:/neuronfarm/IPGP"
	  :key   ?I)
        ( :name "CNRS       :   Inbox"
          :query "maildir:/cnrs/Inbox"
          :key   ?C)   ;; <-- Supprime l'espace avant ?C
	( :name  "Proxmox-VE"
	  :query "maildir:/neuronfarm/IPGP/Proxmox-VE"
	  :key   ?V)
	( :name  "GLPI-Hotline"
	  :query "maildir:/neuronfarm/IPGP/GLPI-Hotline"
	  :key   ?H)
	( :name  "Flagged"
	  :query "flag:flagged"
	  :key   ?f)
	( :name  "Spams"
	  :query "maildir:/neuronfarm/Spams"
	  :key   ?S)
	( :name "IPGP   : last 7 days"
	  :query "maildir:/neuronfarm/IPGP AND date:7d..now"
	  :key ?l)
	( :name  "IPGP   : 2 month old till last week"
	  :query "maildir:/neuronfarm/IPGP and date:2m..1w"
	  :key   ?L)
	( :name "List   : * till last week"
          :query "date:today..1w AND maildir:/neuronfarm/IPGP/Listes/*"
	  :key ?T)	
	( :name  "List   : * all of them"
		 :query "maildir:/neuronfarm/IPGP/Listes/*"
		 :key   ?g)
	( :name  "List   : ASR"
		 :query "maildir:/neuronfarm/IPGP/Listes/ASR"
		 :key   ?a)
	( :name  "List   : Respire"
	  :query "maildir:/neuronfarm/IPGP/Listes/Respire"
	  :key   ?r)
	( :name  "List   : Respire Copile"
	  :query "maildir:/neuronfarm/IPGP/Listes/Respire/copil"
	  :key   ?R)
	( :name  "List   : stockage"
	  :query "maildir:/neuronfarm/IPGP/Listes/stockage"
	  :key   ?c)
	( :name  "List   : Proxmox"
	  :query "maildir:/neuronfarm/IPGP/Listes/Proxmox"
	  :key   ?p)	
	( :name  "List   : ceph"
	  :query "maildir:/neuronfarm/IPGP/Listes/Ceph"
	  :key   ?w)	
	( :name  "List   : CEPH-users"
	  :query "maildir:/neuronfarm/IPGP/Listes/CEPH-users"
	  :key   ?s)
	( :name  "List   : hackers"
		 :query "maildir:/neuronfarm/IPGP/Listes/hackesr"
		 :key   ?h)			
	( :name  "List   : GT-ZFS"
	  :query "maildir:/neuronfarm/IPGP/Listes/GT-ZFS"
	  :key   ?z)
	( :name  "List   : GT-Proxmox"
	  :query "maildir:/neuronfarm/IPGP/Listes/proxmox-gt"
	  :key   ?P)			
	( :name  "List   : FreeBSD bugs"
	  :query "maildir:/neuronfarm/IPGP/Listes/FreeBSD/bugs"
	  :key   ?B)
	( :name  "List   : FreeBSD fs"
	  :query "maildir:/neuronfarm/IPGP/Listes/FreeBSD/fs"
	  :key   ?F)	
	( :name  "Unread : NOT list folder"
		 :query "flag:unread NOT maildir:/neuronfarm/IPGP/Listes/*"
		 :key   ?U)
	( :name "Unread : All list messages"
		:query "flag:unread AND maildir:/neuronfarm/IPGP/Listes/*"
	  :key ?v)			
	( :name "Unread : All messages"
		:query "flag:unread AND NOT flag:trashed"
	  :key ?u)			
      ))
      
;; rename file when moving them
(setq mu4e-change-filenames-when-moving t)

;; compose messages in a separate frame
(setq mu4e-compose-in-new-frame t)

;; mu4e seems to remove myself from the Cc:-list
;; how can I prevent that?
(setq mu4e-compose-keep-self-cc t)

;; default singature
;;(setq message-signature-file "~/.emacs.d/.signature.neuronfarm") ; put your signature in this file

; get mail
;; (setq mu4e-get-mail-command "mbsync -c ~/.emacs.d/.mbsyncrc neuronfarm"
;;       mu4e-html2text-command "w3m -T text/html"
;;       mu4e-update-interval 120
;;       mu4e-headers-auto-update t
;;       ;; mu4e-compose-signature-auto-include nil
;;       )

(setq mu4e-get-mail-command "mbsync -c ~/.emacs.d/.mbsyncrc neuronfarm; mbsync -c ~/.emacs.d/.mbsyncrc cnrs"
      mu4e-html2text-command "w3m -T text/html"
      mu4e-update-interval 120
      mu4e-headers-auto-update t
      ;; mu4e-compose-signature-auto-include nil
      )

;; enable inline images
(setq mu4e-view-show-images t)
(when (fboundp 'imagemagick-register-types)
  (imagemagick-register-types))

;;; SMTP
(setq sendmail-program "msmtp")
(setq message-send-mail-function 'smtpmail-send-it)

(setq smtpmail-debug-info t
      smtpmail-debug-verb t)

;; mu4e contexts
;; mu4e contexts
(setq mu4e-contexts
      `( ,(make-mu4e-context
           :name "NeuronFarm"
           :enter-func (lambda () (mu4e-message "Entering NeuronFarm context"))
           :leave-func (lambda () (mu4e-message "Leaving NeuronFarm context"))
           :match-func (lambda (msg)
                         (when msg
                           (mu4e-message-contact-field-matches msg :to "nomad@neuronfarm.net")))
           :vars '((user-mail-address . "nomad@neuronfarm.net")
                   (user-full-name . "Michel Le Cocq")
                   (smtpmail-smtp-server . "mail.neuronfarm.net")
                   (smtpmail-smtp-service . 587)
                   (smtpmail-stream-type . starttls)
                   (smtpmail-smtp-user . "nomad@neuronfarm.net")
                   (starttls-gnutls-program "gnutls-cli")
                   (smtpmail-use-gnutls t)
                   (mu4e-inbox-folder . "/neuronfarm/Inbox")
                   (mu4e-drafts-folder . "/neuronfarm/Drafts")
                   (mu4e-sent-folder . "/neuronfarm/Inbox")
                   (mu4e-trash-folder . "/neuronfarm/Trash"))
	   )

  
,(make-mu4e-context
           :name "IPGP"
           :enter-func (lambda () (mu4e-message "Switch to the IPGP context"))
           :match-func (lambda (msg)
                         (when msg
                           (string-match-p "/neuronfarm/IPGP" (mu4e-message-field msg :maildir))))
           :vars '((user-mail-address . "lecocq@ipgp.fr")
                   (user-full-name . "Michel Le Cocq")
                   (send-mail-function . smtpmail-send-it)
                   (smtpmail-auth-credentials . "~/.authinfo")
                   (smtpmail-smtp-user . "lecocq")
                   (smtpmail-smtp-server . "smtps.ipgp.fr")
                   (smtpmail-smtp-service . 465)
                   (smtpmail-stream-type . ssl)
                   (mu4e-sent-folder . "/neuronfarm/IPGP")))

,(make-mu4e-context
           :name "HOTLINE-IPGP"
           :enter-func (lambda () (mu4e-message "Switch to the HOTLINE-IPGP context"))
           :match-func (lambda (msg)
                         (when msg
                           (string-match-p "/neuronfarm/IPGP" (mu4e-message-field msg :maildir))))
           :vars '((user-mail-address . "hotline@ipgp.fr")
                   (user-full-name . "Service Informatique IPGP")
                   (send-mail-function . smtpmail-send-it)
                   (smtpmail-auth-credentials . "~/.authinfo")
                   (smtpmail-smtp-user . "lecocq")
                   (smtpmail-smtp-server . "smtps.ipgp.fr")
                   (smtpmail-smtp-service . 465)
                   (smtpmail-stream-type . ssl)
                   (mu4e-sent-folder . "/neuronfarm/IPGP")))

,(make-mu4e-context
           :name "CNRS"
           :enter-func (lambda () (mu4e-message "Switch to the CNRS context"))
           :match-func (lambda (msg)
                         (when msg
                           (string-match-p "/cnrs" (mu4e-message-field msg :maildir))))
           :vars '((user-mail-address . "michel.lecocq@cnrs.fr")
                   (user-full-name . "Michel Le Cocq")
                   (send-mail-function . smtpmail-send-it)
                   (smtpmail-smtp-server . "smtp.cnrs.fr")
                   (smtpmail-smtp-service . 465)
                   (smtpmail-stream-type . ssl)
                   (smtpmail-smtp-user . "michel.le-cocq@ods.services")
                   (smtpmail-auth-credentials . "~/.authinfo")
                   (mu4e-inbox-folder . "/cnrs/Inbox")
                   (mu4e-drafts-folder . "/cnrs/Brouillons")
                   (mu4e-sent-folder . "/cnrs/Inbox")
                   (mu4e-trash-folder . "/cnrs/Éléments supprimés")))

	 ))

;; don't keep message buffers around
(setq message-kill-buffer-on-exit t)
(setq mu4e-attachment-dir  "~/Downloads")

;; function that checks to, cc and bcc fields
(defun cpb-mu4e-is-message-to (msg rx)
  "Check if to, cc or bcc field in MSG has any address in RX."
  (or (mu4e-message-contact-field-matches msg :to rx)
      (mu4e-message-contact-field-matches msg :cc rx)
      (mu4e-message-contact-field-matches msg :bcc rx)))

;; default identity
(setq user-mail-address "nomad@neuronfarm.net"
      user-full-name  "Michel Le Cocq")

;; don't save message to Sent Messages, IMAP takes care of this
(setq mu4e-sent-messages-behavior 'delete)

(setq message-ignored-mail-headers "^Date:")

;; add Bcc/Cc based on context
(defun my-do-compose-stuff ()
  "My settings for message composition."
  (set-fill-column 72)
  (flycheck-mode)
  (flyspell-mode))

(add-hook 'mu4e-compose-mode-hook
  (lambda ()
    (let* ((ctx (mu4e-context-current))
           (name (if ctx (mu4e-context-name ctx))))
      (when name
        (cond
         ((string= name "NeuronFarm")
          (save-excursion (message-add-header "Bcc: nomad@neuronfarm.net\n")))
         ((string= name "IPGP")
          (save-excursion (message-add-header "Bcc: lecocq@ipgp.fr\n")))
         ((string= name "CNRS")
          (save-excursion (message-add-header "Bcc: michel.lecocq@cnrs.fr\n")))	 
         ((string= name "HOTLINE-IPGP")
          (save-excursion (message-add-header "Cc: hotline@ipgp.fr\nBcc: lecocq@ipgp.fr\n"))))
      (my-do-compose-stuff)))))

(defun my-mu4e-choose-signature ()
  "Insert one of a number of sigs"
  (interactive)
  (let ((message-signature
          (mu4e-read-option "Signature:"
            '(("pro" .
	       (concat
"Michel LE COCQ : CNRS : UMR7154 - UAR 3454\n"		
"IPGP : Institut de Physique du Globe de Paris\n"
"RSI  : Responsable Service Informatique\n"
"Tél  : +33 (0)6 26 56 15 61\n"))
            ("maison" .
	       (concat
"Michel Le Cocq | 06 16 25 43 24\n"
"45 bis Boulevard des Muriers\n"
"94210 La Varenne Saint Hilaire\n"))
               ("full-short" .
		"Michel Le Cocq\n")
               ("short" .
		"Michel Le Cocq\n")
               ("really-short" .
		"M\n")
               ("HOTLINE-IPGP" .
		"Service Informatique IPGP\n")	      	       	       
	       ))))
    (save-restriction
      (narrow-to-region (point) (point))
      (message-insert-signature))
  ))

(add-hook 'mu4e-compose-mode-hook
          (lambda () (local-set-key (kbd "C-c C-w") #'my-mu4e-choose-signature)))
 
;; open message in browser
(add-to-list 'mu4e-view-actions '("ViewInBrowser" . mu4e-action-view-in-browser) t)
(add-to-list 'mu4e-view-actions '("browse message" . mu4e-action-view-in-browser))

;; indexing configuration
(setq
  mu4e-index-cleanup nil      ;; don't do a full cleanup check
  mu4e-index-lazy-check nil)  ;; consider up-to-date dirs

;; mu4e-thread-folding
(load-user-file "mu4e-thread-folding.el")
(require 'mu4e-thread-folding)

(defcustom mu4e-thread-folding-root-unfolded-prefix-string
  "▾"
  "Prefix for the root node thread when it is unfolded."
  :type 'string
  :group 'mu4e-thread-folding)

(defcustom mu4e-thread-folding-root-folded-prefix-string
  "▸"
  "Prefix for the root node (when folded)"
  :type 'string
  :group 'mu4e-thread-folding)


(mu4e-thread-folding-mode t)

(add-to-list 'mu4e-header-info-custom
             '(:empty . (:name "Empty"
                         :function (lambda (msg) ""))))

(add-to-list 'mu4e-header-info-custom
  '(:recipnum .
     ( :name "Number of recipients"  ;; long name, as seen in the message-view
       :shortname "Recip#"           ;; short name, as seen in the headers view
       :help "Number of recipients for this message" ;; tooltip
       :function (lambda (msg)
          (format "%d"
            (+ (length (mu4e-message-field msg :to))
               (length (mu4e-message-field msg :cc))))))))

(setq mu4e-headers-fields '(			    
			    (:empty         .    0)
                            (:human-date    .   10)
			    (:flags         .    6)
			    (:recipnum      .    6)
			    (:mailing-list  .   12)
                            (:from-or-to    .   22)
			    (:thread-subject       .   100)
			    (:maildir       .   50)
			    ))

(define-key mu4e-headers-mode-map (kbd "<tab>")     'mu4e-headers-toggle-at-point)
(define-key mu4e-headers-mode-map (kbd "<left>")    'mu4e-headers-fold-at-point)
(define-key mu4e-headers-mode-map (kbd "y")  'mu4e-headers-fold-all)
(define-key mu4e-headers-mode-map (kbd "<right>")   'mu4e-headers-unfold-at-point)
(define-key mu4e-headers-mode-map (kbd "Y") 'mu4e-headers-unfold-all)

;; contact filter processor
(defun my-contact-processor (contact)
  (cond
    ((string-match-p "lemarchand@ipgp.fr" contact) nil)
    ((string-match-p "informaticien@ipgp.fr" contact) nil)   
    ((string-match-p "noreply" contact) nil)
    (t contact)))

(setq mu4e-contact-process-function 'my-contact-processor)
