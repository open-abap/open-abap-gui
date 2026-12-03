CLASS cl_salv_specific_groups DEFINITION PUBLIC.
  PUBLIC SECTION.
    TYPES y_id TYPE c LENGTH 4.
    TYPES y_text TYPE string.

    METHODS add_specific_group
      IMPORTING
        id   TYPE clike
        text TYPE clike
      RAISING
        cx_salv_existing.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_group,
             id   TYPE y_id,
             text TYPE y_text,
           END OF ty_group.
    DATA mt_groups TYPE STANDARD TABLE OF ty_group WITH DEFAULT KEY.
ENDCLASS.

CLASS cl_salv_specific_groups IMPLEMENTATION.
  METHOD add_specific_group.
    DATA ls_group TYPE ty_group.
    ls_group-id = id.
    ls_group-text = text.
    IF line_exists( mt_groups[ id = ls_group-id ] ).
      RAISE EXCEPTION TYPE cx_salv_existing.
    ENDIF.
    APPEND ls_group TO mt_groups.
  ENDMETHOD.
ENDCLASS.
