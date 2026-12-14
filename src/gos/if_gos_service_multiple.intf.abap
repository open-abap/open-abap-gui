INTERFACE if_gos_service_multiple PUBLIC.

  DATA gp_active TYPE abap_bool.
  DATA gp_default_exists TYPE abap_bool.

  METHODS execute_function
    IMPORTING
      ip_fcode TYPE ui_func
    EXCEPTIONS
      failed.

  METHODS get_function_list
    EXPORTING
      et_functions TYPE STANDARD TABLE
    EXCEPTIONS
      failed.

ENDINTERFACE.
