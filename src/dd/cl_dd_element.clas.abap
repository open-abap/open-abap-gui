CLASS cl_dd_element DEFINITION PUBLIC
  GLOBAL FRIENDS cl_dd_area cl_dd_document.
  PUBLIC SECTION.
    DATA name TYPE sdydo_element_name.

    METHODS constructor.

  PROTECTED SECTION.
* How the frontend names the element; the names of the program can be missing
* or used twice.
    DATA mv_id TYPE string.
    DATA tooltip TYPE string.
    DATA tabindex TYPE i.
    DATA hotkey TYPE string.

    METHODS render_html
      IMPORTING
        iv_in_form    TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

* The user used the element: ACTION is what the element put into its HTML.
    METHODS handle
      IMPORTING
        iv_action TYPE string.

* What the user entered.
    METHODS receive
      IMPORTING
        iv_value TYPE string.

    METHODS action
      IMPORTING
        iv_action     TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS common_attributes
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS escape_html
      IMPORTING
        value         TYPE any
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
* What the sapevents of the elements start with.
    CONSTANTS c_action TYPE string VALUE `DD_`.

    CLASS-DATA gv_last_id TYPE i.
ENDCLASS.

CLASS cl_dd_element IMPLEMENTATION.
  METHOD constructor.
    gv_last_id = gv_last_id + 1.
    mv_id = |DD{ gv_last_id }|.
  ENDMETHOD.

  METHOD render_html.
    CLEAR result.
  ENDMETHOD.

  METHOD handle.
    RETURN.
  ENDMETHOD.

  METHOD receive.
    RETURN.
  ENDMETHOD.

  METHOD action.
    result = |sapevent:{ c_action }{ iv_action }_{ mv_id }|.
  ENDMETHOD.

  METHOD common_attributes.
    result = COND string( WHEN tooltip IS NOT INITIAL THEN | title="{ escape_html( tooltip ) }"| )
      && COND string( WHEN tabindex <> 0 THEN | tabindex="{ tabindex }"| )
      && COND string( WHEN hotkey IS NOT INITIAL THEN | accesskey="{ escape_html( hotkey ) }"| ).
  ENDMETHOD.

  METHOD escape_html.
    result = zcl_gg_gui_runtime=>escape_html( CONV string( value ) ).
  ENDMETHOD.
ENDCLASS.
