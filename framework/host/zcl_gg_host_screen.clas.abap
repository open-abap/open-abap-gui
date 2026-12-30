CLASS zcl_gg_host_screen DEFINITION PUBLIC FINAL CREATE PUBLIC.

* Selection screen builder that records values, mutable states, and all
* operation-specific layout data needed by the HTML renderer.

  PUBLIC SECTION.
    INTERFACES zif_gg_sel_screen_builder_v1.

    TYPES: BEGIN OF ty_block,
             block  TYPE zif_gg_selection_screen_types=>ty_block,
             depth  TYPE i,
             parent TYPE i,
             screen TYPE zif_gg_selection_screen_types=>ty_screen_number,
           END OF ty_block.
    TYPES ty_blocks TYPE STANDARD TABLE OF ty_block WITH DEFAULT KEY.

    TYPES ty_screens TYPE STANDARD TABLE OF zif_gg_selection_screen_types=>ty_screen
      WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_tab,
             block     TYPE zif_gg_selection_screen_types=>ty_name,
             name      TYPE zif_gg_selection_screen_types=>ty_name,
             text      TYPE string,
             subscreen TYPE zif_gg_selection_screen_types=>ty_name,
             ucomm     TYPE zif_gg_selection_screen_types=>ty_ucomm,
             selected  TYPE abap_bool,
           END OF ty_tab.
    TYPES ty_tabs TYPE STANDARD TABLE OF ty_tab WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_element,
             kind              TYPE string,
             name              TYPE zif_gg_selection_screen_types=>ty_name,
             text              TYPE string,
             ucomm             TYPE zif_gg_selection_screen_types=>ty_ucomm,
             number            TYPE i,
             lines             TYPE i,
             subscreen         TYPE zif_gg_selection_screen_types=>ty_name,
             screen            TYPE zif_gg_selection_screen_types=>ty_screen_number,
             as_window         TYPE abap_bool,
             as_subscreen      TYPE abap_bool,
             position          TYPE i,
             length            TYPE i,
             line              TYPE i,
             block_depth       TYPE i,
             block             TYPE i,
             visible_length    TYPE i,
             for_field         TYPE zif_gg_selection_screen_types=>ty_name,
             modif_id          TYPE zif_gg_selection_screen_types=>ty_modif_id,
             data_type         TYPE zif_gg_selection_screen_types=>ty_data_type,
             fixed_values      TYPE zif_gg_selection_screen_types=>ty_fixed_values,
             no_extension      TYPE abap_bool,
             no_intervals      TYPE abap_bool,
             value_help        TYPE abap_bool,
             dictionary_values TYPE zif_gg_selection_screen_types=>ty_fixed_values,
           END OF ty_element.
    TYPES ty_elements TYPE STANDARD TABLE OF ty_element WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_snapshot,
             screen       TYPE zif_gg_selection_screen_types=>ty_screen_number,
             screens      TYPE ty_screens,
             blocks       TYPE ty_blocks,
             elements     TYPE ty_elements,
             tabs         TYPE ty_tabs,
             values       TYPE zif_gg_selection_screen_types=>ty_values,
             states       TYPE zif_gg_selection_screen_types=>ty_states,
             selected_tab TYPE zif_gg_selection_screen_types=>ty_name,
           END OF ty_snapshot.

    METHODS get_values
      RETURNING
        VALUE(rt_values) TYPE zif_gg_selection_screen_types=>ty_values.

    METHODS get_blocks
      RETURNING
        VALUE(rt_blocks) TYPE ty_blocks.

    METHODS get_screens
      RETURNING
        VALUE(rt_screens) TYPE ty_screens.

    METHODS get_tabs
      RETURNING
        VALUE(rt_tabs) TYPE ty_tabs.

    METHODS select_tab
      IMPORTING
        iv_ucomm TYPE zif_gg_selection_screen_types=>ty_ucomm.

    METHODS get_snapshot
      IMPORTING
        iv_screen          TYPE zif_gg_selection_screen_types=>ty_screen_number OPTIONAL
        it_values          TYPE zif_gg_selection_screen_types=>ty_values OPTIONAL
        it_states          TYPE zif_gg_selection_screen_types=>ty_states OPTIONAL
      RETURNING
        VALUE(rs_snapshot) TYPE ty_snapshot.

    METHODS get_elements
      RETURNING
        VALUE(rt_elements) TYPE ty_elements.

    METHODS get_states
      RETURNING
        VALUE(rt_states) TYPE zif_gg_selection_screen_types=>ty_states.

  PRIVATE SECTION.
    DATA mt_values TYPE zif_gg_selection_screen_types=>ty_values.
    DATA mt_blocks TYPE ty_blocks.
    DATA mt_screens TYPE ty_screens.
    DATA mt_tabs TYPE ty_tabs.
    DATA mt_elements TYPE ty_elements.
    DATA mt_states TYPE zif_gg_selection_screen_types=>ty_states.
    DATA mv_block_depth TYPE i.
    DATA mt_block_stack TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA mv_line TYPE i.
    DATA mv_position TYPE i.
    DATA mv_in_line TYPE abap_bool.
    DATA mv_screen TYPE zif_gg_selection_screen_types=>ty_screen_number.
    DATA mv_tabbed_block TYPE zif_gg_selection_screen_types=>ty_name.

    METHODS add_value
      IMPORTING
        iv_name  TYPE zif_gg_selection_screen_types=>ty_name
        iv_value TYPE string OPTIONAL
        is_range TYPE zif_gg_selection_screen_types=>ty_range OPTIONAL.

    METHODS add_element
      IMPORTING
        iv_kind           TYPE string
        iv_name           TYPE zif_gg_selection_screen_types=>ty_name OPTIONAL
        iv_text           TYPE string OPTIONAL
        iv_ucomm          TYPE zif_gg_selection_screen_types=>ty_ucomm OPTIONAL
        iv_number         TYPE i OPTIONAL
        iv_lines          TYPE i OPTIONAL
        iv_subscreen      TYPE zif_gg_selection_screen_types=>ty_name OPTIONAL
        iv_screen         TYPE zif_gg_selection_screen_types=>ty_screen_number OPTIONAL
        iv_as_window      TYPE abap_bool OPTIONAL
        iv_as_subscreen   TYPE abap_bool OPTIONAL
        iv_position       TYPE i OPTIONAL
        iv_length         TYPE i OPTIONAL
        iv_visible_length TYPE i OPTIONAL
        iv_for_field      TYPE zif_gg_selection_screen_types=>ty_name OPTIONAL
        iv_modif_id       TYPE zif_gg_selection_screen_types=>ty_modif_id OPTIONAL
        iv_no_extension   TYPE abap_bool OPTIONAL
        iv_no_intervals   TYPE abap_bool OPTIONAL
        iv_value_help     TYPE abap_bool OPTIONAL
        is_data_type      TYPE zif_gg_selection_screen_types=>ty_data_type OPTIONAL
        it_fixed_values   TYPE zif_gg_selection_screen_types=>ty_fixed_values OPTIONAL.

