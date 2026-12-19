;; (defun c:count ( / *error* all fil idx ins lst row sel tab tmp xrf )

;;     ;; Error handler
;;     (defun *error* ( msg )
;;         (count:endundo (count:acdoc))
;;         (if (and msg (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")))
;;             (princ (strcat "\nError: " msg))
;;         )
;;         (princ)
;;     )

;;     ;; Start undo mark
;;     (count:startundo (count:acdoc))

;;     ;; Check if current layer is locked
;;     (if (= 4 (logand 4 (cdr (assoc 70 (tblsearch "layer" (getvar 'clayer))))))
;;         (progn
;;             (alert "Please unlock the current layer before using this program.")
;;             (*error* nil)
;;         )
;;     )

;;     ;; Filter out xrefs
;;     (while (setq tmp (tblnext "block" (null tmp)))
;;         (if (= 4 (logand 4 (cdr (assoc 70 tmp))))
;;             (setq xrf (vl-list* "," (cdr (assoc 2 tmp)) xrf))
;;         )
;;     )
;;     (if xrf
;;         (setq fil (list '(0 . "INSERT") '(-4 . "<NOT") (cons 2 (apply 'strcat (cdr xrf))) '(-4 . "NOT>")))
;;         (setq fil '((0 . "INSERT")))
;;     )

;;     ;; Get block selection
;;     (setvar 'nomutt 1)
;;     (princ "\nSelect blocks to count <all>: ")
;;     (setq all (ssget "_X" fil))
;;     (setq sel
;;         (cond
;;             (   (null (setq sel (vl-catch-all-apply 'ssget (list fil))))
;;                 all
;;             )
;;             (   (null (vl-catch-all-error-p sel))
;;                 sel
;;             )
;;         )
;;     )
;;     (setvar 'nomutt 0)

;;     ;; Check if selection is valid
;;     (if (null sel)
;;         (progn
;;             (alert "No blocks were selected.")
;;             (*error* nil)
;;         )
;;     )

;;     ;; Count blocks
;;     (repeat (setq idx (sslength sel))
;;         (setq lst (count:assoc++ (count:effectivename (ssname sel (setq idx (1- idx)))) lst))
;;     )

;;     ;; Sort by block name ascending
;;     (setq lst (vl-sort lst '(lambda ( a b ) (< (strcase (car a)) (strcase (car b))))))

;;     ;; Get table insertion point
;;     (if (null (setq ins (getpoint "\nSpecify point for table: ")))
;;         (*error* "User cancelled")
;;     )

;;     ;; Create table with 3 columns
;;     (setq tab
;;         (vla-addtable
;;             (vlax-get-property (count:acdoc) (if (= 1 (getvar 'cvport)) 'paperspace 'modelspace))
;;             (vlax-3D-point (trans ins 1 0))
;;             (+ (length lst) 1)  ; Header + data rows
;;             3                   ; Columns: Preview, Block Name, and Count
;;             (* 2.5 (getvar 'textsize))  ; Row height
;;             (* 20.0 (getvar 'textsize)) ; Column width
;;         )
;;     )

;;     ;; Set table style
;;     (vla-put-stylename tab (getvar 'ctablestyle))

;;     ;; Set header
;;     (vla-settext tab 0 0 "Preview")
;;     (vla-settext tab 0 1 "Block Name")
;;     (vla-settext tab 0 2 "Count")

;;     ;; Populate table
;;     (setq row 1)
;;     (foreach itm lst
;;         (count:setblocktablerecord tab row 0 (car itm))  ; Preview
;;         (vla-settext tab row 1 (car itm))                ; Block name
;;         (vla-settext tab row 2 (itoa (cdr itm)))         ; Count
;;         (setq row (1+ row))
;;     )

;;     ;; Clean up
;;     (*error* nil)
;;     (princ)
;; )

;; ;; Helper Functions

;; Increment association list counter
(defun count:assoc++ ( key lst / itm )
    (if (setq itm (assoc key lst))
        (subst (cons key (1+ (cdr itm))) itm lst)
        (cons (cons key 1) lst)
    )
)

;; Get effective block name (handles dynamic blocks)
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

;; Start undo mark
(defun count:startundo ( doc )
    (count:endundo doc)
    (vla-startundomark doc)
)

;; End undo mark
(defun count:endundo ( doc )
    (while (= 8 (logand 8 (getvar 'undoctl)))
        (vla-endundomark doc)
    )
)

;; Get active document
(defun count:acdoc nil
    (eval (list 'defun 'count:acdoc 'nil (vla-get-activedocument (vlax-get-acad-object))))
    (count:acdoc)
)

;; Get object ID
(defun count:objectid ( obj )
    (if (vlax-method-applicable-p obj 'getobjectidstring)
        (vla-getobjectidstring (vla-get-utility (count:acdoc)) obj :vlax-false)
        (vla-get-objectid obj)
    )
)

;; Set block table record
(defun count:setblocktablerecord ( tab row col blkname )
    (if (vlax-method-applicable-p tab 'setblocktablerecordid)
        (vla-setblocktablerecordid tab row col (count:objectid (vla-item (vla-get-blocks (count:acdoc)) blkname)) :vlax-true)
        (princ "\nMethod not applicable.")
    )
)

;; Load ActiveX automation
(vl-load-com)
(princ)



;; working version
(defun c:count ( / *error* all fil idx ins lst row sel tab tmp xrf textheight )

    ;; Error handler
    (defun *error* ( msg )
        (count:endundo (count:acdoc))
        (if (and msg (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")))
            (princ (strcat "\nError: " msg))
        )
        (princ)
    )

    ;; Start undo mark
    (count:startundo (count:acdoc))

    ;; Check if current layer is locked
    (if (= 4 (logand 4 (cdr (assoc 70 (tblsearch "layer" (getvar 'clayer))))))
        (progn
            (alert "Please unlock the current layer before using this program.")
            (*error* nil)
        )
    )

    ;; Filter out xrefs
    (while (setq tmp (tblnext "block" (null tmp)))
        (if (= 4 (logand 4 (cdr (assoc 70 tmp))))
            (setq xrf (vl-list* "," (cdr (assoc 2 tmp)) xrf))
        )
    )
    (if xrf
        (setq fil (list '(0 . "INSERT") '(-4 . "<NOT") (cons 2 (apply 'strcat (cdr xrf))) '(-4 . "NOT>")))
        (setq fil '((0 . "INSERT")))
    )

    ;; Get block selection
    (setvar 'nomutt 1)
    (princ "\nSelect blocks to count <all>: ")
    (setq all (ssget "_X" fil))
    (setq sel
        (cond
            (   (null (setq sel (vl-catch-all-apply 'ssget (list fil))))
                all
            )
            (   (null (vl-catch-all-error-p sel))
                sel
            )
        )
    )
    (setvar 'nomutt 0)

    ;; Check if selection is valid
    (if (null sel)
        (progn
            (alert "No blocks were selected.")
            (*error* nil)
        )
    )

    ;; Count blocks
    (repeat (setq idx (sslength sel))
        (setq lst (count:assoc++ (count:effectivename (ssname sel (setq idx (1- idx)))) lst))
    )

    ;; Sort by block name ascending
    (setq lst (vl-sort lst '(lambda ( a b ) (< (strcase (car a)) (strcase (car b))))))

    ;; Prompt for text height
    (setq textheight (getreal (strcat "\nSpecify text height <" (rtos (getvar 'textsize)) ">: ")))
    (if (null textheight)
        (setq textheight (getvar 'textsize))
    )

    ;; Get table insertion point
    (if (null (setq ins (getpoint "\nSpecify point for table: ")))
        (*error* "User cancelled")
    )

    ;; Create table with 3 columns
    (setq tab
        (vla-addtable
            (vlax-get-property (count:acdoc) (if (= 1 (getvar 'cvport)) 'paperspace 'modelspace))
            (vlax-3D-point (trans ins 1 0))
            (+ (length lst) 1)  ; Header + data rows
            3                   ; Columns: Preview, Block Name, and Count
            (* 2.5 textheight)  ; Row height
            (* 20.0 textheight) ; Column width
        )
    )

    ;; Set table style
    (vla-put-stylename tab (getvar 'ctablestyle))

    ;; Set header
    (vla-settext tab 0 0 "Block Preview")
    (vla-setcelltextheight tab 0 0 textheight)
    (vla-settext tab 1 0 "Preview")
    (vla-setcelltextheight tab 1 0 textheight)
    (vla-settext tab 1 1 "Block Name")
    (vla-setcelltextheight tab 1 1 textheight)
    (vla-settext tab 1 2 "Count")
    (vla-setcelltextheight tab 1 2 textheight)

    ;; Populate table
    (setq row 2)
    (foreach itm lst
        (count:setblocktablerecord tab row 0 (car itm))  ; Preview
        (vla-settext tab row 1 (car itm))                ; Block name
        (vla-setcelltextheight tab row 1 textheight)
        (vla-settext tab row 2 (itoa (cdr itm)))         ; Count
        (vla-setcelltextheight tab row 2 textheight)
        (setq row (1+ row))
    )

    ;; Clean up
    (*error* nil)
    (princ)
)



;; (defun c:count ( / *error* all fil idx ins lst row sel tab tmp xrf textheight filenm file )

;;     ;; Error handler
;;     (defun *error* ( msg )
;;         (count:endundo (count:acdoc))
;;         (if (and msg (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")))
;;             (princ (strcat "\nError: " msg))
;;         )
;;         (princ)
;;     )

;;     ;; Start undo mark
;;     (count:startundo (count:acdoc))

;;     ;; Check if current layer is locked
;;     (if (= 4 (logand 4 (cdr (assoc 70 (tblsearch "layer" (getvar 'clayer)))))) 
;;         (progn
;;             (alert "Please unlock the current layer before using this program.")
;;             (*error* nil)
;;         )
;;     )

;;     ;; Filter out xrefs
;;     (while (setq tmp (tblnext "block" (null tmp)))
;;         (if (= 4 (logand 4 (cdr (assoc 70 tmp))))
;;             (setq xrf (vl-list* "," (cdr (assoc 2 tmp)) xrf))
;;         )
;;     )
;;     (if xrf
;;         (setq fil (list '(0 . "INSERT") '(-4 . "<NOT") (cons 2 (apply 'strcat (cdr xrf))) '(-4 . "NOT>")))
;;         (setq fil '((0 . "INSERT")))
;;     )

;;     ;; Get block selection
;;     (setvar 'nomutt 1)
;;     (princ "\nSelect blocks to count <all>: ")
;;     (setq all (ssget "_X" fil))
;;     (setq sel
;;         (cond
;;             (   (null (setq sel (vl-catch-all-apply 'ssget (list fil))))
;;                 all
;;             )
;;             (   (null (vl-catch-all-error-p sel))
;;                 sel
;;             )
;;         )
;;     )
;;     (setvar 'nomutt 0)

;;     ;; Check if selection is valid
;;     (if (null sel)
;;         (progn
;;             (alert "No blocks were selected.")
;;             (*error* nil)
;;         )
;;     )

;;     ;; Count blocks
;;     (repeat (setq idx (sslength sel))
;;         (setq lst (count:assoc++ (count:effectivename (ssname sel (setq idx (1- idx)))) lst))
;;     )

;;     ;; Sort by block name ascending
;;     (setq lst (vl-sort lst '(lambda ( a b ) (< (strcase (car a)) (strcase (car b))))))

;;     ;; Prompt for text height
;;     (setq textheight (getreal (strcat "\nSpecify text height <" (rtos (getvar 'textsize)) ">: ")))
;;     (if (null textheight)
;;         (setq textheight (getvar 'textsize))
;;     )

;;     ;; Get table insertion point
;;     (if (null (setq ins (getpoint "\nSpecify point for table: ")))
;;         (*error* "User cancelled")
;;     )

;;     ;; Create table with 3 columns
;;     (setq tab
;;         (vla-addtable
;;             (vlax-get-property (count:acdoc) (if (= 1 (getvar 'cvport)) 'paperspace 'modelspace))
;;             (vlax-3D-point (trans ins 1 0))
;;             (+ (length lst) 1)  ; Header + data rows
;;             3                   ; Columns: Preview, Block Name, and Count
;;             (* 2.5 textheight)  ; Row height
;;             (* 20.0 textheight) ; Column width
;;         )
;;     )

;;     ;; Set table style
;;     (vla-put-stylename tab (getvar 'ctablestyle))

;;     ;; Set header
;;     (vla-settext tab 0 0 "Block Preview")
;;     (vla-setcelltextheight tab 0 0 textheight)
;;     (vla-settext tab 1 0 "Preview")
;;     (vla-setcelltextheight tab 1 0 textheight)
;;     (vla-settext tab 1 1 "Block Name")
;;     (vla-setcelltextheight tab 1 1 textheight)
;;     (vla-settext tab 1 2 "Count")
;;     (vla-setcelltextheight tab 1 2 textheight)

;;     ;; Populate table
;;     (setq row 2)
;;     (foreach itm lst
;;         (count:setblocktablerecord tab row 0 (car itm))  ; Preview
;;         (vla-settext tab row 1 (car itm))                ; Block name
;;         (vla-setcelltextheight tab row 1 textheight)
;;         (vla-settext tab row 2 (itoa (cdr itm)))         ; Count
;;         (vla-setcelltextheight tab row 2 textheight)
;;         (setq row (1+ row))
;;     )

;;     ;; Ask user for CSV export path
;;     (setq filenm(getfiled "Select CSV file to save" "output.csv" "csv" 1))
;;     (if filenm
;;         (progn
;;             (setq file (open filenm "w"))
;;             (write-line "Block Name,Count" file)
;;             (foreach itm lst
;;                 (write-line (strcat "\"" (car itm) "\"," (itoa (cdr itm))) file)
;;             )
;;             (close file)
;;             (princ (strcat "\nBlock count saved to CSV: " filenm))
;;         )
;;     )

;;     ;; Clean up
;;     (*error* nil)
;;     (princ)
;; )
