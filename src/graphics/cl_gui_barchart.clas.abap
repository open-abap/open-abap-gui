CLASS cl_gui_barchart DEFINITION PUBLIC INHERITING FROM cl_gui_control.
  PUBLIC SECTION.

    METHODS constructor
      IMPORTING
        parent TYPE REF TO cl_gui_container OPTIONAL
        name   TYPE string OPTIONAL
      EXCEPTIONS
        cntl_error
        cntl_system_error
        create_error
        lifetime_error.

    METHODS graphic_pbo
      IMPORTING
        abap_cmd       TYPE clike OPTIONAL
        open_edit      TYPE any OPTIONAL
        profile        TYPE any OPTIONAL
        pwdid          TYPE clike OPTIONAL
        set_focus      TYPE clike DEFAULT 'X'
        so_contents    TYPE any OPTIONAL
        so_send        TYPE clike OPTIONAL
        start_date     TYPE any OPTIONAL
        stat           TYPE clike OPTIONAL
        status_text    TYPE clike OPTIONAL
        wait_for_input TYPE clike DEFAULT 'X'
      CHANGING
        boxes          TYPE STANDARD TABLE OPTIONAL
        box_vals       TYPE STANDARD TABLE OPTIONAL
        curves         TYPE STANDARD TABLE OPTIONAL
        curve_vals     TYPE STANDARD TABLE OPTIONAL
        deletions      TYPE STANDARD TABLE OPTIONAL
        links          TYPE STANDARD TABLE OPTIONAL
        link_vals      TYPE STANDARD TABLE OPTIONAL
        nodes          TYPE STANDARD TABLE OPTIONAL
        node_vals      TYPE STANDARD TABLE OPTIONAL
        positions      TYPE STANDARD TABLE OPTIONAL
      EXCEPTIONS
        err_in_profile
        inv_profile.

    METHODS graphic_pai
      IMPORTING
        activate_help      TYPE clike DEFAULT 'X'
        at_control_destroy TYPE clike OPTIONAL
        event_string       TYPE clike OPTIONAL
      EXPORTING
        graph_cmd          TYPE clike
        graph_cmd_info     TYPE any
        gr_sel_field       TYPE clike
        layer_type         TYPE clike
        settings           TYPE any
        symboltype         TYPE clike
      CHANGING
        boxes              TYPE STANDARD TABLE OPTIONAL
        box_vals           TYPE STANDARD TABLE OPTIONAL
        charts             TYPE STANDARD TABLE OPTIONAL
        columns            TYPE STANDARD TABLE OPTIONAL
        curves             TYPE STANDARD TABLE OPTIONAL
        curve_vals         TYPE STANDARD TABLE OPTIONAL
        deletions          TYPE STANDARD TABLE OPTIONAL
        links              TYPE STANDARD TABLE OPTIONAL
        link_vals          TYPE STANDARD TABLE OPTIONAL
        nodes              TYPE STANDARD TABLE OPTIONAL
        node_vals          TYPE STANDARD TABLE OPTIONAL
        positions          TYPE STANDARD TABLE OPTIONAL
        segments           TYPE STANDARD TABLE OPTIONAL.

    METHODS set_function_code
      IMPORTING
        function_code TYPE sy-ucomm
      EXPORTING
        return        TYPE i.

    METHODS get_control_handle
      EXPORTING
        control_handle TYPE cntl_handle.

  PRIVATE SECTION.
    DATA mv_function_code TYPE sy-ucomm.

ENDCLASS.

CLASS cl_gui_barchart IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    zcl_gg_gui_runtime=>initialize(
      control = me
      parent  = parent
      kind    = 'BARCHART' ).
  ENDMETHOD.

  METHOD graphic_pbo.
* The bar chart has no frontend graphic here, so there is nothing to start.
    RETURN.
  ENDMETHOD.

  METHOD graphic_pai.
* No graphic ran, so no command comes back and the tables are left as they are.
    CLEAR graph_cmd.
    CLEAR graph_cmd_info.
    CLEAR gr_sel_field.
    CLEAR layer_type.
    CLEAR settings.
    CLEAR symboltype.
    CLEAR mv_function_code.
  ENDMETHOD.

  METHOD set_function_code.
    mv_function_code = function_code.
    return = 0.
  ENDMETHOD.

  METHOD get_control_handle.
    CLEAR control_handle.
  ENDMETHOD.

ENDCLASS.
