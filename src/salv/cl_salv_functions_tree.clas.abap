* The functions of a SALV tree.
CLASS cl_salv_functions_tree DEFINITION PUBLIC INHERITING FROM cl_salv_functions GLOBAL FRIENDS cl_salv_tree.
  PUBLIC SECTION.

    METHODS set_group_aggregation
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_group_column
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_group_layout
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_group_print
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_expand
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_collapse
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_find
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_help
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_print_view
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_print_all
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_print_view_preview
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_print_all_preview
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_layout_change
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_layout_load
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_layout_maintain
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_layout_save
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_aggregation_average
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_aggregation_maximum
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_aggregation_minimum
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_aggregation_total
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_aggregation
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_column_optimize
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_column_invisible
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

  PROTECTED SECTION.
    METHODS generic_functions REDEFINITION.

ENDCLASS.

CLASS cl_salv_functions_tree IMPLEMENTATION.
  METHOD set_group_aggregation.
    set_generic( names   = VALUE #(
                   ( if_salv_c_function_tree=>agg )
                   ( if_salv_c_function_tree=>agg_totals )
                   ( if_salv_c_function_tree=>agg_average )
                   ( if_salv_c_function_tree=>agg_min )
                   ( if_salv_c_function_tree=>agg_max ) )
                 value   = value
                 flavour = if_salv_c_flavour=>group ).
  ENDMETHOD.

  METHOD set_group_column.
    set_generic( names   = VALUE #(
                   ( if_salv_c_function_tree=>optimize )
                   ( if_salv_c_function_tree=>invisible ) )
                 value   = value
                 flavour = if_salv_c_flavour=>group ).
  ENDMETHOD.

  METHOD set_group_layout.
    set_generic( names   = VALUE #(
                   ( if_salv_c_function_tree=>layout_change )
                   ( if_salv_c_function_tree=>layout_load )
                   ( if_salv_c_function_tree=>layout_save )
                   ( if_salv_c_function_tree=>layout_maintain ) )
                 value   = value
                 flavour = if_salv_c_flavour=>group ).
  ENDMETHOD.

  METHOD set_group_print.
    set_generic( names   = VALUE #(
                   ( if_salv_c_function_tree=>print_view )
                   ( if_salv_c_function_tree=>print_all )
                   ( if_salv_c_function_tree=>print_view_preview )
                   ( if_salv_c_function_tree=>print_all_preview ) )
                 value   = value
                 flavour = if_salv_c_flavour=>group ).
  ENDMETHOD.

  METHOD set_expand.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>expand ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_collapse.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>collapse ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_find.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>find ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_help.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>help ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_print_view.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>print_view ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_print_all.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>print_all ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_print_view_preview.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>print_view_preview ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_print_all_preview.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>print_all_preview ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_layout_change.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>layout_change ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_layout_load.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>layout_load ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_layout_maintain.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>layout_maintain ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_layout_save.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>layout_save ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_aggregation_average.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>agg_average ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_aggregation_maximum.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>agg_max ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_aggregation_minimum.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>agg_min ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_aggregation_total.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>agg_totals ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_aggregation.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>agg ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_column_optimize.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>optimize ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD set_column_invisible.
    set_generic( names   = VALUE #( ( if_salv_c_function_tree=>invisible ) )
                 value   = value
                 flavour = if_salv_c_flavour=>single ).
  ENDMETHOD.

  METHOD generic_functions.
    result = VALUE #(
      ( if_salv_c_function_tree=>expand )
      ( if_salv_c_function_tree=>collapse )
      ( if_salv_c_function_tree=>find )
      ( if_salv_c_function_tree=>agg )
      ( if_salv_c_function_tree=>agg_totals )
      ( if_salv_c_function_tree=>agg_average )
      ( if_salv_c_function_tree=>agg_min )
      ( if_salv_c_function_tree=>agg_max )
      ( if_salv_c_function_tree=>print_view )
      ( if_salv_c_function_tree=>print_all )
      ( if_salv_c_function_tree=>print_view_preview )
      ( if_salv_c_function_tree=>print_all_preview )
      ( if_salv_c_function_tree=>layout_change )
      ( if_salv_c_function_tree=>layout_load )
      ( if_salv_c_function_tree=>layout_save )
      ( if_salv_c_function_tree=>layout_maintain )
      ( if_salv_c_function_tree=>optimize )
      ( if_salv_c_function_tree=>invisible )
      ( if_salv_c_function_tree=>help ) ).
  ENDMETHOD.

ENDCLASS.
