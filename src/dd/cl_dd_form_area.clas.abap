CLASS cl_dd_form_area DEFINITION PUBLIC INHERITING FROM cl_dd_area
  GLOBAL FRIENDS cl_dd_area.
  PUBLIC SECTION.

    METHODS add_button
      IMPORTING
        label    TYPE string OPTIONAL
        sap_icon TYPE any OPTIONAL
        tooltip  TYPE string OPTIONAL
        name     TYPE any OPTIONAL
        sub_area TYPE REF TO cl_dd_area OPTIONAL
        tabindex TYPE i OPTIONAL
        hotkey   TYPE any OPTIONAL
      EXPORTING
        button   TYPE REF TO cl_dd_button_element.

    METHODS add_input_element
      IMPORTING
        value         TYPE any OPTIONAL
        name          TYPE any OPTIONAL
        size          TYPE i OPTIONAL
        maxlength     TYPE i OPTIONAL
        sub_area      TYPE REF TO cl_dd_area OPTIONAL
        tooltip       TYPE string OPTIONAL
        tabindex      TYPE i OPTIONAL
        hotkey        TYPE any OPTIONAL
        a11y_label    TYPE string OPTIONAL
      EXPORTING
        input_element TYPE REF TO cl_dd_input_element.

    METHODS add_select_element
      IMPORTING
        name           TYPE sdydo_element_name OPTIONAL
        value          TYPE sdydo_value OPTIONAL
        options        TYPE sdydo_option_tab OPTIONAL
        sub_area       TYPE REF TO cl_dd_area OPTIONAL
        tooltip        TYPE string OPTIONAL
        tabindex       TYPE i OPTIONAL
        hotkey         TYPE sdydo_c1 OPTIONAL
        a11y_label     TYPE string OPTIONAL
      EXPORTING
        select_element TYPE REF TO cl_dd_select_element.

    METHODS disable_button
      IMPORTING
        button TYPE REF TO cl_dd_button_element.

  PROTECTED SECTION.
    METHODS render_html REDEFINITION.

  PRIVATE SECTION.
* An element is in the form, also when it is put into a part of it, such as a
* column of a table.
    METHODS append_element
      IMPORTING
        io_element TYPE REF TO cl_dd_element
        io_area    TYPE REF TO cl_dd_area.
ENDCLASS.

CLASS cl_dd_form_area IMPLEMENTATION.
  METHOD append_element.
    IF io_area IS BOUND.
      io_area->append_part( VALUE #( element = io_element ) ).
    ELSE.
      append_part( VALUE #( element = io_element ) ).
    ENDIF.
  ENDMETHOD.

  METHOD render_html.
    result = |<form class="gg-dd-form">{ super->render_html( abap_true ) }</form>|.
  ENDMETHOD.

  METHOD disable_button.
    button->disable_button( ).
  ENDMETHOD.

  METHOD add_input_element.
    input_element = NEW cl_dd_input_element( ).
    input_element->name = name.
    input_element->value = value.
    input_element->size = size.
    input_element->maxlength = maxlength.
    input_element->tooltip = tooltip.
    input_element->tabindex = tabindex.
    input_element->hotkey = hotkey.
    input_element->a11y_label = a11y_label.
    append_element( io_element = input_element
                    io_area    = sub_area ).
  ENDMETHOD.

  METHOD add_select_element.
    select_element = NEW cl_dd_select_element( ).
    select_element->name = name.
    select_element->value = value.
    select_element->options = options.
    select_element->tooltip = tooltip.
    select_element->tabindex = tabindex.
    select_element->hotkey = hotkey.
    select_element->a11y_label = a11y_label.
    append_element( io_element = select_element
                    io_area    = sub_area ).
  ENDMETHOD.

  METHOD add_button.
    button = NEW cl_dd_button_element( ).
    button->name = name.
    button->label = label.
    button->tooltip = tooltip.
    button->tabindex = tabindex.
    button->hotkey = hotkey.
    IF sap_icon IS NOT INITIAL.
      button->icon_html = render_icon_html( sap_icon         = sap_icon
                                            alternative_text = tooltip ).
    ENDIF.
    append_element( io_element = button
                    io_area    = sub_area ).
  ENDMETHOD.

ENDCLASS.
