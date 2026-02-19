CLASS lhc_zr_dtjd_student DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR ZrDtjdStudent
        RESULT result,
      validateMandatory FOR VALIDATE ON SAVE
        IMPORTING keys FOR ZrDtjdStudent~validateMandatory,

      uploadFromText FOR MODIFY
        IMPORTING keys   FOR ACTION ZrDtjdStudent~uploadFromText
        RESULT    result.



ENDCLASS.

CLASS lhc_zr_dtjd_student IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
  METHOD validateMandatory.

*    "Validación simple de campos vacíos en operaciones normales (no upload)
*    READ ENTITIES OF zr_dtjd_student IN LOCAL MODE
*      ENTITY ZrDtjdStudent
*      FIELDS ( StudentID FirstName LastName Course Email  )
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(lt_students).
*
*    LOOP AT lt_students ASSIGNING FIELD-SYMBOL(<s>).
*      IF <s>-StudentID IS INITIAL OR <s>-FirstName IS INITIAL OR <s>-LastName IS INITIAL
*         OR <s>-Course IS INITIAL OR <s>-Email IS INITIAL.
*        APPEND VALUE #( %tky = <s>-%tky
*                        %msg = new_message(
*                                 id       = 'ZCL_MSJ_JD_STUDENT'
*                                 number   = '001'
*                                 severity = if_abap_behv_message=>severity-error
*                                 v1       = 'Campos obligatorios vacíos' ) ) TO reported-zrdtjdstudent.
*      ENDIF.
*    ENDLOOP.

    READ ENTITIES OF zr_dtjd_student IN LOCAL MODE
      ENTITY ZrDtjdStudent
      FIELDS ( StudentID FirstName LastName Course Email )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_students).

    LOOP AT lt_students ASSIGNING FIELD-SYMBOL(<s>).

      DATA(lv_error) = abap_false.

      IF <s>-StudentID IS INITIAL.
        lv_error = abap_true.
      ENDIF.

      IF <s>-FirstName IS INITIAL OR
         <s>-LastName  IS INITIAL OR
         <s>-Course    IS INITIAL OR
         <s>-Email     IS INITIAL.
        lv_error = abap_true.
      ENDIF.

      IF lv_error = abap_true.

        APPEND VALUE #(
          %tky = <s>-%tky
          %msg = new_message(
                    id       = 'ZCL_MS_JD_STUDENT'
                    number   = '001'
                    severity = if_abap_behv_message=>severity-error
                    v1       = 'Campos obligatorios vacíos'
                 )
        ) TO reported-zrdtjdstudent.

      ENDIF.

    ENDLOOP.


  ENDMETHOD.



  METHOD uploadFromText.

    "------------------------------------------------------------
    " 1) Leer parámetros del action desde KEYS-%PARAM
    "    (tu sistema NO acepta IMPORTING parameters)
    "------------------------------------------------------------
    READ TABLE keys ASSIGNING FIELD-SYMBOL(<k>) INDEX 1.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    DATA(lv_text) = <k>-%param-FileContent.
    DATA(lv_del)  = <k>-%param-Delimiter.
    IF lv_del IS INITIAL.
      lv_del = ';'.
    ENDIF.

    "------------------------------------------------------------
    " 2) Separar líneas
    "------------------------------------------------------------
    DATA lt_lines TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    SPLIT lv_text AT cl_abap_char_utilities=>newline INTO TABLE lt_lines.

    "------------------------------------------------------------
    " 3) Parsear a estructura con tipos reales de la tabla
    "------------------------------------------------------------
    TYPES: BEGIN OF ty_in,
             student_id TYPE zdt_jd_student-student_id,
             first_name TYPE zdt_jd_student-first_name,
             last_name  TYPE zdt_jd_student-last_name,
             course     TYPE zdt_jd_student-course,
             email      TYPE zdt_jd_student-email,
           END OF ty_in.

    DATA lt_in TYPE STANDARD TABLE OF ty_in WITH EMPTY KEY.

    LOOP AT lt_lines INTO DATA(lv_line).
      IF lv_line IS INITIAL.
        CONTINUE.
      ENDIF.

      DATA lt_cols TYPE STANDARD TABLE OF string WITH EMPTY KEY.
      SPLIT lv_line AT lv_del INTO TABLE lt_cols.

      " Formato esperado: StudentID;FirstName;LastName;Course;Email
      IF lines( lt_cols ) < 5.
        " opcional: reportar error por línea
        CONTINUE.
      ENDIF.

      APPEND VALUE ty_in(
        student_id = CONV #( lt_cols[ 1 ] )   "NUMC (mantén ceros en el TXT)
        first_name = CONV #( lt_cols[ 2 ] )
        last_name  = CONV #( lt_cols[ 3 ] )
        course     = CONV #( lt_cols[ 4 ] )
        email      = CONV #( lt_cols[ 5 ] )
      ) TO lt_in.

    ENDLOOP.

    IF lt_in IS INITIAL.
      RETURN.
    ENDIF.

    "------------------------------------------------------------
    " 4) Existentes (para UPSERT)
    "------------------------------------------------------------
    DATA lt_ids TYPE SORTED TABLE OF zdt_jd_student-student_id WITH UNIQUE KEY table_line.
    lt_ids = VALUE #( FOR x IN lt_in ( x-student_id ) ).

    SELECT student_id
      FROM zdt_jd_student
      FOR ALL ENTRIES IN @lt_ids
      WHERE student_id = @lt_ids-table_line
      INTO TABLE @DATA(lt_exist_raw).

    DATA lt_exist TYPE SORTED TABLE OF zdt_jd_student-student_id WITH UNIQUE KEY table_line.
    lt_exist = VALUE #( FOR r IN lt_exist_raw ( r-student_id ) ).

    "------------------------------------------------------------
    " 5) Crear / Actualizar RAP
    "------------------------------------------------------------
    DATA lt_create TYPE TABLE FOR CREATE zr_dtjd_student.
    DATA lt_update TYPE TABLE FOR UPDATE zr_dtjd_student.

    LOOP AT lt_in INTO DATA(ls_in).

      IF line_exists( lt_exist[ table_line = ls_in-student_id ] ).
        APPEND VALUE #(
          StudentID = ls_in-student_id
          FirstName = ls_in-first_name
          LastName  = ls_in-last_name
          Course    = ls_in-course
          Email     = ls_in-email
        ) TO lt_update.
      ELSE.
        APPEND VALUE #(
          StudentID = ls_in-student_id
          FirstName = ls_in-first_name
          LastName  = ls_in-last_name
          Course    = ls_in-course
          Email     = ls_in-email
        ) TO lt_create.
      ENDIF.

    ENDLOOP.

    "------------------------------------------------------------
    " 6) Persistir (SIN COMMIT)
    "------------------------------------------------------------
    MODIFY ENTITIES OF zr_dtjd_student IN LOCAL MODE
      ENTITY ZrDtjdStudent
        CREATE FROM lt_create
        UPDATE FROM lt_update
      FAILED   DATA(lt_failed)
      REPORTED DATA(lt_reported).

    "------------------------------------------------------------
    " 7) Resultado: $self (1)
    "------------------------------------------------------------
    result = VALUE #( ( %tky = <k>-%tky ) ).



  ENDMETHOD.

ENDCLASS.
