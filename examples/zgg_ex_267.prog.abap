REPORT zgg_ex_267.

* A wide grid keeps its key columns in place. The context menu hides, freezes
* and optimizes columns.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS keys.
    METHODS loose.
    METHODS exclude.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_plan,
             plant TYPE c LENGTH 4,
             name  TYPE c LENGTH 20,
             m01   TYPE i,
             m02   TYPE i,
             m03   TYPE i,
             m04   TYPE i,
             m05   TYPE i,
             m06   TYPE i,
             m07   TYPE i,
             m08   TYPE i,
             m09   TYPE i,
             m10   TYPE i,
             m11   TYPE i,
             m12   TYPE i,
           END OF ty_plan.

    DATA mt_plan TYPE STANDARD TABLE OF ty_plan WITH EMPTY KEY.
    DATA mt_fields TYPE lvc_t_fcat.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.

    METHODS display
      IMPORTING
        no_keyfix TYPE abap_bool DEFAULT abap_false
        excluding TYPE ui_functions OPTIONAL.
ENDCLASS.

DATA go_model TYPE REF TO lcl_model.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_fcode TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_model IS INITIAL.
    go_model = NEW #( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  CASE gv_fcode.
    WHEN 'KEYS'.
      go_model->keys( ).
    WHEN 'LOOSE'.
      go_model->loose( ).
    WHEN 'EXCLUDE'.
      go_model->exclude( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA ls_plan TYPE ty_plan.

    mt_fields = VALUE #(
      ( fieldname = 'PLANT' coltext = 'Plant' key = 'X' outputlen = 8 )
      ( fieldname = 'NAME' coltext = 'Name' outputlen = 20 )
      ( fieldname = 'M01' coltext = 'Jan' outputlen = 14 )
      ( fieldname = 'M02' coltext = 'Feb' outputlen = 14 )
      ( fieldname = 'M03' coltext = 'Mar' outputlen = 14 )
      ( fieldname = 'M04' coltext = 'Apr' outputlen = 14 )
      ( fieldname = 'M05' coltext = 'May' outputlen = 14 )
      ( fieldname = 'M06' coltext = 'Jun' outputlen = 14 )
      ( fieldname = 'M07' coltext = 'Jul' outputlen = 14 )
      ( fieldname = 'M08' coltext = 'Aug' outputlen = 14 )
      ( fieldname = 'M09' coltext = 'Sep' outputlen = 14 )
      ( fieldname = 'M10' coltext = 'Oct' outputlen = 14 )
      ( fieldname = 'M11' coltext = 'Nov' outputlen = 14 )
      ( fieldname = 'M12' coltext = 'Dec' outputlen = 14 ) ).
    DO 5 TIMES.
      ls_plan-plant = |{ sy-index * 1000 }|.
      ls_plan-name = |Plant { sy-index }|.
      ls_plan-m01 = 60 - sy-index * 10.
      ls_plan-m02 = sy-index.
      APPEND ls_plan TO mt_plan.
    ENDDO.
    keys( ).
  ENDMETHOD.

  METHOD display.
    IF mo_grid IS BOUND.
      mo_grid->free( ).
      mo_grid->parent->free( ).
    ENDIF.
    mo_grid = NEW #( i_parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    mo_grid->set_table_for_first_display(
      EXPORTING
        is_layout            = VALUE #( no_keyfix = no_keyfix
                                        sel_mode  = 'A' )
        it_toolbar_excluding = excluding
      CHANGING
        it_outtab            = mt_plan
        it_fieldcatalog      = mt_fields ).
  ENDMETHOD.

  METHOD keys.
    display( ).
    gv_state = 'The key stays in place'.
  ENDMETHOD.

  METHOD loose.
    display( no_keyfix = abap_true ).
    gv_state = 'All columns scroll'.
  ENDMETHOD.

  METHOD exclude.
    display( excluding = VALUE #( ( cl_gui_alv_grid=>mc_fc_col_invisible )
                                  ( cl_gui_alv_grid=>mc_fc_current_variant )
                                  ( cl_gui_alv_grid=>mc_fc_fix_columns )
                                  ( cl_gui_alv_grid=>mc_fc_unfix_columns ) ) ).
    gv_state = 'Without hiding and freezing'.
  ENDMETHOD.
ENDCLASS.
