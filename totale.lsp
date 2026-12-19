(defun c:Test (/ T_Selection T_Entity T_Object T_Start T_End T_SegmentLengths T_Count T_Lengths)
  (setq T_Selection (ssget '((0 . "LWPOLYLINE"))))  ;; Get all selected

    (if T_Selection
      (progn
        (setq T_Lengths 0) ;; Initialize total length counter
        (repeat (sslength T_Selection)
          (setq T_Entity (ssname T_Selection 0))
          (setq T_Selection (ssdel T_Entity T_Selection))
          (setq T_Object (vlax-ename->vla-object T_Entity))
          
          (setq T_Start (vlax-curve-getStartParam T_Object))
          (setq T_End   (vlax-curve-getEndParam T_Object))
          (setq T_SegmentLengths nil T_Count 0)

          (while (< T_Start T_End)
            (setq T_SegmentLengths
                  (append T_SegmentLengths
                          (list (- (vlax-curve-getDistAtParam T_Object (setq T_Start (1+ T_Start)))
                                   (vlax-curve-getDistAtParam T_Object (1- T_Start))))))
          )

          ;; Print total length of this polyline
          (setq T_Lengths (+ T_Lengths (vla-get-Length T_Object)))
        )

        ;; Print total length of all polylines
        (princ (strcat "\n\n ** Total length of all selected polylines: " (rtos T_Lengths)))
      )
      (princ "\n ** Nothing selected or no polylines found.")
  )
  (princ)
)


;; (defun c:Test (/ T_Selection T_Entity T_Object T_Start T_End T_SegmentLengths T_Count T_Lengths T_TotalLength T_Filter)
;;   (princ "\nSelect a polyline to find similar ones: ")
  
;;   ;; First, let the user select a sample polyline
;;   (setq T_Entity (car (entsel "\nSelect a polyline: ")))
  
;;   (if (and T_Entity (eq (cdr (assoc 0 (entget T_Entity))) "LWPOLYLINE"))
;;       (progn
;;         ;; Get properties of the selected polyline to use as filter
;;         (setq T_Filter (entget T_Entity))
;;         (princ "\nT_Filter: ")(princ T_Filter)
;;         ;; Keep only certain properties for comparison (layer, color, linetype)
;;         (setq T_Filter (list (assoc 0 T_Filter)  ; Entity type
;;                             (assoc 8 T_Filter)  ; Layer
;;                             (assoc 62 T_Filter) ; Color
;;                             (assoc 6 T_Filter) ; Linetype
;;                             ;; Add more properties if needed
;;                             ))
;;         (princ "\nT_Filter: ")(princ T_Filter)
        
;;         ;; Select all similar polylines in the drawing
;;         (setq T_Selection (ssget "_X" (append '((0 . "LWPOLYLINE")))))
;;         (princ "\nT_Selection ")(princ T_Selection)
;;         (if T_Selection
;;             (progn
;;               (setq T_TotalLength 0.0
;;                     T_Lengths 0.0
;;                     T_Count 0)
              
;;               (repeat (sslength T_Selection)
;;                 (setq T_Entity (ssname T_Selection T_Count))
;;                 ;; (princ "\nT_Entity: ")(princ T_Entity)
;;                 (setq T_Count (1+ T_Count))
;;                 ;; (princ "\nT_Count ")(princ T_Count)
                
;;                 ;; Check if the polyline matches our filter criteria
;;                 (if (equal T_Filter (vl-remove-if-not 
;;                                      '(lambda (x) (member (car x) '(0 8 62 6))) 
;;                                      (entget T_Entity)))
;;                     (progn

;;                       (setq T_Object (vlax-ename->vla-object T_Entity))
;;                       (princ "\nT_Object: ")(princ T_Object)
;;                       (setq T_Lengths (+ T_Lengths (vla-get-Length T_Object)))
;;                       (princ "\nT_Lengths ")(princ T_Lengths)
                      
;;                       ;; Optional: highlight the matching polylines
;;                       (redraw T_Entity 3)
;;                     )
;;                 )
;;                 ;; Calculate total length of ALL polylines (for comparison)
;;                 (setq T_TotalLength (+ T_TotalLength (vla-get-Length (vlax-ename->vla-object T_Entity))))
;;               )
              
;;               ;; Print results
;;               (princ (strcat "\n ** Total length of all polylines in drawing: " (rtos T_TotalLength 2 2)))
;;               (princ (strcat "\n ** Total length of matching polylines: " (rtos T_Lengths 2 2)))
;;               (princ (strcat "\n ** Number of matching polylines found: " (itoa T_Count)))
;;             )
;;             (princ "\n ** No polylines found in the drawing.")
;;         )
;;       )
;;       (princ "\n ** No polyline selected or invalid object.")
;;   )
;;   (princ)
;; )