* What F4 offers for a field the program has no value request event for: the
* fixed values of its domain.
    METHODS dictionary_values
      IMPORTING
        iv_value_help    TYPE abap_bool
        is_data_type     TYPE zif_gg_selection_screen_types=>ty_data_type
      RETURNING
        VALUE(rt_values) TYPE zif_gg_selection_screen_types=>ty_fixed_values.

    METHODS add_state
      IMPORTING
        iv_name         TYPE zif_gg_selection_screen_types=>ty_name
        iv_text         TYPE string OPTIONAL
        iv_modif_id     TYPE zif_gg_selection_screen_types=>ty_modif_id OPTIONAL
        iv_memory_id    TYPE zif_gg_selection_screen_types=>ty_name OPTIONAL
        iv_search_help  TYPE zif_gg_selection_screen_types=>ty_name OPTIONAL
        iv_lower_case   TYPE abap_bool OPTIONAL
        iv_no_display   TYPE abap_bool OPTIONAL
        iv_value_help   TYPE abap_bool OPTIONAL
        iv_password     TYPE abap_bool OPTIONAL
        iv_group1       TYPE zif_gg_selection_screen_types=>ty_group OPTIONAL
        it_fixed_values TYPE zif_gg_selection_screen_types=>ty_fixed_values OPTIONAL
        iv_obligatory   TYPE abap_bool OPTIONAL.

ENDCLASS.

CLASS zcl_gg_host_screen IMPLEMENTATION.

  METHOD get_values.
    rt_values = mt_values.
  ENDMETHOD.

  METHOD get_blocks.
    rt_blocks = mt_blocks.
  ENDMETHOD.

  METHOD get_screens.
    rt_screens = mt_screens.
  ENDMETHOD.

  METHOD get_tabs.
    rt_tabs = mt_tabs.
  ENDMETHOD.

  METHOD select_tab.
