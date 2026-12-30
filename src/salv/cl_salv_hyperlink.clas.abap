CLASS cl_salv_hyperlink DEFINITION PUBLIC.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        handle    TYPE salv_de_hyperlink_handle
        hyperlink TYPE clike OPTIONAL.

    METHODS get_handle
      RETURNING
        VALUE(value) TYPE salv_de_hyperlink_handle.

    METHODS get_hyperlink
      RETURNING
        VALUE(value) TYPE string.

    METHODS set_hyperlink
      IMPORTING
        value TYPE clike.

  PRIVATE SECTION.
    DATA mv_handle TYPE salv_de_hyperlink_handle.
    DATA mv_hyperlink TYPE string.
ENDCLASS.

CLASS cl_salv_hyperlink IMPLEMENTATION.
  METHOD constructor.
    mv_handle = handle.
    mv_hyperlink = hyperlink.
  ENDMETHOD.

  METHOD get_handle.
    value = mv_handle.
  ENDMETHOD.

  METHOD get_hyperlink.
    value = mv_hyperlink.
  ENDMETHOD.

  METHOD set_hyperlink.
    mv_hyperlink = value.
  ENDMETHOD.
ENDCLASS.
