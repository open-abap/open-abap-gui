CLASS zcl_gg_gui_runtime DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_field,
             name  TYPE string,
             value TYPE string,
           END OF ty_field.
    TYPES ty_fields TYPE STANDARD TABLE OF ty_field WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_sapevent,
             url          TYPE string,
             action_field TYPE string,
             fields       TYPE ty_fields,
           END OF ty_sapevent.

    CLASS-METHODS initialize
      IMPORTING
        control TYPE REF TO cl_gui_control
        parent  TYPE REF TO cl_gui_container OPTIONAL
        kind    TYPE string DEFAULT 'CONTROL'.

    CLASS-METHODS render_html
      IMPORTING
        iv_document        TYPE abap_bool DEFAULT abap_true
        iv_container_name  TYPE string OPTIONAL
        is_sapevent        TYPE ty_sapevent OPTIONAL
        iv_without_dialogs TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)      TYPE string.

    CLASS-METHODS render_dialogs_html
      IMPORTING
        is_sapevent   TYPE ty_sapevent OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

* The containers docked at a screen: their markup, the space they take on each
* side, and the custom properties of the page that hold it.
    TYPES: BEGIN OF ty_docks,
             html   TYPE string,
             style  TYPE string,
             docked TYPE abap_bool,
             left   TYPE string,
             top    TYPE string,
             right  TYPE string,
             bottom TYPE string,
           END OF ty_docks.

    CLASS-METHODS render_docks
      IMPORTING
        iv_screen     TYPE string OPTIONAL
        is_sapevent   TYPE ty_sapevent OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_docks.

    CLASS-METHODS has_content
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS clear.

    CLASS-METHODS save_state
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS restore_state
      IMPORTING
        state TYPE REF TO data.

    CLASS-METHODS set_external_html
      IMPORTING
        html TYPE string.

    CLASS-METHODS clear_external_html.

* A list on the full screen has no toolbar of its own: its functions are the
* menus and keys of the GUI status. A function without a ucomm is a separator.
    TYPES: BEGIN OF ty_screen_function,
             menu     TYPE string,
             submenu  TYPE string,
             text     TYPE string,
             ucomm    TYPE string,
             event    TYPE string,
             command  TYPE string,
             key      TYPE string,
             disabled TYPE abap_bool,
           END OF ty_screen_function.
    TYPES ty_screen_functions TYPE STANDARD TABLE OF ty_screen_function WITH DEFAULT KEY.

    CLASS-METHODS get_screen_functions
      RETURNING
        VALUE(result) TYPE ty_screen_functions.

* The GUI statuses of a program that shows one of them on a full-screen list
* (SET_SCREEN_STATUS): the program registers them when it is loaded.
    CLASS-METHODS register_status
      IMPORTING
        iv_program TYPE csequence
        is_status  TYPE zif_gg_session_types_v1=>ty_gui_status.

    CLASS-METHODS find_status
      IMPORTING
        iv_program    TYPE csequence
        iv_status     TYPE csequence
      RETURNING
        VALUE(result) TYPE zif_gg_session_types_v1=>ty_gui_status.

* The entries a value help of the ALV offers. The browser cannot stop the
* program while the user picks one, so the page shows them once the event is
* through, as it does for F4IF_INT_TABLE_VALUE_REQUEST.
    CLASS-METHODS offer_help_values
      IMPORTING
        it_values TYPE zif_gg_dynpro_types_v1=>ty_values.

    CLASS-METHODS get_help_values
      RETURNING
        VALUE(result) TYPE zif_gg_dynpro_types_v1=>ty_values.

* The status of the list on the full screen, if its program gave it one.
    CLASS-METHODS get_screen_status
      RETURNING
        VALUE(result) TYPE zif_gg_session_types_v1=>ty_gui_status.

    CLASS-METHODS set_window_title
      IMPORTING
        title TYPE string.

    CLASS-METHODS escape_html
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS get_control_id
      IMPORTING
        control       TYPE REF TO cl_gui_control
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_registered,
             program TYPE string,
             status  TYPE zif_gg_session_types_v1=>ty_gui_status,
           END OF ty_registered.
    CLASS-DATA gt_registered TYPE STANDARD TABLE OF ty_registered WITH DEFAULT KEY.
    CLASS-DATA gt_help_values TYPE zif_gg_dynpro_types_v1=>ty_values.
ENDCLASS.

CLASS zcl_gg_gui_runtime IMPLEMENTATION.
  METHOD initialize.
    cl_gui_control=>initialize(
      control = control
      parent  = parent
      kind    = kind ).
  ENDMETHOD.

  METHOD render_html.
    result = cl_gui_control=>render_html(
      iv_document        = iv_document
      iv_container_name  = iv_container_name
      is_sapevent        = is_sapevent
      iv_without_dialogs = iv_without_dialogs ).
  ENDMETHOD.

  METHOD render_dialogs_html.
    result = cl_gui_control=>render_dialogs_html( is_sapevent = is_sapevent ).
  ENDMETHOD.

  METHOD render_docks.
    result = cl_gui_control=>render_docks(
      iv_screen   = iv_screen
      is_sapevent = is_sapevent ).
  ENDMETHOD.

  METHOD has_content.
    result = cl_gui_control=>has_content( ).
  ENDMETHOD.

  METHOD clear.
    cl_gui_control=>clear( ).
  ENDMETHOD.

  METHOD save_state.
    result = cl_gui_control=>save_state( ).
  ENDMETHOD.

  METHOD restore_state.
    cl_gui_control=>restore_state( state ).
  ENDMETHOD.

  METHOD set_external_html.
    cl_gui_control=>set_external_html( html ).
  ENDMETHOD.

  METHOD get_screen_functions.
    result = cl_gui_control=>get_screen_functions( ).
  ENDMETHOD.

  METHOD register_status.
    DATA(lv_program) = to_upper( iv_program ).
    LOOP AT gt_registered ASSIGNING FIELD-SYMBOL(<registered>) WHERE program = lv_program.
      IF <registered>-status-status = is_status-status.
        <registered>-status = is_status.
        RETURN.
      ENDIF.
    ENDLOOP.
    APPEND VALUE #( program = lv_program
                    status  = is_status ) TO gt_registered.
  ENDMETHOD.

  METHOD find_status.
    DATA(lv_program) = to_upper( iv_program ).
    LOOP AT gt_registered INTO DATA(ls_registered) WHERE program = lv_program.
      IF ls_registered-status-status = to_upper( iv_status ).
        result = ls_registered-status.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD offer_help_values.
    gt_help_values = it_values.
  ENDMETHOD.

  METHOD get_help_values.
    result = gt_help_values.
  ENDMETHOD.

  METHOD get_screen_status.
    result = cl_gui_control=>get_screen_status( ).
  ENDMETHOD.

  METHOD clear_external_html.
    cl_gui_control=>clear_external_html( ).
  ENDMETHOD.

  METHOD set_window_title.
    cl_gui_control=>set_window_title( title ).
  ENDMETHOD.

  METHOD escape_html.
    result = cl_gui_control=>escape_html( text ).
  ENDMETHOD.

  METHOD get_control_id.
    result = control->control_id.
  ENDMETHOD.
ENDCLASS.