* Only a tab's own command changes the tab; any other leaves it.
    IF NOT line_exists( mt_tabs[ ucomm = iv_ucomm ] ).
      RETURN.
    ENDIF.
    LOOP AT mt_tabs ASSIGNING FIELD-SYMBOL(<ls_tab>).
      <ls_tab>-selected = xsdbool( <ls_tab>-ucomm = iv_ucomm ).
    ENDLOOP.
  ENDMETHOD.

  METHOD get_snapshot.
    rs_snapshot-screen = iv_screen.
    IF rs_snapshot-screen IS INITIAL.
      rs_snapshot-screen = mv_screen.
    ENDIF.
    rs_snapshot-screens = mt_screens.
    rs_snapshot-blocks = mt_blocks.
    rs_snapshot-elements = mt_elements.
    rs_snapshot-tabs = mt_tabs.
    rs_snapshot-values = mt_values.
    rs_snapshot-states = mt_states.
    IF it_values IS NOT INITIAL.
      rs_snapshot-values = it_values.
    ENDIF.
    IF it_states IS NOT INITIAL.
      rs_snapshot-states = it_states.
    ENDIF.
    READ TABLE mt_tabs INTO DATA(ls_tab) WITH KEY selected = abap_true.
    IF sy-subrc <> 0.
      READ TABLE mt_tabs INTO ls_tab INDEX 1.
    ENDIF.
    IF sy-subrc = 0.
      rs_snapshot-selected_tab = ls_tab-name.
    ENDIF.
  ENDMETHOD.

  METHOD get_elements.
    rt_elements = mt_elements.
  ENDMETHOD.

  METHOD get_states.
    rt_states = mt_states.
  ENDMETHOD.

  METHOD add_element.
    DATA ls_element TYPE ty_element.

    ls_element-kind = iv_kind.
    ls_element-name = iv_name.
    ls_element-text = iv_text.
    ls_element-ucomm = iv_ucomm.
    ls_element-number = iv_number.
    ls_element-lines = iv_lines.
    ls_element-subscreen = iv_subscreen.
    ls_element-screen = iv_screen.
    ls_element-as_window = iv_as_window.
    ls_element-as_subscreen = iv_as_subscreen.
    ls_element-position = iv_position.
    ls_element-length = iv_length.
