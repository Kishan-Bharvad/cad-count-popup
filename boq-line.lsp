(defun c:BOQ-line (/ T_Selection T_Entity T_Object layerName lengthVal csvFile file lengthList existingPair)
  (vl-load-com)

  (setq T_Selection (ssget '((0 . "LWPOLYLINE"))))  ;; Select only polylines

  (if T_Selection
    (progn
      (setq lengthList '()) ;; Association list to store (layerName . totalLength)

      ;; Loop through all selected polylines
      (repeat (sslength T_Selection)
        (setq T_Entity (ssname T_Selection 0))
        (setq T_Selection (ssdel T_Entity T_Selection)) ;; Remove current from selection set
        (setq T_Object (vlax-ename->vla-object T_Entity))

        (setq layerName (vla-get-layer T_Object))
        (setq lengthVal (vla-get-length T_Object))

        ;; Check if layer already in list
        (setq existingPair (assoc layerName lengthList))
        (if existingPair
          (setq lengthList (subst (cons layerName (+ lengthVal (cdr existingPair))) existingPair lengthList))
          (setq lengthList (cons (cons layerName lengthVal) lengthList))
        )
      )

      ;; Prompt for CSV file location
      (setq csvFile (getfiled "Save Polyline Lengths CSV" "PolylineLengths.csv" "csv" 1))
      (if csvFile
        (progn
          (setq file (open csvFile "w"))
          (write-line "Layer,Total Length,Total Length in meter" file)

          ;; Write each layer and its total length
          (foreach pair lengthList
            (write-line (strcat (car pair) "," (rtos (cdr pair) 2 3)","(rtos (/ (cdr pair) 1000) 2 3)) file)
          )

          (close file)
          (princ (strcat "\n\n** CSV exported to: " csvFile))
        )
        (princ "\n** File not saved.")
      )
    )
    (princ "\n** No polylines selected.")
  )
  (princ)
)
