CLASS cl_salv_print DEFINITION PUBLIC FINAL.
  PUBLIC SECTION.

    METHODS get_print_control
      RETURNING
        VALUE(value) TYPE alv_s_pctl.

    METHODS set_print_control
      IMPORTING
        value TYPE alv_s_pctl.

    METHODS init_print_control
      CHANGING
        value TYPE alv_s_pctl.

    METHODS is_print_only
      RETURNING
        VALUE(value) TYPE sap_bool.

    METHODS set_print_only
      IMPORTING
        value TYPE sap_bool DEFAULT if_salv_c_bool_sap=>true.

    METHODS is_column_optimization
      RETURNING
        VALUE(value) TYPE sap_bool.

    METHODS set_column_optimization
      IMPORTING
        value TYPE sap_bool DEFAULT if_salv_c_bool_sap=>true.

    METHODS is_coverpage_on
      RETURNING
        VALUE(value) TYPE sap_bool.

    METHODS set_coverpage_on
      IMPORTING
        value TYPE sap_bool DEFAULT if_salv_c_bool_sap=>true.

    METHODS is_listinfo_on
      RETURNING
        VALUE(value) TYPE sap_bool.

    METHODS set_listinfo_on
      IMPORTING
        value TYPE sap_bool DEFAULT if_salv_c_bool_sap=>true.

    METHODS is_print_parameters_enabled
      RETURNING
        VALUE(value) TYPE sap_bool.

    METHODS set_print_parameters_enabled
      IMPORTING
        value TYPE sap_bool DEFAULT if_salv_c_bool_sap=>true.

    METHODS is_selectioninfo_on
      RETURNING
        VALUE(value) TYPE sap_bool.

    METHODS set_selectioninfo_on
      IMPORTING
        callback_program TYPE syrepid.

    METHODS set_report_standard_header_on
      IMPORTING
        value TYPE sap_bool DEFAULT if_salv_c_bool_sap=>true.

  PROTECTED SECTION.
    METHODS get_callback_program
      RETURNING
        VALUE(value) TYPE syrepid.

  PRIVATE SECTION.
    DATA print_ctrl TYPE alv_s_pctl.
    DATA print_only TYPE sap_bool.
    DATA column_optimization TYPE sap_bool.
    DATA coverpage_on TYPE sap_bool.
    DATA listinfo_on TYPE sap_bool.
    DATA print_parameters_enabled TYPE sap_bool.
    DATA report_standard_header_on TYPE sap_bool.
    DATA selectioninfo_on TYPE sap_bool.
    DATA callback_program TYPE syrepid.
ENDCLASS.

CLASS cl_salv_print IMPLEMENTATION.

  METHOD get_print_control.
    value = print_ctrl.
  ENDMETHOD.

  METHOD set_print_control.
    print_ctrl = value.
  ENDMETHOD.

  METHOD init_print_control.
    CLEAR value.
  ENDMETHOD.

  METHOD is_print_only.
    value = print_only.
  ENDMETHOD.

  METHOD set_print_only.
    print_only = value.
  ENDMETHOD.

  METHOD is_column_optimization.
    value = column_optimization.
  ENDMETHOD.

  METHOD set_column_optimization.
    column_optimization = value.
  ENDMETHOD.

  METHOD is_coverpage_on.
    value = coverpage_on.
  ENDMETHOD.

  METHOD set_coverpage_on.
    coverpage_on = value.
  ENDMETHOD.

  METHOD is_listinfo_on.
    value = listinfo_on.
  ENDMETHOD.

  METHOD set_listinfo_on.
    listinfo_on = value.
  ENDMETHOD.

  METHOD is_print_parameters_enabled.
    value = print_parameters_enabled.
  ENDMETHOD.

  METHOD set_print_parameters_enabled.
    print_parameters_enabled = value.
  ENDMETHOD.

  METHOD is_selectioninfo_on.
    value = selectioninfo_on.
  ENDMETHOD.

  METHOD set_selectioninfo_on.
    me->callback_program = callback_program.
    selectioninfo_on = xsdbool( callback_program IS NOT INITIAL ).
  ENDMETHOD.

  METHOD set_report_standard_header_on.
    report_standard_header_on = value.
  ENDMETHOD.

  METHOD get_callback_program.
    value = callback_program.
  ENDMETHOD.

ENDCLASS.