* Only elements between BEGIN OF LINE and END OF LINE share a line; any other
* element is a line of its own, even after a SKIP or an earlier line block.
    IF mv_in_line = abap_true.
      ls_element-line = mv_line.
    ENDIF.
    ls_element-block_depth = mv_block_depth.
    READ TABLE mt_block_stack INTO ls_element-block INDEX lines( mt_block_stack ).
    ls_element-visible_length = iv_visible_length.
    ls_element-for_field = iv_for_field.
    ls_element-modif_id = iv_modif_id.
    ls_element-data_type = is_data_type.
    ls_element-fixed_values = it_fixed_values.
    ls_element-no_extension = iv_no_extension.
    ls_element-no_intervals = iv_no_intervals.
    IF iv_kind = 'PARAMETER' OR iv_kind = 'SELECT_OPTION'.
      ls_element-dictionary_values = dictionary_values(
        iv_value_help = iv_value_help
        is_data_type  = is_data_type ).
    ENDIF.
    ls_element-value_help = xsdbool( iv_value_help = abap_true
                                     OR ls_element-dictionary_values IS NOT INITIAL ).
    IF ls_element-screen IS INITIAL.
      ls_element-screen = mv_screen.
      IF ls_element-screen IS INITIAL.
        ls_element-screen = '1000'.
      ENDIF.
    ENDIF.
    APPEND ls_element TO mt_elements.
  ENDMETHOD.

  METHOD dictionary_values.
    IF iv_value_help = abap_false.
      rt_values = zcl_gg_host_compatibility=>domain_fixed_values( is_data_type-rollname ).
    ENDIF.
  ENDMETHOD.

  METHOD add_value.
    DATA ls_value TYPE zif_gg_selection_screen_types=>ty_value.

    ls_value-name  = iv_name.
    ls_value-value = iv_value.
    IF is_range-sign IS NOT INITIAL.
      APPEND is_range TO ls_value-ranges.
    ENDIF.
    INSERT ls_value INTO TABLE mt_values.
  ENDMETHOD.

  METHOD add_state.
    DATA ls_state TYPE zif_gg_selection_screen_types=>ty_state.

    ls_state-name = iv_name.
    ls_state-text = iv_text.
    ls_state-modif_id = iv_modif_id.
    ls_state-memory_id = iv_memory_id.
    ls_state-search_help = iv_search_help.
    ls_state-lower_case = iv_lower_case.
    ls_state-no_display = iv_no_display.
    ls_state-value_help = iv_value_help.
    ls_state-password = iv_password.
    ls_state-group1 = iv_group1.
    ls_state-fixed_values = it_fixed_values.
    ls_state-visible = abap_true.
    ls_state-enabled = abap_true.
    ls_state-input = abap_true.
    ls_state-output = abap_true.
    ls_state-obligatory = iv_obligatory.
    INSERT ls_state INTO TABLE mt_states.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~add_parameter.
    add_value(
      iv_name  = is_parameter-name
      iv_value = is_parameter-default ).
    add_state(
      iv_name        = is_parameter-name
      iv_text        = is_parameter-text
      iv_modif_id    = is_parameter-modif_id
      iv_memory_id   = is_parameter-memory_id
      iv_search_help = is_parameter-search_help
      iv_lower_case  = is_parameter-lower_case
      iv_no_display  = is_parameter-no_display
      iv_value_help  = is_parameter-value_help
      iv_password    = is_parameter-password
      iv_obligatory  = is_parameter-obligatory ).
    add_element(
      iv_kind       = 'PARAMETER'
      iv_name       = is_parameter-name
      iv_text       = is_parameter-text
      iv_position   = mv_position
      iv_length     = is_parameter-data_type-length
      iv_value_help = is_parameter-value_help
      is_data_type  = is_parameter-data_type
      iv_modif_id   = is_parameter-modif_id ).
    IF mv_in_line = abap_true.
      mv_position = mv_position + is_parameter-data_type-length.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~add_checkbox.
    add_value(
      iv_name  = is_checkbox-name
      iv_value = CONV string( is_checkbox-default ) ).
    add_state(
      iv_name       = is_checkbox-name
      iv_text       = is_checkbox-text
      iv_modif_id   = is_checkbox-modif_id
      iv_no_display = is_checkbox-no_display
      iv_obligatory = is_checkbox-obligatory ).
    add_element(
      iv_kind     = 'CHECKBOX'
      iv_name     = is_checkbox-name
      iv_text     = is_checkbox-text
      iv_ucomm    = is_checkbox-ucomm
      iv_modif_id = is_checkbox-modif_id ).
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~add_radiobutton.
    DATA lv_ucomm TYPE zif_gg_selection_screen_types=>ty_ucomm.
    DATA lv_default TYPE abap_bool.

