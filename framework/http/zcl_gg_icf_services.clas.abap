CLASS zcl_gg_icf_services DEFINITION PUBLIC FINAL CREATE PUBLIC.

* The other services of the ICF service tree the GUI is served from, which the
* session shell offers to open. The tree is read by express-icf-shim, whose
* class is called dynamically: a system has none, and thousands of services of
* its own, so the shell offers none there.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_service,
             url         TYPE string,
             description TYPE string,
           END OF ty_service.
    TYPES ty_services TYPE STANDARD TABLE OF ty_service WITH DEFAULT KEY.

* As cl_express_icf_services=>ty_listed.
    TYPES: BEGIN OF ty_listed,
             url      TYPE string,
             handlers TYPE string_table,
             docu     TYPE string,
             active   TYPE abap_bool,
           END OF ty_listed.
    TYPES ty_list TYPE STANDARD TABLE OF ty_listed WITH DEFAULT KEY.

* The active services besides the one at iv_base, the path the GUI is served
* at. None when the tree has no service there: the GUI is then served some
* other way, as in the browser preview, and the others need not be reachable.
    CLASS-METHODS others
      IMPORTING
        iv_base            TYPE string
      RETURNING
        VALUE(rt_services) TYPE ty_services.

    CLASS-METHODS others_in
      IMPORTING
        it_list            TYPE ty_list
        iv_base            TYPE string
      RETURNING
        VALUE(rt_services) TYPE ty_services.

ENDCLASS.

CLASS zcl_gg_icf_services IMPLEMENTATION.

  METHOD others.
    DATA lo_tree TYPE REF TO object.
    DATA lt_list TYPE ty_list.
    DATA lv_class_name TYPE string.

    IF iv_base IS INITIAL.
      RETURN.
    ENDIF.
    lv_class_name = 'CL_EXPRESS_ICF_SERVICES'.
    TRY.
        CREATE OBJECT lo_tree TYPE (lv_class_name).
        CALL METHOD lo_tree->('LIST_SERVICES')
          RECEIVING
            rt_list = lt_list.
      CATCH cx_sy_create_object_error cx_sy_dyn_call_error.
        RETURN.
    ENDTRY.
    rt_services = others_in( it_list = lt_list
                             iv_base = iv_base ).
  ENDMETHOD.

  METHOD others_in.
    DATA lv_served TYPE abap_bool.

* A URL of the tree ends with a slash and matches in any case.
    LOOP AT it_list INTO DATA(ls_listed).
      IF to_lower( ls_listed-url ) = to_lower( |{ iv_base }/| ).
        lv_served = abap_true.
      ELSEIF ls_listed-active = abap_true.
        APPEND VALUE #( url         = ls_listed-url
                        description = ls_listed-docu ) TO rt_services.
      ENDIF.
    ENDLOOP.
    IF lv_served = abap_false.
      CLEAR rt_services.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
