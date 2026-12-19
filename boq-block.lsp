(defun c:BOQ-Block ( / *error* all fil idx lst tmp xrf filenm file )
  ;; Error handler
  (defun *error* ( msg )
    (if (and msg (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")))
      (princ (strcat "\nError: " msg))
    )
    (princ)
  )

  ;; Filter out Xrefs
  (while (setq tmp (tblnext "block" (null tmp)))
    (if (= 4 (logand 4 (cdr (assoc 70 tmp))))
      (setq xrf (vl-list* "," (cdr (assoc 2 tmp)) xrf))
    )
  )
  (if xrf
    (setq fil (list '(0 . "INSERT") '(-4 . "<NOT") (cons 2 (apply 'strcat (cdr xrf))) '(-4 . "NOT>")))
    (setq fil '((0 . "INSERT")))
  )

  ;; Select all matching blocks
  (setq all (ssget fil))
  (if (null all)
    (progn
      (alert "No blocks found.")
      (*error* nil)
    )
  )

  ;; Count blocks
  (repeat (setq idx (sslength all))
    (setq lst (count:assoc++ (count:effectivename (ssname all (setq idx (1- idx)))) lst))
  )

  ;; Sort list alphabetically
  (setq lst (vl-sort lst '(lambda (a b) (< (strcase (car a)) (strcase (car b))))))

  ;; Ask user for CSV export path
  (setq filenm (getfiled "Select CSV file to save" "output.csv" "csv" 1))
  (if filenm
    (progn
      (setq file (open filenm "w"))
      (write-line "Block Name,Count" file)
      (foreach itm lst
        (write-line (strcat "\"" (car itm) "\"," (itoa (cdr itm))) file)
      )
      (close file)
      (princ (strcat "\nBlock count saved to CSV: " filenm))
    )
  )

  (*error* nil)
  (princ)
)

(defun count:effectivename ( ent / blk rep )
    (if (wcmatch (setq blk (cdr (assoc 2 (entget ent)))) "`**")
        (if
            (and
                (setq rep
                    (cdadr
                        (assoc -3
                            (entget
                                (cdr
                                    (assoc 330
                                        (entget (tblobjname "block" blk))
                                    )
                                )
                               '("AcDbBlockRepBTag")
                            )
                        )
                    )
                )
                (setq rep (handent (cdr (assoc 1005 rep))))
            )
            (setq blk (cdr (assoc 2 (entget rep))))
        )
    )
    blk
)

(defun count:assoc++ ( key lst / itm )
    (if (setq itm (assoc key lst))
        (subst (cons key (1+ (cdr itm))) itm lst)
        (cons (cons key 1) lst)
    )
)