* USER-COMMAND is written on one button of a radio group and belongs to the
* whole group: selecting any of its buttons raises it.
* Exactly one button of a group is selected. Without a DEFAULT 'X' that is the
* first button, so the first one starts selected and a DEFAULT 'X' on a later
* button takes the selection over from it.
    lv_ucomm = is_radiobutton-ucomm.
    lv_default = abap_true.
    LOOP AT mt_states INTO DATA(ls_member) WHERE group1 = is_radiobutton-radio_group.
      READ TABLE mt_elements ASSIGNING FIELD-SYMBOL(<ls_member>)
        WITH KEY kind = 'RADIOBUTTON' name = ls_member-name.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      lv_default = is_radiobutton-default.
      IF is_radiobutton-default = abap_true.
        READ TABLE mt_values ASSIGNING FIELD-SYMBOL(<ls_member_value>)
          WITH KEY name = ls_member-name.
        IF sy-subrc = 0.
          CLEAR <ls_member_value>-value.
        ENDIF.
      ENDIF.
      IF lv_ucomm IS INITIAL.
        lv_ucomm = <ls_member>-ucomm.
      ELSEIF <ls_member>-ucomm IS INITIAL.
        <ls_member>-ucomm = lv_ucomm.
      ENDIF.
    ENDLOOP.
    add_value(
      iv_name  = is_radiobutton-name
      iv_value = CONV string( lv_default ) ).
    add_state(
      iv_name       = is_radiobutton-name
      iv_text       = is_radiobutton-text
      iv_modif_id   = is_radiobutton-modif_id
      iv_group1     = is_radiobutton-radio_group
      iv_no_display = is_radiobutton-no_display
      iv_obligatory = is_radiobutton-obligatory ).
    add_element(
      iv_kind     = 'RADIOBUTTON'
      iv_name     = is_radiobutton-name
      iv_text     = is_radiobutton-text
      iv_ucomm    = lv_ucomm
      iv_modif_id = is_radiobutton-modif_id ).
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~add_listbox.
* The entries are the fixed values of the field's domain, read
* now rather than copied into the program. Entries the program passes win,
* and a VRM list set at runtime replaces either.
    DATA(lt_fixed_values) = is_listbox-fixed_values.
    IF lt_fixed_values IS INITIAL.
      lt_fixed_values = zcl_gg_host_compatibility=>domain_fixed_values( is_listbox-data_type-rollname ).
    ENDIF.
    add_value(
      iv_name  = is_listbox-name
      iv_value = is_listbox-default ).
    add_state(
      iv_name         = is_listbox-name
      iv_text         = is_listbox-text
      iv_modif_id     = is_listbox-modif_id
      it_fixed_values = lt_fixed_values
      iv_no_display   = is_listbox-no_display
      iv_obligatory   = is_listbox-obligatory ).
    add_element(
      iv_kind           = 'LISTBOX'
      iv_name           = is_listbox-name
      iv_text           = is_listbox-text
      iv_ucomm          = is_listbox-ucomm
      iv_length         = is_listbox-data_type-length
      iv_visible_length = is_listbox-data_type-visible_length
      iv_modif_id       = is_listbox-modif_id
      is_data_type      = is_listbox-data_type
      it_fixed_values   = lt_fixed_values ).
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~add_select_option.
    add_value(
      iv_name  = is_select_option-name
      is_range = is_select_option-default ).
    add_state(
      iv_name        = is_select_option-name
      iv_text        = is_select_option-text
      iv_modif_id    = is_select_option-modif_id
      iv_memory_id   = is_select_option-memory_id
      iv_search_help = is_select_option-search_help
      iv_lower_case  = is_select_option-lower_case
      iv_no_display  = is_select_option-no_display
      iv_obligatory  = is_select_option-obligatory ).
    add_element(
      iv_kind         = 'SELECT_OPTION'
      iv_name         = is_select_option-name
      iv_text         = is_select_option-text
      iv_length       = is_select_option-data_type-length
      iv_value_help   = is_select_option-value_help
      iv_no_extension = is_select_option-no_extension
      iv_no_intervals = is_select_option-no_intervals
      is_data_type    = is_select_option-data_type
      iv_modif_id     = is_select_option-modif_id ).
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~add_pushbutton.
    add_element(
      iv_kind     = 'PUSHBUTTON'
      iv_name     = is_pushbutton-name
      iv_text     = is_pushbutton-text
      iv_ucomm    = is_pushbutton-ucomm
      iv_position = is_pushbutton-position
      iv_length   = is_pushbutton-length
      iv_modif_id = is_pushbutton-modif_id ).
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~add_comment.
    add_element(
      iv_kind           = 'COMMENT'
      iv_name           = is_comment-name
      iv_text           = is_comment-text
      iv_position       = is_comment-position
      iv_length         = is_comment-visible_length
      iv_visible_length = is_comment-visible_length
      iv_for_field      = is_comment-for_field
      iv_modif_id       = is_comment-modif_id ).
    IF mv_in_line = abap_true AND is_comment-position > 0.
      mv_position = is_comment-position + is_comment-visible_length.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~add_uline.
    add_element(
      iv_kind     = 'ULINE'
      iv_position = is_uline-position
      iv_length   = is_uline-length
      iv_modif_id = is_uline-modif_id ).
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~add_skip.
    add_element( iv_kind   = 'SKIP'
                 iv_length = iv_lines ).
    mv_line = mv_line + iv_lines.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~new_line.
    mv_line = mv_line + 1.
    mv_position = 1.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~set_position.
    mv_position = iv_position.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~add_function_key.
    add_element(
      iv_kind   = 'FUNCTION_KEY'
      iv_text   = is_function_key-text
      iv_ucomm  = is_function_key-ucomm
      iv_number = is_function_key-number ).
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~begin_block.
    DATA lv_parent TYPE i.

    READ TABLE mt_block_stack INTO lv_parent INDEX lines( mt_block_stack ).
    mv_block_depth = mv_block_depth + 1.
    APPEND VALUE #( block  = is_block
                    depth  = mv_block_depth
                    parent = lv_parent
                    screen = COND #( WHEN mv_screen IS INITIAL THEN '1000' ELSE mv_screen ) ) TO mt_blocks.
    APPEND lines( mt_blocks ) TO mt_block_stack.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~end_block.
    IF mv_block_depth > 0.
      mv_block_depth = mv_block_depth - 1.
      DELETE mt_block_stack INDEX lines( mt_block_stack ).
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~begin_line.
    mv_in_line = abap_true.
    mv_line = mv_line + 1.
    mv_position = 1.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~end_line.
    mv_in_line = abap_false.
    mv_position = 0.
    mv_line = mv_line + 1.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~begin_tabbed_block.
    mv_tabbed_block = is_tabbed_block-name.
    add_element(
      iv_kind  = 'TABBED_BLOCK'
      iv_name  = is_tabbed_block-name
      iv_lines = is_tabbed_block-lines ).
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~add_tab.
* The label set in the tab field at runtime travels in the values; it has no
* state, as it is no input field.
    add_value( is_tab-name ).
    add_element(
      iv_kind      = 'TAB'
      iv_name      = is_tab-name
      iv_text      = is_tab-text
      iv_ucomm     = is_tab-ucomm
      iv_subscreen = is_tab-subscreen ).
    APPEND VALUE #( block     = mv_tabbed_block
                    name      = is_tab-name
                    text      = is_tab-text
                    subscreen = is_tab-subscreen
                    ucomm     = is_tab-ucomm
                    selected  = xsdbool( lines( mt_tabs ) = 0 ) ) TO mt_tabs.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~end_tabbed_block.
    CLEAR mv_tabbed_block.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~begin_screen.
    APPEND is_screen TO mt_screens.
    mv_screen = is_screen-number.
    add_element(
      iv_kind         = 'SCREEN'
      iv_screen       = is_screen-number
      iv_as_window    = is_screen-as_window
      iv_as_subscreen = is_screen-as_subscreen ).
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~end_screen.
    CLEAR mv_screen.
  ENDMETHOD.

  METHOD zif_gg_sel_screen_builder_v1~get_ddic_text.
    DATA lo_type    TYPE REF TO cl_abap_typedescr.
    DATA lo_table   TYPE REF TO cl_abap_tabledescr.
    DATA lo_struct  TYPE REF TO cl_abap_structdescr.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_field   TYPE dfies.

    rv_text = iv_name.
    lo_type = cl_abap_typedescr=>describe_by_data( ig_field ).
