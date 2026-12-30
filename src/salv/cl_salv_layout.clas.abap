CLASS cl_salv_layout DEFINITION PUBLIC GLOBAL FRIENDS cl_salv_table cl_salv_tree.
  PUBLIC SECTION.
    CONSTANTS true TYPE abap_bool VALUE abap_true.
    CONSTANTS false TYPE abap_bool VALUE abap_false.
    CONSTANTS restrict_user_independant TYPE salv_de_layout_restriction VALUE if_salv_c_layout=>restrict_user_independant.
    CONSTANTS restrict_user_dependant TYPE salv_de_layout_restriction VALUE if_salv_c_layout=>restrict_user_dependant.
    CONSTANTS restrict_none TYPE salv_de_layout_restriction VALUE if_salv_c_layout=>restrict_none.

    METHODS f4_layouts
      RETURNING
        VALUE(value) TYPE salv_s_layout.

    METHODS get_current_layout
      RETURNING
        VALUE(value) TYPE salv_s_layout.

    METHODS get_default_layout
      RETURNING
        VALUE(value) TYPE salv_s_layout.

    METHODS get_initial_layout
      RETURNING
        VALUE(value) TYPE disvariant-variant.

    METHODS get_key
      RETURNING
        VALUE(value) TYPE salv_s_layout_key.

    METHODS get_layouts
      RETURNING
        VALUE(value) TYPE salv_t_layout_info.

    METHODS get_save_restriction
      RETURNING
        VALUE(value) TYPE salv_de_layout_restriction.

    METHODS has_default
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_default
      IMPORTING
        value TYPE abap_bool.

    METHODS set_initial_layout
      IMPORTING
        value TYPE disvariant-variant.

    METHODS set_key
      IMPORTING
        value TYPE salv_s_layout_key.

    METHODS set_save_restriction
      IMPORTING
        value TYPE salv_de_layout_restriction DEFAULT if_salv_c_layout=>restrict_none.

  PRIVATE SECTION.
    DATA ms_key TYPE salv_s_layout_key.
    DATA mv_save_restriction TYPE salv_de_layout_restriction.
    DATA mv_default TYPE abap_bool.
    DATA mv_initial_layout TYPE disvariant-variant.
    DATA ms_current_layout TYPE salv_s_layout.

* The variant and the kind of layouts the user may save, for the grid.
    METHODS variant
      EXPORTING
        es_variant TYPE disvariant
        ev_save    TYPE char1.
ENDCLASS.

CLASS cl_salv_layout IMPLEMENTATION.
  METHOD f4_layouts.
    DATA(ls_info) = cl_salv_layout_service=>f4_layouts( s_key    = ms_key
                                                        restrict = mv_save_restriction ).
    MOVE-CORRESPONDING ls_info TO value.
  ENDMETHOD.

  METHOD get_current_layout.
    value = ms_current_layout.
  ENDMETHOD.

  METHOD get_default_layout.
    DATA(ls_info) = cl_salv_layout_service=>get_default_layout( s_key    = ms_key
                                                                restrict = mv_save_restriction ).
    MOVE-CORRESPONDING ls_info TO value.
  ENDMETHOD.

  METHOD get_initial_layout.
    value = mv_initial_layout.
  ENDMETHOD.

  METHOD get_key.
    value = ms_key.
  ENDMETHOD.

  METHOD get_layouts.
    value = cl_salv_layout_service=>get_layouts( s_key    = ms_key
                                                 restrict = mv_save_restriction ).
  ENDMETHOD.

  METHOD get_save_restriction.
    value = mv_save_restriction.
  ENDMETHOD.

  METHOD has_default.
    value = mv_default.
  ENDMETHOD.

  METHOD set_default.
    mv_default = value.
  ENDMETHOD.

  METHOD set_initial_layout.
    mv_initial_layout = value.
  ENDMETHOD.

  METHOD set_key.
    ms_key = value.
  ENDMETHOD.

  METHOD set_save_restriction.
    mv_save_restriction = value.
  ENDMETHOD.

  METHOD variant.
    CLEAR es_variant.
    es_variant-report = ms_key-report.
    es_variant-handle = ms_key-handle.
    es_variant-log_group = ms_key-logical_group.
    ev_save = SWITCH #( mv_save_restriction
      WHEN if_salv_c_layout=>restrict_user_independant THEN 'X'
      WHEN if_salv_c_layout=>restrict_user_dependant THEN 'U'
      WHEN if_salv_c_layout=>restrict_none THEN 'A' ).
  ENDMETHOD.

ENDCLASS.
