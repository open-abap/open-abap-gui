INTERFACE if_cached_prop PUBLIC.

  METHODS get_next_prop
    EXPORTING
      propname  TYPE string
      propvalue TYPE string
    EXCEPTIONS
      no_more_props.

  METHODS seek_first_prop
    EXCEPTIONS
      error_seek_first.

  METHODS set_prop
    IMPORTING
      propname  TYPE string
      propvalue TYPE string
    EXCEPTIONS
      error_set_property
      invalid_name
      prop_not_found.

ENDINTERFACE.