* A select-option is a range table; its dictionary field is the LOW component.
    IF lo_type->kind = cl_abap_typedescr=>kind_table.
      lo_table ?= lo_type.
      lo_type = lo_table->get_table_line_type( ).
      IF lo_type->kind <> cl_abap_typedescr=>kind_struct.
        RETURN.
      ENDIF.
      lo_struct ?= lo_type.
      lo_struct->get_component_type(
        EXPORTING
          p_name              = 'LOW'
        RECEIVING
          p_descr_ref         = DATA(lo_low)
        EXCEPTIONS
          component_not_found = 1
          OTHERS              = 2 ).
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      lo_type = lo_low.
    ENDIF.
    IF lo_type->kind <> cl_abap_typedescr=>kind_elem OR lo_type->is_ddic_type( ) = abap_false.
      RETURN.
    ENDIF.
    lo_element ?= lo_type.
    lo_element->get_ddic_field(
      RECEIVING
        p_flddescr   = ls_field
      EXCEPTIONS
        not_found    = 1
        no_ddic_type = 2
        OTHERS       = 3 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
* The medium field label; the other labels and the
* short description stand in when the data element leaves it empty.
    IF ls_field-scrtext_m IS NOT INITIAL.
      rv_text = ls_field-scrtext_m.
    ELSEIF ls_field-scrtext_l IS NOT INITIAL.
      rv_text = ls_field-scrtext_l.
    ELSEIF ls_field-scrtext_s IS NOT INITIAL.
      rv_text = ls_field-scrtext_s.
    ELSEIF ls_field-fieldtext IS NOT INITIAL.
      rv_text = ls_field-fieldtext.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
