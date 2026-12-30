CLASS cl_salv_columns DEFINITION PUBLIC GLOBAL FRIENDS cl_salv_table cl_salv_tree cl_salv_hierseq_level cl_salv_controller_metadata.
  PUBLIC SECTION.

    METHODS set_column_position
      IMPORTING
        columnname TYPE lvc_fname
        position   TYPE i OPTIONAL.

    METHODS get_column_position
      IMPORTING
        columnname   TYPE lvc_fname
      RETURNING
        VALUE(value) TYPE i
      RAISING
        cx_salv_not_found.

    METHODS get_column
      IMPORTING
        columnname   TYPE lvc_fname
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_column
      RAISING
        cx_salv_not_found.

    METHODS set_optimize
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS get
      RETURNING
        VALUE(value) TYPE salv_t_column_ref.

    METHODS is_optimized
      RETURNING
        VALUE(value) TYPE abap_bool.

  PROTECTED SECTION.
    METHODS add_column
      IMPORTING
        columnname TYPE lvc_fname.

    METHODS create_column
      IMPORTING
        columnname   TYPE lvc_fname
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_column.

    TYPES: BEGIN OF ty_column_state,
             columnname TYPE lvc_fname,
             column     TYPE REF TO cl_salv_column,
           END OF ty_column_state.
    TYPES ty_column_states TYPE STANDARD TABLE OF ty_column_state WITH DEFAULT KEY.
    DATA mt_columns TYPE ty_column_states.
    DATA mv_optimize TYPE abap_bool.
* The output the columns belong to.
    DATA mo_table TYPE REF TO cl_salv_table.
ENDCLASS.

CLASS cl_salv_columns IMPLEMENTATION.
  METHOD get.
    DATA ls_ref LIKE LINE OF value.
    LOOP AT mt_columns INTO DATA(ls_column).
      ls_ref-columnname = ls_column-columnname.
      ls_ref-r_column = ls_column-column.
      APPEND ls_ref TO value.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_optimize.
    mv_optimize = value.
  ENDMETHOD.

  METHOD get_column_position.
    READ TABLE mt_columns TRANSPORTING NO FIELDS WITH KEY columnname = columnname.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
    value = sy-tabix.
  ENDMETHOD.

  METHOD get_column.
    READ TABLE mt_columns INTO DATA(ls_column)
      WITH KEY columnname = columnname.
    IF sy-subrc = 0.
      value = ls_column-column.
    ELSE.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD set_column_position.
    DATA lv_position TYPE i.
    DATA ls_column TYPE ty_column_state.
    READ TABLE mt_columns INTO ls_column WITH KEY columnname = columnname.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    DELETE mt_columns INDEX sy-tabix.
    lv_position = position.
    IF lv_position <= 0 OR lv_position > lines( mt_columns ) + 1.
      APPEND ls_column TO mt_columns.
    ELSE.
      INSERT ls_column INTO mt_columns INDEX lv_position.
    ENDIF.
  ENDMETHOD.

  METHOD add_column.
    IF line_exists( mt_columns[ columnname = columnname ] ).
      RETURN.
    ENDIF.
    APPEND VALUE #( columnname = columnname
                    column     = create_column( columnname ) ) TO mt_columns.
  ENDMETHOD.

  METHOD create_column.
    value = NEW cl_salv_column( columnname = columnname ).
  ENDMETHOD.

  METHOD is_optimized.
    value = mv_optimize.
  ENDMETHOD.

ENDCLASS.
