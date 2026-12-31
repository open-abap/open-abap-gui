CLASS cl_gui_easy_splitter_container DEFINITION PUBLIC INHERITING FROM cl_gui_container.
  PUBLIC SECTION.

    CONSTANTS orientation_vertical TYPE i VALUE 0.
    CONSTANTS orientation_horizontal TYPE i VALUE 1.

    DATA top_left_container TYPE REF TO cl_gui_container READ-ONLY.
    DATA bottom_right_container TYPE REF TO cl_gui_container READ-ONLY.

    METHODS constructor
      IMPORTING
        parent        TYPE REF TO cl_gui_container OPTIONAL
        orientation   TYPE i DEFAULT orientation_vertical
        sash_position TYPE i DEFAULT 50
        with_border   TYPE i DEFAULT 1
        link_dynnr    TYPE sy-dynnr OPTIONAL
        link_repid    TYPE sy-repid OPTIONAL
        metric        TYPE i OPTIONAL
        name          TYPE string OPTIONAL
      EXCEPTIONS
        cntl_error
        cntl_system_error.

    METHODS set_sash_position
      IMPORTING
        sash_position TYPE i.

    METHODS get_sash_position
      EXPORTING
        sash_position TYPE i
      EXCEPTIONS
        cntl_error
        cntl_system_error.


  PROTECTED SECTION.
    METHODS receive_frontend_values REDEFINITION.

  PRIVATE SECTION.
    DATA mv_orientation TYPE i.
    DATA mv_sash_position TYPE i.
    DATA mv_border TYPE i.
    METHODS sync_layout_payload.

ENDCLASS.

CLASS cl_gui_easy_splitter_container IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    zcl_gg_gui_runtime=>initialize(
      control = me
      parent  = parent
      kind    = 'EASY_SPLITTER' ).
    top_left_container = NEW cl_gui_custom_container(
      container_name = |EASY-{ control_id }-TOP-LEFT|
      parent         = me ).
    bottom_right_container = NEW cl_gui_custom_container(
      container_name = |EASY-{ control_id }-BOTTOM-RIGHT|
      parent         = me ).
    mv_orientation = orientation.
    mv_sash_position = COND #( WHEN sash_position < 1 THEN 1 WHEN sash_position > 99 THEN 99 ELSE sash_position ).
    mv_border = with_border.
    sync_layout_payload( ).
  ENDMETHOD.

  METHOD set_sash_position.
    mv_sash_position = COND #( WHEN sash_position < 1 THEN 1 WHEN sash_position > 99 THEN 99 ELSE sash_position ).
    sync_layout_payload( ).
  ENDMETHOD.

  METHOD sync_layout_payload.
* The orientation is that of the panes: vertical puts one above the other,
* horizontal side by side.
    DATA(lv_sizes) = |{ mv_sash_position },{ 100 - mv_sash_position };|.
    cl_gui_control=>set_payload(
      control = me
      payload = COND #( WHEN mv_orientation = orientation_vertical
                        THEN |rows=2; columns=1; border={ mv_border }; row_heights={ lv_sizes }|
                        ELSE |rows=1; columns=2; border={ mv_border }; column_widths={ lv_sizes }| ) ).
  ENDMETHOD.

  METHOD receive_frontend_values.
    LOOP AT values INTO DATA(ls_value) WHERE value IS NOT INITIAL AND ( name = 'rows' OR name = 'columns' ).
      SPLIT ls_value-value AT ',' INTO DATA(lv_first) DATA(lv_second).
      IF lv_first CO '0123456789' AND lv_second CO '0123456789'.
        set_sash_position( CONV #( lv_first ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_sash_position.
    sash_position = mv_sash_position.
  ENDMETHOD.

ENDCLASS.
