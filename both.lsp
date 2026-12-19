;; (defun c:count-dialog-handler ()
;;   (setq dcl_id (load_dialog "C:/Users/Kishan/Desktop/lisp/count_dialog.dcl"))
  
;;   (if (not (new_dialog "count_dialog" dcl_id))
;;     (progn
;;       (princ "\nError loading DCL file.")
;;       (exit)
;;     )
;;   )

;;   ;; Initialize default action (default to CSV export)
;;   (setq action 'csv)
  
;;   (action_tile "to_csv" "(setq action 'csv)")     
;;   (action_tile "to_table" "(setq action 'table)")

;;   (action_tile "save_settings" 
;;     "(progn 
;;         (cond 
;;           ((eq action 'csv) (c:count-to-csv)) 
;;           ((eq action 'table) (c:count))
;;         ) 
;;         (done_dialog 0)
;;     )"
;;   )

;;   (action_tile "cancel" "(done_dialog 0)")  ;; Close dialog on cancel
;;   (if (= action "csv")
;;     (c:count-to-csv)
;;     (c:count)
;;   )

;;   ;; Display the dialog
;;   (setq result (start_dialog))
   
   
;;   (unload_dialog dcl_id)

;;   (if (= result 0)
;;     (princ "\nDialog canceled.")
;;     (princ "\nAction completed.")
;;   )

;;   (princ)
;; )



;; (defun c:count-dialog-handler ()
;;   (setq dcl_id (load_dialog "C:/Users/Kishan/Desktop/lisp/count_dialog.dcl"))
  
;;   (if (not (new_dialog "count_dialog" dcl_id))
;;     (progn
;;       (princ "\nError loading DCL file.")
;;       (exit)
;;     )
;;   )

;;   ;; Initialize default action (default to CSV export)
;;   (setq action 'csv)
  
;;   (action_tile "to_csv" "(setq action 'csv)")     
;;   (action_tile "to_table" "(setq action 'table)")

;;   (action_tile "accept" 
;;     "(progn 
;;         (cond 
;;           ((eq action 'csv) (c:count-to-csv)) 
;;           ((eq action 'table) (c:count))
;;         )
;;         (done_dialog 1) 
;;     )"
;;   )

;;   (action_tile "cancel" "(done_dialog 0)")  ;; Close dialog on cancel

;;   ;; Display the dialog
;;   (setq result (start_dialog))
   
;;   ;; Unload the dialog
;;   (unload_dialog dcl_id)

;;   ;; Handle dialog result
;;   (if (= result 0)
;;     (princ "\nDialog canceled.")
;;     (princ "\nAction completed.")
;;   )

;;   (princ)
;; )

;; (defun c:count-dialog-handler ()
;;   ;; Load the DCL file
;;   (setq dcl_id (load_dialog "C:/Users/Kishan/Desktop/lisp/count_dialog.dcl"))
  
;;   ;; Check if the dialog loads successfully
;;   (if (not (new_dialog "count_dialog" dcl_id))
;;     (progn
;;       (princ "\nError loading DCL file.")
;;       (exit)
;;     )
;;   )

;;   ;; Initialize radio buttons to unselected state
;;   (set_tile "to_csv" "0")
;;   (set_tile "to_table" "0")
  
;;   ;; Associate actions with buttons
;;   (action_tile "save" "(progn (save_selection) (exit_dialog) )")  ;; Ensure dialog closes
;;   (action_tile "cancel" " (exit_dialog)")  ;; Close dialog for cancel

;;   ;; Display the dialog box
;;   (start_dialog)

;;   ;; Unload the DCL file after closing the dialog
;;   (unload_dialog dcl_id)
;; )

;; (defun save_selection ()
;;   ;; Get the values of the radio buttons
;;   (setq csv (get_tile "to_csv"))
;;   (setq table (get_tile "to_table"))

;;   ;; Perform actions based on the selected option
;;   (cond
;;     ((= csv "1")
;;      (setq out 0))  ;; Call the function for "to_csv"
;;     ((= table "1")
;;      (setq out 1))  ;; Call the function for "to_table"
;;   )
;;   (exit_dialog)
;; )

;; (defun get_tile (tile_name)
;;   ;; Get the value of a radio button based on its name
;; )
;; (defun exit_dialog ()
;;   ;; Close the dialog box
;;   (done_dialog 0)
;; )


(defun c:count-dialog-handler()
  (setq dcl_id (load_dialog "C:/Users/Kishan/Desktop/count with popup/count_dialog.dcl"))
  (princ "dcl_id : ")(princ dcl_id)(princ "\n")
  (if (not (new_dialog "count_dialog" dcl_id))
    (progn
      (princ "\nError loading DCL file.")
      (exit)
    )
  )
  (set_tile "to_csv" "0")
  (set_tile "to_table" "0")
  (action_tile "save" "(progn (save_selection) (exit_dialog))")  ;; Ensure dialog closes
  (action_tile "cancel" "(exit_dialog)")  ;; Close dialog for cancel
  (start_dialog)
  (unload_dialog dcl_id)
  (cond
    ((= out 1) (count))          ;; Call the table insertion function
    ((= out 0) (count-to-csv))   ;; Call the CSV export function
    (t (princ "\nNo option selected. Program aborted.")) ;; Handle unexpected states
  )
)
(defun save_selection ()
  (setq csv (get_tile "to_csv"))
  (setq table (get_tile "to_table"))
  (princ "\ncsv : ")(princ csv)(princ "\n")
  (princ "\ntable : ")(princ table)(princ "\n")
  (cond
    ((= csv "1") (setq out 0))
    ((= table "1") (setq out 1))
  )
  (exit_dialog)
)
(defun exit_dialog ()
  (done_dialog 0)
)
(setq
    count:version "1-5"
    count:defaults
   '(
        (out "tab")
        (tg1 "1")
        (tg2 "1")
        (tg3 "1")
        (ed1 "Block Data")
        (ed2 "Preview")
        (ed3 "Block Name")
        (ed4 "Count")
        (srt "blk")
        (ord "asc")
    )
)
(defun count
    (
        / all col ins lst row sel tab tg1 tg2 tg3
    )
    (setq tg1 "1" tg2 "1" tg3 "1")
    (princ "tg1 : ")(princ tg1)(princ "\n")
    (princ "tg2 : ")(princ tg2)(princ "\n")
    (princ "tg3 : ")(princ tg3)(princ "\n")
    (setq all (ssget "_X" '((0 . "INSERT"))))
    (princ "all : ")(princ all)(princ "\n")

    (if (null all)
        (progn
            (princ "No blocks found in the active drawing.")
            (exit)
        )
    )
    (princ "\nSelect blocks to count <all>: ")
    (setq sel (ssget))
    (if (null sel)
        (setq sel all)
    )
    (princ "sel : ")(princ sel)(princ "\n")
    (princ "\nSpecify point for table: ")
    (setq ins (getpoint))
    (princ "ins : ")(princ ins)(princ "\n")
    (if (not ins)
        (progn
            (princ "\nInsertion point not specified. Program aborted.")
            (exit)
        )
    )
    (repeat (setq row (sslength sel))
        (setq lst (assoc++ (cdr (assoc 2 (entget (ssname sel (setq row (1- row)))))) lst))
        ;; (princ "row : ")(princ row)(princ "\n")
        ;; (princ "lst : ")(princ lst)(princ "\n")        
    )
    ;; (princ "lst : ")(princ (car lst))(princ "\n")
    ;; (setq lst (vl-sort lst '(lambda (a b) (< (strcase (car a)) (strcase (car b))))))
    ;; (princ "lst : ")(princ lst)(princ "\n")
    (setq hgt
        (vla-gettextheight
            (vla-item
                (vla-item (vla-get-dictionaries (acdoc)) "acad_tablestyle")
                (getvar 'ctablestyle)
            )
            acdatarow
        )
    )
    (princ "hgt : ")(princ hgt)(princ "\n")
    (setq tab
        (vla-addtable
            (vlax-get-property (acdoc) (if (= 1 (getvar 'cvport)) 'paperspace 'modelspace))
            (vlax-3D-point (trans ins 1 0))
            (+ (length lst) 2)
            (+ 1 (atoi tg2) (atoi tg3))
            (* 2.5 hgt)
            (* 30 hgt)
        )
    )
    (princ "tab : ")(princ tab)(princ "\n")
    (vla-put-stylename tab (getvar 'ctablestyle))
    (vla-settext tab 0 0 "Block Data")
    (vla-settext tab 1 0 "Preview")
    (vla-settext tab 1 1 "Name")
    (vla-settext tab 1 2 "Count")
    (setq row 2)
    (foreach itm lst
        (setblocktablerecord tab row 0 (car itm)) ;; Set preview in the "Preview" column
        (vla-settext tab row 1 (car itm))              ;; Set block name in the "Name" column
        (vla-settext tab row 2 (itoa (cdr itm)))       ;; Set count in the "Count" column
        (setq row (1+ row))
    )
    (princ)
)
(defun assoc++ (key lst)
    (if (assoc key lst)
        (subst (cons key (1+ (cdr (assoc key lst)))) (assoc key lst) lst)
        (cons (cons key 1) lst)
    )
)
(defun acdoc nil
    (eval (list 'defun 'acdoc 'nil (vla-get-activedocument (vlax-get-acad-object))))
    (acdoc)
)
(defun setblocktablerecord ( obj row col blk )
    (eval
        (list 'defun 'setblocktablerecord '( obj row col blk )
            (cons
                (if (vlax-method-applicable-p obj 'setblocktablerecordid32)
                    'vla-setblocktablerecordid32
                    'vla-setblocktablerecordid
                )
                (list
                    'obj 'row 'col
                    (list 'objectid (list 'vla-item (vla-get-blocks (acdoc)) 'blk))
                    ':vlax-true
                )
            )
        )
    )
    (setblocktablerecord obj row col blk)
)
(defun objectid (obj)
    (if (vlax-property-available-p obj 'objectid)
        (vla-get-objectid obj)
        (vla-get-objectid32 obj)
    )
)
(defun count-to-csv
    (
        / all sel lst row csv-file
    )
    ;; Get all block references
    ;; (setq all (ssget "_X" '((0 . "INSERT"))))
    (setq all (ssget "_X" '((0 . "INSERT") (410 . "Model"))))

    (if (null all)
        (progn
            (princ "\nNo blocks found in the active drawing.")
            (exit)
        )
    )
    ;; Prompt for user selection
    (princ "\nSelect blocks to count <all>: ")
    (setq sel (ssget))
    (if (null sel)
        (setq sel all)
    )
    ;; Count the blocks and prepare the data
    (repeat (setq row (sslength sel))
        (setq lst (assoc++ (cdr (assoc 2 (entget (ssname sel (setq row (1- row)))))) lst))
    )
    ;; Sort the block data by name
    ;; (setq lst (vl-sort lst '(lambda (a b) (< (strcase (car a)) (strcase (car b))))))
    ;; Prompt user to select a file path for saving the CSV
    (setq csv-file (getfiled "Save CSV File" (strcat (getvar "DWGPREFIX") "block_data.csv") "csv" 1))
    (if (not csv-file)
        (progn
            (princ "\nNo file selected. Program aborted.")
            (exit)
        )
    )
    ;; Write data to CSV file
    (write-csv csv-file lst)
    (princ (strcat "\nCSV file saved to: " csv-file))
    (princ)
)
(defun assoc++ (key lst)
    (if (assoc key lst)
        (subst (cons key (1+ (cdr (assoc key lst)))) (assoc key lst) lst)
        (cons (cons key 1) lst)
    )
)
(defun write-csv (file data)
    (setq file (open file "w"))
    (if file
        (progn
            ;; Write header row
            (write-line "Block Name,Count" file)
            ;; Write each block's data
            (foreach item data
                (write-line (strcat (car item) "," (itoa (cdr item))) file)
            )
            (close file)
        )
        (princ "\nError: Unable to create or write to the file.")
    )
)