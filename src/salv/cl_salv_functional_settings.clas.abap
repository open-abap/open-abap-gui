CLASS cl_salv_functional_settings DEFINITION PUBLIC.
  PUBLIC SECTION.
    METHODS get_hyperlinks
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_hyperlinks.

    METHODS get_specific_groups
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_specific_groups.

    METHODS get_tooltips
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_tooltips.
  PRIVATE SECTION.
    DATA mo_hyperlinks TYPE REF TO cl_salv_hyperlinks.
    DATA mo_specific_groups TYPE REF TO cl_salv_specific_groups.
    DATA mo_tooltips TYPE REF TO cl_salv_tooltips.
ENDCLASS.

CLASS cl_salv_functional_settings IMPLEMENTATION.
  METHOD get_hyperlinks.
    IF mo_hyperlinks IS NOT BOUND.
      mo_hyperlinks = NEW cl_salv_hyperlinks( ).
    ENDIF.
    value = mo_hyperlinks.
  ENDMETHOD.

  METHOD get_specific_groups.
    IF mo_specific_groups IS NOT BOUND.
      mo_specific_groups = NEW cl_salv_specific_groups( ).
    ENDIF.
    value = mo_specific_groups.
  ENDMETHOD.

  METHOD get_tooltips.
    IF mo_tooltips IS NOT BOUND.
      mo_tooltips = NEW cl_salv_tooltips( ).
    ENDIF.
    value = mo_tooltips.
  ENDMETHOD.
ENDCLASS.
