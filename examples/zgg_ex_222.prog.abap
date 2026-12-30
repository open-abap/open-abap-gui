REPORT zgg_ex_222.

* The input cells of an editable grid: a drop-down list, a list whose texts
* stand for internal values, a checkbox, value help of the program and a
* button in a cell. The grid itself checks the type of what is typed.
TYPES: BEGIN OF ty_task,
         title    TYPE c LENGTH 20,
         priority TYPE c LENGTH 8,
         status   TYPE c LENGTH 1,
         done     TYPE c LENGTH 1,
         owner    TYPE c LENGTH 10,
         hours    TYPE p LENGTH 6 DECIMALS 1,
         due      TYPE d,
         info     TYPE c LENGTH 8,
         styles   TYPE lvc_t_styl,
       END OF ty_task.

CLASS lcl_grid DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS create.
    CLASS-METHODS execute
      IMPORTING
        fcode TYPE sy-ucomm.
    CLASS-METHODS on_f4 FOR EVENT onf4 OF cl_gui_alv_grid
      IMPORTING e_fieldname es_row_no er_event_data e_display.
    CLASS-METHODS on_button FOR EVENT button_click OF cl_gui_alv_grid
      IMPORTING es_col_id es_row_no.
    CLASS-METHODS on_changed FOR EVENT data_changed OF cl_gui_alv_grid
      IMPORTING er_data_changed.
    CLASS-METHODS on_finished FOR EVENT data_changed_finished OF cl_gui_alv_grid
      IMPORTING e_modified et_good_cells.
ENDCLASS.

DATA gt_tasks TYPE STANDARD TABLE OF ty_task WITH DEFAULT KEY.
DATA go_container TYPE REF TO cl_gui_custom_container.
DATA go_grid TYPE REF TO cl_gui_alv_grid.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  gt_tasks = VALUE #(
    ( title = 'Write concept' priority = 'High' status = 'P' owner = 'SMITH' hours = '12.5' due = '20260901' info = 'Info'
      styles = VALUE #( ( fieldname = 'INFO' style = cl_gui_alv_grid=>mc_style_button ) ) )
    ( title = 'Review' priority = 'Low' status = 'N' owner = 'JONES' hours = '3.0' due = '20260915' info = 'Info'
      styles = VALUE #( ( fieldname = 'INFO' style = cl_gui_alv_grid=>mc_style_button )
                        ( fieldname = 'OWNER' style = cl_gui_alv_grid=>mc_style_disabled ) ) ) ).
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_container IS INITIAL.
    lcl_grid=>create( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  DATA gv_fcode TYPE sy-ucomm.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  lcl_grid=>execute( gv_fcode ).
ENDMODULE.

CLASS lcl_grid IMPLEMENTATION.
  METHOD create.
    DATA lt_fieldcat TYPE lvc_t_fcat.
    DATA ls_layout TYPE lvc_s_layo.

    go_container = NEW #( container_name = 'CC_MAIN' ).
    go_grid = NEW #( i_parent = go_container ).
    lt_fieldcat = VALUE #(
      ( fieldname = 'TITLE' coltext = 'Task' key = abap_true outputlen = 20 )
      ( fieldname = 'PRIORITY' coltext = 'Priority' edit = abap_true drdn_hndl = 1 outputlen = 10 )
      ( fieldname = 'STATUS' coltext = 'Status' edit = abap_true drdn_hndl = 2 drdn_alias = abap_true outputlen = 12 )
      ( fieldname = 'DONE' coltext = 'Done' edit = abap_true checkbox = abap_true outputlen = 5 )
      ( fieldname = 'OWNER' coltext = 'Owner' edit = abap_true f4availabl = abap_true outputlen = 12 )
      ( fieldname = 'HOURS' coltext = 'Hours' edit = abap_true outputlen = 10 )
      ( fieldname = 'DUE' coltext = 'Due' edit = abap_true outputlen = 12 )
      ( fieldname = 'INFO' coltext = 'Info' outputlen = 8 ) ).
    ls_layout-stylefname = 'STYLES'.
    ls_layout-no_rowins = abap_true.
    go_grid->set_drop_down_table(
      it_drop_down       = VALUE #( ( handle = 1 value = 'High' ) ( handle = 1 value = 'Medium' ) ( handle = 1 value = 'Low' ) )
      it_drop_down_alias = VALUE #( ( handle = 2 int_value = 'N' value = 'New' )
                                    ( handle = 2 int_value = 'P' value = 'In process' )
                                    ( handle = 2 int_value = 'C' value = 'Completed' ) ) ).
    go_grid->register_f4_for_fields( VALUE #( ( fieldname = 'OWNER' register = abap_true chngeafter = abap_true ) ) ).
    SET HANDLER on_f4 FOR go_grid.
    SET HANDLER on_button FOR go_grid.
    SET HANDLER on_changed FOR go_grid.
    SET HANDLER on_finished FOR go_grid.
    go_grid->set_table_for_first_display(
      EXPORTING
        is_layout       = ls_layout
      CHANGING
        it_outtab       = gt_tasks
        it_fieldcatalog = lt_fieldcat ).
  ENDMETHOD.

  METHOD execute.
    CASE fcode.
      WHEN 'SAVE'.
        go_grid->check_changed_data( IMPORTING e_valid = DATA(lv_valid) ).
        IF lv_valid = abap_false.
          gv_state = 'Correct the marked cells first'.
          RETURN.
        ENDIF.
        READ TABLE gt_tasks INTO DATA(ls_task) INDEX 1.
        gv_state = |{ ls_task-priority }/{ ls_task-status }/{ ls_task-done }/{ ls_task-owner }/{ ls_task-hours }/{ ls_task-due }|.
      WHEN 'MODE'.
        go_grid->set_ready_for_input( COND #( WHEN go_grid->is_ready_for_input( ) = 0 THEN 1 ELSE 0 ) ).
        go_grid->refresh_table_display( ).
        gv_state = COND #( WHEN go_grid->is_ready_for_input( ) = 0 THEN 'Display' ELSE 'Change' ).
    ENDCASE.
  ENDMETHOD.

  METHOD on_f4.
    FIELD-SYMBOLS <lt_modified> TYPE lvc_t_modi.

    IF e_display = abap_true OR e_fieldname <> 'OWNER'.
      RETURN.
    ENDIF.
* The chosen value goes into the cell through the event data.
    ASSIGN er_event_data->m_data->* TO <lt_modified>.
    APPEND VALUE #( row_id    = es_row_no-row_id
                    fieldname = e_fieldname
                    value     = 'MILLER' ) TO <lt_modified>.
    er_event_data->m_event_handled = abap_true.
  ENDMETHOD.

  METHOD on_button.
    READ TABLE gt_tasks INTO DATA(ls_task) INDEX es_row_no-row_id.
    gv_state = |{ es_col_id-fieldname } of { ls_task-title }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_changed.
    LOOP AT er_data_changed->mt_good_cells INTO DATA(ls_cell) WHERE fieldname = 'HOURS'.
      IF ls_cell-value > 100.
        er_data_changed->add_protocol_entry(
          i_msgid     = '0K'
          i_msgty     = 'E'
          i_msgno     = '000'
          i_msgv1     = 'A task takes 100 hours at most'
          i_fieldname = ls_cell-fieldname
          i_row_id    = ls_cell-row_id ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD on_finished.
    IF e_modified = abap_true.
      gv_state = |{ lines( et_good_cells ) } cell(s) changed|.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
