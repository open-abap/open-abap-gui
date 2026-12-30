CLASS cl_tree_control_base DEFINITION PUBLIC INHERITING FROM cl_gui_control GLOBAL FRIENDS cl_tree_model.
  PUBLIC SECTION.
    METHODS set_registered_events REDEFINITION.

    CONSTANTS eventid_expand_no_children TYPE i VALUE 18.
    CONSTANTS eventid_node_context_menu_req TYPE i VALUE 36.
    CONSTANTS eventid_selection_changed TYPE i VALUE 21.
    CONSTANTS eventid_node_double_click TYPE i VALUE 25.
    CONSTANTS eventid_node_keypress TYPE i VALUE 40.
    CONSTANTS eventid_def_context_menu_req TYPE i VALUE 42.

    CONSTANTS style_inherited TYPE i VALUE 0.
    CONSTANTS style_default TYPE i VALUE 1.
    CONSTANTS style_intensified TYPE i VALUE 2.
    CONSTANTS style_inactive TYPE i VALUE 3.
    CONSTANTS style_intensifd_critical TYPE i VALUE 4.
    CONSTANTS style_emphasized_negative TYPE i VALUE 5.
    CONSTANTS style_emphasized_positive TYPE i VALUE 6.
    CONSTANTS style_emphasized TYPE i VALUE 7.
    CONSTANTS style_emphasized_a TYPE i VALUE 8.
    CONSTANTS style_emphasized_b TYPE i VALUE 9.
    CONSTANTS style_emphasized_c TYPE i VALUE 10.

    CONSTANTS node_sel_mode_single TYPE i VALUE 0.
    CONSTANTS node_sel_mode_multiple TYPE i VALUE 1.

    CONSTANTS relat_last_sibling TYPE i VALUE 1.
    CONSTANTS relat_next_sibling TYPE i VALUE 2.
    CONSTANTS relat_prev_sibling TYPE i VALUE 3.
    CONSTANTS relat_first_child TYPE i VALUE 4.
    CONSTANTS relat_first_sibling TYPE i VALUE 5.
    CONSTANTS relat_last_child TYPE i VALUE 6.

    CONSTANTS scroll_up_line TYPE i VALUE 1.
    CONSTANTS scroll_down_line TYPE i VALUE 2.
    CONSTANTS scroll_up_page TYPE i VALUE 3.
    CONSTANTS scroll_down_page TYPE i VALUE 4.
    CONSTANTS scroll_home TYPE i VALUE 5.
    CONSTANTS scroll_end TYPE i VALUE 6.

    CONSTANTS key_f1 TYPE i VALUE 1.
    CONSTANTS key_delete TYPE i VALUE 2.
    CONSTANTS key_insert TYPE i VALUE 3.
    CONSTANTS key_f4 TYPE i VALUE 4.
    CONSTANTS key_enter TYPE i VALUE 5.
    CONSTANTS key_cut TYPE i VALUE 6.
    CONSTANTS key_copy TYPE i VALUE 7.
    CONSTANTS key_paste TYPE i VALUE 8.

    METHODS scroll
      IMPORTING
        scroll_command TYPE i
      EXCEPTIONS
        failed
        illegal_scroll_command
        cntl_system_error.

    METHODS add_key_stroke
      IMPORTING
        key TYPE i
      EXCEPTIONS
        illegal_key
        cntl_system_error
        failed.

    METHODS select_nodes
      IMPORTING
        node_key_table TYPE treev_nks
      EXCEPTIONS
        failed
        cntl_system_error
        error_in_node_key_table
        dp_error
        multiple_node_selection_only.

    METHODS unselect_nodes
      IMPORTING
        node_key_table TYPE treev_nks
      EXCEPTIONS
        failed
        cntl_system_error
        error_in_node_key_table
        dp_error
        multiple_node_selection_only.

    METHODS remove_all_key_strokes
      EXCEPTIONS
        cntl_system_error
        failed.

* Whether choosing a function of a context menu is an application event.
    METHODS set_ctx_menu_select_event_appl
      IMPORTING
        appl_event TYPE abap_bool.

* A right click selects the node, unless this is switched off.
    METHODS set_disable_sel_change_ctx_men
      IMPORTING
        disable_sel_change_ctx_men TYPE abap_bool
      EXCEPTIONS
        cntl_system_error
        failed.

* What can be dropped on the free area of the control.
    METHODS set_default_drop
      IMPORTING
        drag_drop TYPE REF TO cl_dragdrop
      EXCEPTIONS
        cntl_system_error
        failed
        invalid_drag_drop_obj.

    METHODS set_folder_show_exp_image
      IMPORTING
        folder_show_exp_image TYPE abap_bool
      EXCEPTIONS
        cntl_system_error
        failed.

    METHODS set_has_3d_frame
      IMPORTING
        has_3d_frame TYPE abap_bool
      EXCEPTIONS
        cntl_system_error
        failed.

* The page is built once at the end of PBO, so there is nothing to suppress.
    METHODS set_screen_update
      IMPORTING
        update TYPE abap_bool
      EXCEPTIONS
        cntl_system_error
        failed.

* The text that explains what a style means to a screen reader.
    METHODS add_style_info
      IMPORTING
        style TYPE i
        info  TYPE clike
      EXCEPTIONS
        cntl_system_error
        failed.

    METHODS clear_style_info
      IMPORTING
        style TYPE i
      EXCEPTIONS
        cntl_system_error
        failed.

    METHODS clear_all_style_infos
      EXCEPTIONS
        cntl_system_error
        failed.

    EVENTS default_context_menu_request
      EXPORTING
        VALUE(menu) TYPE REF TO cl_ctmenu.

    EVENTS default_context_menu_select
      EXPORTING
        VALUE(fcode) TYPE sy-ucomm.

    EVENTS on_drop
      EXPORTING
      VALUE(node_key)         TYPE tv_nodekey
      VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS selection_changed
      EXPORTING
      VALUE(node_key) TYPE tv_nodekey.

    EVENTS node_context_menu_select
      EXPORTING
      VALUE(node_key) TYPE tv_nodekey
      VALUE(fcode)    TYPE sy-ucomm.

    EVENTS node_keypress
      EXPORTING
      VALUE(node_key) TYPE tv_nodekey
      VALUE(key)      TYPE i.

    METHODS set_top_node
      IMPORTING
        node_key TYPE tv_nodekey
      EXCEPTIONS
        failed
        node_not_found
        cntl_system_error.

    EVENTS on_drop_get_flavor
      EXPORTING
      VALUE(node_key)         TYPE tv_nodekey
      VALUE(flavors)          TYPE cndd_flavors
      VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS expand_no_children
      EXPORTING
        VALUE(node_key) TYPE tv_nodekey.

    METHODS set_selected_node
      IMPORTING
        node_key TYPE tv_nodekey
      EXCEPTIONS
        failed
        single_node_selection_only
        node_not_found
        cntl_system_error.

    METHODS get_selected_nodes
      CHANGING
        node_key_table TYPE treev_nks
      EXCEPTIONS
        cntl_system_error
        dp_error
        failed
        multiple_node_selection_only.

    METHODS ensure_visible
      IMPORTING
        node_key TYPE tv_nodekey
      EXCEPTIONS
        failed
        node_not_found
        cntl_system_error.

    EVENTS node_context_menu_request
      EXPORTING
        VALUE(node_key) TYPE tv_nodekey
        VALUE(menu)     TYPE REF TO cl_ctmenu.

    EVENTS node_double_click
      EXPORTING
        VALUE(node_key) TYPE tv_nodekey.

    METHODS collapse_subtree
      IMPORTING
        node_key TYPE tv_nodekey
      EXCEPTIONS
        cntl_system_error
        failed
        node_not_found.

    METHODS expand_nodes
      IMPORTING
        node_key_table TYPE treev_nks
      EXCEPTIONS
        cntl_system_error
        dp_error
        error_in_node_key_table
        failed.

    METHODS expand_root_nodes
      IMPORTING
        level_count    TYPE i OPTIONAL
        expand_subtree TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        illegal_level_count
        cntl_system_error.

    METHODS collapse_all_nodes
      EXCEPTIONS
        failed
        cntl_system_error.

    METHODS get_selected_node
      EXPORTING
        node_key TYPE tv_nodekey
      EXCEPTIONS
        failed
        single_node_selection_only
        cntl_system_error.

    METHODS get_expanded_nodes
      IMPORTING
        no_hidden_nodes TYPE abap_bool OPTIONAL
      CHANGING
        node_key_table  TYPE treev_nks
      EXCEPTIONS
        cntl_system_error
        dp_error
        failed.

    METHODS delete_nodes
      IMPORTING
        node_key_table TYPE treev_nks
      EXCEPTIONS
        failed
        cntl_system_error
        error_in_node_key_table
        dp_error.

    METHODS move_node
      IMPORTING
        node_key  TYPE tv_nodekey
        relatkey  TYPE tv_nodekey
        relatship TYPE i
      EXCEPTIONS
        cntl_system_error
        failed
        illegal_relatship
        move_error
        node_not_found
        parent_is_leaf
        relative_not_found.

    METHODS collapse_nodes
      IMPORTING
        node_key_table TYPE treev_nks
      EXCEPTIONS
        failed
        cntl_system_error
        error_in_node_key_table
        dp_error.

    METHODS delete_all_nodes
      EXCEPTIONS
        failed
        cntl_system_error.

    METHODS delete_node
      IMPORTING
        node_key TYPE clike
      EXCEPTIONS
        failed
        node_not_found
        cntl_system_error.

    METHODS expand_node
      IMPORTING
        node_key       TYPE clike
        level_count    TYPE i OPTIONAL
        expand_subtree TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        illegal_level_count
        cntl_system_error
        node_not_found
        cannot_expand_leaf.

    METHODS get_top_node
      EXPORTING
        node_key TYPE tv_nodekey
      EXCEPTIONS
        failed
        cntl_system_error.

    METHODS node_set_hidden
      IMPORTING
        node_key TYPE clike
        hidden   TYPE abap_bool
      EXCEPTIONS
        failed
        node_not_found
        cntl_system_error.

    METHODS node_set_n_image
      IMPORTING
        node_key TYPE clike
        n_image  TYPE tv_image
      EXCEPTIONS
        failed
        node_not_found
        cntl_system_error.

    METHODS node_set_exp_image
      IMPORTING
        node_key  TYPE tv_nodekey
        exp_image TYPE tv_image
      EXCEPTIONS
        cntl_system_error
        failed
        node_not_found
        not_allowed_for_leaf.

    METHODS node_set_style
      IMPORTING
        node_key TYPE tv_nodekey
        style    TYPE i
      EXCEPTIONS
        cntl_system_error
        failed
        node_not_found.

    METHODS node_set_disabled
      IMPORTING
        node_key TYPE tv_nodekey
        disabled TYPE abap_bool
      EXCEPTIONS
        cntl_system_error
        failed
        node_not_found.

    METHODS node_set_expander
      IMPORTING
        node_key TYPE tv_nodekey
        expander TYPE abap_bool
      EXCEPTIONS
        cntl_system_error
        failed
        node_not_found.

    METHODS node_set_is_folder
      IMPORTING
        node_key  TYPE tv_nodekey
        is_folder TYPE abap_bool
      EXCEPTIONS
        cntl_system_error
        failed
        node_has_children
        node_not_found.

    METHODS node_set_no_branch
      IMPORTING
        node_key  TYPE tv_nodekey
        no_branch TYPE abap_bool
      EXCEPTIONS
        cntl_system_error
        failed
        node_not_found.

    METHODS node_set_dragdropid
      IMPORTING
        node_key   TYPE tv_nodekey
        dragdropid TYPE i
      EXCEPTIONS
        cntl_system_error
        failed
        node_not_found.

    METHODS unselect_all
      EXCEPTIONS
        failed
        cntl_system_error.

  PROTECTED SECTION.
* A node with the fields of its row in the node table of the program.
    TYPES: BEGIN OF ty_html_node_state,
             node_key   TYPE string,
             parent_key TYPE string,
             text       TYPE string,
             hidden     TYPE abap_bool,
             disabled   TYPE abap_bool,
             isfolder   TYPE abap_bool,
             expander   TYPE abap_bool,
             no_branch  TYPE abap_bool,
             n_image    TYPE string,
             exp_image  TYPE string,
             style      TYPE i,
             last_hitem TYPE string,
             dragdropid TYPE i,
             relatkey   TYPE string,
             relatship  TYPE i,
             expanded   TYPE abap_bool,
             selected   TYPE abap_bool,
           END OF ty_html_node_state.
    TYPES ty_html_node_states TYPE STANDARD TABLE OF ty_html_node_state WITH DEFAULT KEY.
    TYPES ty_node_keys TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
* A node as it is shown: SHADE counts the levels below it, up to two, and LINE
* tells that the node above it is of another level.
    TYPES: BEGIN OF ty_shown_node,
             node         TYPE ty_html_node_state,
             level        TYPE i,
             visible      TYPE abap_bool,
             has_children TYPE abap_bool,
             shade        TYPE i,
             line         TYPE abap_bool,
           END OF ty_shown_node.
    TYPES ty_shown_nodes TYPE STANDARD TABLE OF ty_shown_node WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_menu,
             kind     TYPE string,
             node_key TYPE string,
             name     TYPE string,
             items    TYPE zcl_gg_context_menu_state=>ty_items,
           END OF ty_menu.

* The nodes in the order they are shown: each node is followed by its subtree.
    DATA mt_html_nodes TYPE ty_html_node_states.
    DATA mv_html_top_node TYPE string.
    DATA mv_selection_mode TYPE i.
    DATA mv_context_appl TYPE abap_bool.
* The context menu on the page being built, and the one on the page the user
* has acted on.
    DATA ms_menu TYPE ty_menu.
    DATA ms_open_menu TYPE ty_menu.

    METHODS setup
      IMPORTING
        parent              TYPE REF TO cl_gui_container
        kind                TYPE string
        node_selection_mode TYPE i
      RETURNING
        VALUE(result)       TYPE abap_bool.

* Puts a tree of a tree model into a container; its nodes stay.
    METHODS attach
      IMPORTING
        parent TYPE REF TO cl_gui_container.

    METHODS find_node
      IMPORTING
        node_key      TYPE clike
      RETURNING
        VALUE(result) TYPE i.

* Adds the rows of a node table of the program; false if a row is wrong.
    METHODS insert_nodes
      IMPORTING
        node_table    TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE abap_bool.

* Changes the fields a row marks in the field of the same name with U_.
    METHODS update_node_rows
      IMPORTING
        node_table    TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS update_node_fields
      IMPORTING
        node_key TYPE string
        row      TYPE any.

* Whether a row marks FIELD as changed. The names of the marks have ten
* characters at most.
    CLASS-METHODS is_field_updated
      IMPORTING
        row           TYPE any
        field         TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS insert_position
      IMPORTING
        relatkey   TYPE string
        relatship  TYPE i
      EXPORTING
        position   TYPE i
        parent_key TYPE string.

* The index after the last node of the subtree that starts at INDEX.
    METHODS subtree_end
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE i.

    METHODS change_node
      IMPORTING
        node_key      TYPE clike
        field         TYPE string
        value         TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS set_expanded
      IMPORTING
        node_key_table TYPE treev_nks
        expanded       TYPE abap_bool
      RETURNING
        VALUE(result)  TYPE abap_bool.

    METHODS expand_levels
      IMPORTING
        index          TYPE i
        level_count    TYPE i
        expand_subtree TYPE abap_bool.

    METHODS delete_subtree
      IMPORTING
        node_key TYPE string.

    METHODS refresh_tree_html.

    METHODS node_has_children
      IMPORTING
        node_key      TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS shown_nodes
      RETURNING
        VALUE(result) TYPE ty_shown_nodes.

    METHODS tree_html
      RETURNING
        VALUE(result) TYPE string.

* The frame around the tree: it scrolls, and tells the browser which node to
* show at the top.
    METHODS frame_html
      IMPORTING
        nodes         TYPE ty_shown_nodes
        content       TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS header_html
      RETURNING
        VALUE(result) TYPE string.

    METHODS toggle_html
      IMPORTING
        shown         TYPE ty_shown_node
      RETURNING
        VALUE(result) TYPE string.

    METHODS icon_html
      IMPORTING
        shown         TYPE ty_shown_node
      RETURNING
        VALUE(result) TYPE string.

    METHODS node_text
      IMPORTING
        node          TYPE ty_html_node_state
      RETURNING
        VALUE(result) TYPE string.

* What a node shows after its icon.
    METHODS node_content_html
      IMPORTING
        node          TYPE ty_html_node_state
      RETURNING
        VALUE(result) TYPE string.

* What a list tree shows to the right of the hierarchy, and the attributes of
* the hierarchy cell itself.
    METHODS node_tail_html
      IMPORTING
        node          TYPE ty_html_node_state
      RETURNING
        VALUE(result) TYPE string.

    METHODS cell_attributes
      IMPORTING
        level         TYPE i
      RETURNING
        VALUE(result) TYPE string.

* The classes and attributes of the row of a node.
    METHODS row_attributes
      IMPORTING
        shown         TYPE ty_shown_node
        class         TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS style_attributes
      IMPORTING
        style         TYPE i
        class         TYPE string
      RETURNING
        VALUE(result) TYPE string.

* What the browser sends when the user clicks on, double-clicks, or presses a
* key or the right mouse button on a node.
    METHODS node_event_attributes
      IMPORTING
        node          TYPE ty_html_node_state
      RETURNING
        VALUE(result) TYPE string.

    METHODS key_attributes
      IMPORTING
        event         TYPE string
        params        TYPE string_table
      RETURNING
        VALUE(result) TYPE string.

    METHODS context_attribute
      IMPORTING
        event         TYPE string
        params        TYPE string_table OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS open_menu
      IMPORTING
        kind     TYPE string
        node_key TYPE string OPTIONAL
        name     TYPE string OPTIONAL
        menu     TYPE REF TO cl_ctmenu.

    METHODS open_menu_html
      IMPORTING
        kind          TYPE string
        node_key      TYPE string OPTIONAL
        name          TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS raise_menu_select
      IMPORTING
        kind     TYPE string
        node_key TYPE string
        name     TYPE string
        fcode    TYPE sy-ucomm.

    METHODS event_id
      IMPORTING
        event         TYPE string
      RETURNING
        VALUE(result) TYPE i.

    METHODS is_registered
      IMPORTING
        event         TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

* The user selected a node; MODE is empty, CTRL or SHIFT.
    METHODS select_by_user
      IMPORTING
        node_key TYPE string
        mode     TYPE string OPTIONAL.

    METHODS dispatch_frontend_event REDEFINITION.
    METHODS is_application_event REDEFINITION.
    METHODS receive_frontend_values REDEFINITION.
    METHODS prepare_render REDEFINITION.
    METHODS leave_page REDEFINITION.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_style_info,
             style TYPE i,
             info  TYPE string,
           END OF ty_style_info.
    TYPES ty_keys TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    DATA mv_html_outdated TYPE abap_bool.
    DATA mt_keys TYPE ty_keys.
    DATA mt_style_infos TYPE STANDARD TABLE OF ty_style_info WITH DEFAULT KEY.
    DATA mv_anchor TYPE string.
    DATA mv_ensure_visible TYPE string.
    DATA mv_scroll_command TYPE i.
    DATA mv_keep_selection TYPE abap_bool.
    DATA mv_show_exp_image TYPE abap_bool.
    DATA mv_no_frame TYPE abap_bool.
    DATA mv_default_drop TYPE i.

    METHODS select_range
      IMPORTING
        node_key TYPE string.

    METHODS toggle_by_user
      IMPORTING
        node_key TYPE string.

    METHODS drop_on_node
      IMPORTING
        params TYPE string_table.

    METHODS select_menu_function
      IMPORTING
        params TYPE string_table.
ENDCLASS.

CLASS cl_tree_control_base IMPLEMENTATION.

  METHOD setup.
    IF node_selection_mode <> node_sel_mode_single AND node_selection_mode <> node_sel_mode_multiple.
      RETURN.
    ENDIF.
    mv_selection_mode = node_selection_mode.
    zcl_gg_gui_runtime=>initialize(
      control = me
      parent  = parent
      kind    = kind ).
    refresh_tree_html( ).
    result = abap_true.
  ENDMETHOD.

  METHOD set_registered_events.
    super->set_registered_events( events ).
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD scroll.
    IF scroll_command < scroll_up_line OR scroll_command > scroll_end.
      RAISE illegal_scroll_command.
    ENDIF.
    mv_scroll_command = scroll_command.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD add_key_stroke.
    IF key < key_f1 OR key > key_paste.
      RAISE illegal_key.
    ENDIF.
    IF NOT line_exists( mt_keys[ table_line = key ] ).
      APPEND key TO mt_keys.
      refresh_tree_html( ).
    ENDIF.
  ENDMETHOD.

  METHOD remove_all_key_strokes.
    CLEAR mt_keys.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD set_ctx_menu_select_event_appl.
    mv_context_appl = xsdbool( appl_event IS NOT INITIAL ).
  ENDMETHOD.

  METHOD set_disable_sel_change_ctx_men.
    mv_keep_selection = xsdbool( disable_sel_change_ctx_men IS NOT INITIAL ).
  ENDMETHOD.

  METHOD set_default_drop.
    IF drag_drop IS NOT BOUND.
      RAISE invalid_drag_drop_obj.
    ENDIF.
    drag_drop->get_handle( IMPORTING handle = mv_default_drop ).
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD set_folder_show_exp_image.
    mv_show_exp_image = xsdbool( folder_show_exp_image IS NOT INITIAL ).
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD set_has_3d_frame.
    mv_no_frame = xsdbool( has_3d_frame IS INITIAL ).
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD set_screen_update.
    RETURN.
  ENDMETHOD.

  METHOD add_style_info.
    DELETE mt_style_infos WHERE style = style.
    APPEND VALUE #( style = style
                    info  = info ) TO mt_style_infos.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD clear_style_info.
    READ TABLE mt_style_infos TRANSPORTING NO FIELDS WITH KEY style = style.
    IF sy-subrc = 0.
      DELETE mt_style_infos INDEX sy-tabix.
      refresh_tree_html( ).
    ENDIF.
  ENDMETHOD.

  METHOD clear_all_style_infos.
    CLEAR mt_style_infos.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD find_node.
    READ TABLE mt_html_nodes TRANSPORTING NO FIELDS WITH KEY node_key = node_key.
    IF sy-subrc = 0.
      result = sy-tabix.
    ENDIF.
  ENDMETHOD.

  METHOD insert_nodes.
    DATA lt_keys TYPE ty_node_keys.
    DATA ls_node TYPE ty_html_node_state.
    DATA lv_position TYPE i.

* A wrong row leaves the tree as it was.
    LOOP AT mt_html_nodes INTO ls_node.
      INSERT ls_node-node_key INTO TABLE lt_keys.
    ENDLOOP.
    LOOP AT node_table ASSIGNING FIELD-SYMBOL(<row>).
      CLEAR ls_node.
      MOVE-CORRESPONDING <row> TO ls_node.
      IF ls_node-node_key IS INITIAL
          OR ls_node-relatship < 0
          OR ls_node-relatship > relat_last_child
          OR ( ls_node-relatkey IS NOT INITIAL AND NOT line_exists( lt_keys[ table_line = ls_node-relatkey ] ) ).
        RETURN.
      ENDIF.
      INSERT ls_node-node_key INTO TABLE lt_keys.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
    ENDLOOP.

    LOOP AT node_table ASSIGNING <row>.
      CLEAR ls_node.
      MOVE-CORRESPONDING <row> TO ls_node.
      insert_position(
        EXPORTING
          relatkey   = ls_node-relatkey
          relatship  = ls_node-relatship
        IMPORTING
          position   = lv_position
          parent_key = ls_node-parent_key ).
      INSERT ls_node INTO mt_html_nodes INDEX lv_position.
    ENDLOOP.
    refresh_tree_html( ).
    result = abap_true.
  ENDMETHOD.

  METHOD insert_position.
    CLEAR parent_key.
    position = lines( mt_html_nodes ) + 1.
    DATA(lv_index) = find_node( relatkey ).
    IF lv_index = 0.
      IF relatship = relat_first_sibling OR relatship = relat_first_child.
        position = 1.
      ENDIF.
      RETURN.
    ENDIF.
    DATA(ls_relative) = mt_html_nodes[ lv_index ].
    parent_key = ls_relative-parent_key.
    DATA(lv_parent_index) = find_node( parent_key ).
    CASE relatship.
      WHEN relat_first_child.
        parent_key = relatkey.
        position = lv_index + 1.
      WHEN relat_next_sibling.
        position = subtree_end( lv_index ).
      WHEN relat_prev_sibling.
        position = lv_index.
      WHEN relat_first_sibling.
        position = lv_parent_index + 1.
      WHEN relat_last_sibling.
        IF lv_parent_index > 0.
          position = subtree_end( lv_parent_index ).
        ENDIF.
      WHEN OTHERS.
        parent_key = relatkey.
        position = subtree_end( lv_index ).
    ENDCASE.
  ENDMETHOD.

  METHOD subtree_end.
    DATA lt_keys TYPE ty_node_keys.

    result = index.
    LOOP AT mt_html_nodes INTO DATA(ls_node) FROM index.
      IF sy-tabix > index AND NOT line_exists( lt_keys[ table_line = ls_node-parent_key ] ).
        RETURN.
      ENDIF.
      INSERT ls_node-node_key INTO TABLE lt_keys.
      result = result + 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD update_node_rows.
    FIELD-SYMBOLS <node_key> TYPE any.

    LOOP AT node_table ASSIGNING FIELD-SYMBOL(<row>).
      ASSIGN COMPONENT 'NODE_KEY' OF STRUCTURE <row> TO <node_key>.
      IF sy-subrc <> 0 OR find_node( <node_key> ) = 0.
        RETURN.
      ENDIF.
    ENDLOOP.
    LOOP AT node_table ASSIGNING <row>.
      ASSIGN COMPONENT 'NODE_KEY' OF STRUCTURE <row> TO <node_key>.
      update_node_fields( node_key = CONV #( <node_key> )
                          row      = <row> ).
    ENDLOOP.
    result = abap_true.
  ENDMETHOD.

  METHOD update_node_fields.
    DATA lt_fields TYPE string_table.
    FIELD-SYMBOLS <new> TYPE any.
    FIELD-SYMBOLS <old> TYPE any.

    lt_fields = VALUE #( ( `HIDDEN` ) ( `DISABLED` ) ( `ISFOLDER` ) ( `N_IMAGE` ) ( `EXP_IMAGE` ) ( `STYLE` )
                         ( `LAST_HITEM` ) ( `NO_BRANCH` ) ( `EXPANDER` ) ( `DRAGDROPID` ) ( `TEXT` ) ).
    READ TABLE mt_html_nodes ASSIGNING FIELD-SYMBOL(<node>) WITH KEY node_key = node_key.
    LOOP AT lt_fields INTO DATA(lv_field).
      IF is_field_updated( row   = row
                           field = lv_field ) = abap_false.
        CONTINUE.
      ENDIF.
      ASSIGN COMPONENT lv_field OF STRUCTURE row TO <new>.
      IF sy-subrc = 0.
        ASSIGN COMPONENT lv_field OF STRUCTURE <node> TO <old>.
        <old> = <new>.
      ENDIF.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD is_field_updated.
    DATA lt_marks TYPE string_table.
    FIELD-SYMBOLS <mark> TYPE any.

    DATA(lv_mark) = |U_{ field }|.
    DATA(lv_length) = nmin( val1 = strlen( lv_mark )
                            val2 = 10 ).
    lt_marks = VALUE #( ( `U_ALL` ) ( lv_mark ) ( lv_mark(lv_length) ) ).
    LOOP AT lt_marks INTO lv_mark.
      ASSIGN COMPONENT lv_mark OF STRUCTURE row TO <mark>.
      IF sy-subrc = 0 AND <mark> IS NOT INITIAL.
        result = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD attach.
    mv_alive = abap_true.
    mv_visible = abap_true.
    zcl_gg_gui_runtime=>initialize(
      control = me
      parent  = parent
      kind    = mv_kind ).
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD change_node.
    FIELD-SYMBOLS <value> TYPE any.

    READ TABLE mt_html_nodes ASSIGNING FIELD-SYMBOL(<node>) WITH KEY node_key = node_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    ASSIGN COMPONENT field OF STRUCTURE <node> TO <value>.
    <value> = value.
    refresh_tree_html( ).
    result = abap_true.
  ENDMETHOD.

  METHOD node_set_hidden.
    IF change_node( node_key = node_key
                    field    = 'HIDDEN'
                    value    = hidden ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_n_image.
    IF change_node( node_key = node_key
                    field    = 'N_IMAGE'
                    value    = n_image ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_exp_image.
    DATA(lv_index) = find_node( node_key ).
    IF lv_index = 0.
      RAISE node_not_found.
    ENDIF.
    IF mt_html_nodes[ lv_index ]-isfolder = abap_false
        AND node_has_children( mt_html_nodes[ lv_index ]-node_key ) = abap_false.
      RAISE not_allowed_for_leaf.
    ENDIF.
    change_node( node_key = node_key
                 field    = 'EXP_IMAGE'
                 value    = exp_image ).
  ENDMETHOD.

  METHOD node_set_style.
    IF change_node( node_key = node_key
                    field    = 'STYLE'
                    value    = style ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_disabled.
    IF change_node( node_key = node_key
                    field    = 'DISABLED'
                    value    = disabled ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_expander.
    IF change_node( node_key = node_key
                    field    = 'EXPANDER'
                    value    = expander ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_is_folder.
    IF is_folder IS INITIAL AND line_exists( mt_html_nodes[ parent_key = node_key ] ).
      RAISE node_has_children.
    ENDIF.
    IF change_node( node_key = node_key
                    field    = 'ISFOLDER'
                    value    = is_folder ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_no_branch.
    IF change_node( node_key = node_key
                    field    = 'NO_BRANCH'
                    value    = no_branch ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_dragdropid.
    IF change_node( node_key = node_key
                    field    = 'DRAGDROPID'
                    value    = dragdropid ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD set_top_node.
    IF find_node( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    ensure_visible( node_key ).
    CLEAR mv_ensure_visible.
    mv_html_top_node = node_key.
  ENDMETHOD.

  METHOD get_top_node.
    node_key = mv_html_top_node.
    IF node_key IS INITIAL OR find_node( node_key ) = 0.
      CLEAR node_key.
      LOOP AT mt_html_nodes INTO DATA(ls_node) WHERE hidden = abap_false.
        node_key = ls_node-node_key.
        EXIT.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD ensure_visible.
    DATA(lv_index) = find_node( node_key ).
    IF lv_index = 0.
      RAISE node_not_found.
    ENDIF.
    DATA(lv_parent) = mt_html_nodes[ lv_index ]-parent_key.
    WHILE lv_parent IS NOT INITIAL.
      READ TABLE mt_html_nodes ASSIGNING FIELD-SYMBOL(<parent>) WITH KEY node_key = lv_parent.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      <parent>-expanded = abap_true.
      lv_parent = <parent>-parent_key.
    ENDWHILE.
    mv_ensure_visible = node_key.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD unselect_nodes.
    IF mv_selection_mode = node_sel_mode_single.
      RAISE multiple_node_selection_only.
    ENDIF.
    LOOP AT node_key_table INTO DATA(lv_node_key).
      IF change_node( node_key = lv_node_key
                      field    = 'SELECTED'
                      value    = abap_false ) = abap_false.
        RAISE error_in_node_key_table.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD select_nodes.
    IF mv_selection_mode = node_sel_mode_single.
      RAISE multiple_node_selection_only.
    ENDIF.
    LOOP AT node_key_table INTO DATA(lv_node_key).
      IF change_node( node_key = lv_node_key
                      field    = 'SELECTED'
                      value    = abap_true ) = abap_false.
        RAISE error_in_node_key_table.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_selected_node.
    IF mv_selection_mode = node_sel_mode_multiple.
      RAISE single_node_selection_only.
    ENDIF.
    IF find_node( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    unselect_all( ).
    change_node( node_key = node_key
                 field    = 'SELECTED'
                 value    = abap_true ).
  ENDMETHOD.

  METHOD get_selected_nodes.
    IF mv_selection_mode = node_sel_mode_single.
      RAISE multiple_node_selection_only.
    ENDIF.
    CLEAR node_key_table.
    LOOP AT mt_html_nodes INTO DATA(ls_node) WHERE selected = abap_true.
      APPEND ls_node-node_key TO node_key_table.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_selected_node.
    CLEAR node_key.
    IF mv_selection_mode = node_sel_mode_multiple.
      RAISE single_node_selection_only.
    ENDIF.
    READ TABLE mt_html_nodes INTO DATA(ls_node) WITH KEY selected = abap_true.
    IF sy-subrc = 0.
      node_key = ls_node-node_key.
    ENDIF.
  ENDMETHOD.

  METHOD unselect_all.
    LOOP AT mt_html_nodes ASSIGNING FIELD-SYMBOL(<node>) WHERE selected = abap_true.
      <node>-selected = abap_false.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD set_expanded.
    LOOP AT node_key_table INTO DATA(lv_node_key).
      IF change_node( node_key = lv_node_key
                      field    = 'EXPANDED'
                      value    = expanded ) = abap_false.
        RETURN.
      ENDIF.
    ENDLOOP.
    result = abap_true.
  ENDMETHOD.

  METHOD collapse_nodes.
    IF set_expanded( node_key_table = node_key_table
                     expanded       = abap_false ) = abap_false.
      RAISE error_in_node_key_table.
    ENDIF.
  ENDMETHOD.

  METHOD expand_nodes.
    IF set_expanded( node_key_table = node_key_table
                     expanded       = abap_true ) = abap_false.
      RAISE error_in_node_key_table.
    ENDIF.
  ENDMETHOD.

  METHOD collapse_all_nodes.
    LOOP AT mt_html_nodes ASSIGNING FIELD-SYMBOL(<node>).
      <node>-expanded = abap_false.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD collapse_subtree.
    DATA(lv_index) = find_node( node_key ).
    IF lv_index = 0.
      RAISE node_not_found.
    ENDIF.
    DATA(lv_last) = subtree_end( lv_index ) - 1.
    LOOP AT mt_html_nodes ASSIGNING FIELD-SYMBOL(<node>) FROM lv_index TO lv_last.
      <node>-expanded = abap_false.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD expand_levels.
    TYPES: BEGIN OF ty_level,
             node_key TYPE string,
             level    TYPE i,
           END OF ty_level.
    DATA lt_levels TYPE HASHED TABLE OF ty_level WITH UNIQUE KEY node_key.
    DATA ls_level TYPE ty_level.

    DATA(lv_levels) = nmax( val1 = level_count
                            val2 = 1 ).
    DATA(lv_last) = subtree_end( index ) - 1.
    LOOP AT mt_html_nodes ASSIGNING FIELD-SYMBOL(<node>) FROM index TO lv_last.
      ls_level-level = 1.
      IF sy-tabix > index.
        ls_level-level = lt_levels[ node_key = <node>-parent_key ]-level + 1.
      ENDIF.
      ls_level-node_key = <node>-node_key.
      INSERT ls_level INTO TABLE lt_levels.
      IF expand_subtree IS NOT INITIAL OR ls_level-level <= lv_levels.
* A node whose children are still to be loaded stays closed.
        <node>-expanded = xsdbool( line_exists( mt_html_nodes[ parent_key = <node>-node_key ] ) ).
      ENDIF.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD expand_node.
    DATA(lv_index) = find_node( node_key ).
    IF lv_index = 0.
      RAISE node_not_found.
    ENDIF.
    IF level_count < 0.
      RAISE illegal_level_count.
    ENDIF.
    IF mt_html_nodes[ lv_index ]-isfolder = abap_false
        AND node_has_children( mt_html_nodes[ lv_index ]-node_key ) = abap_false.
      RAISE cannot_expand_leaf.
    ENDIF.
    expand_levels( index          = lv_index
                   level_count    = level_count
                   expand_subtree = expand_subtree ).
  ENDMETHOD.

  METHOD expand_root_nodes.
    IF level_count < 0.
      RAISE illegal_level_count.
    ENDIF.
    LOOP AT mt_html_nodes INTO DATA(ls_node) WHERE parent_key IS INITIAL.
* SY-TABIX itself would change with every loop of the method.
      DATA(lv_index) = sy-tabix.
      expand_levels( index          = lv_index
                     level_count    = level_count
                     expand_subtree = expand_subtree ).
    ENDLOOP.
  ENDMETHOD.

  METHOD get_expanded_nodes.
    CLEAR node_key_table.
    LOOP AT shown_nodes( ) INTO DATA(ls_shown) WHERE has_children = abap_true.
      IF ls_shown-node-expanded = abap_true
          AND ( no_hidden_nodes IS INITIAL OR ls_shown-visible = abap_true ).
        APPEND ls_shown-node-node_key TO node_key_table.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete_subtree.
    DATA(lv_index) = find_node( node_key ).
    IF lv_index = 0.
      RETURN.
    ENDIF.
    DATA(lv_last) = subtree_end( lv_index ) - 1.
    DELETE mt_html_nodes FROM lv_index TO lv_last.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD delete_nodes.
    LOOP AT node_key_table INTO DATA(lv_node_key).
      IF find_node( lv_node_key ) = 0.
        RAISE error_in_node_key_table.
      ENDIF.
    ENDLOOP.
* A node of the table may be gone already, with a node above it.
    LOOP AT node_key_table INTO lv_node_key.
      delete_subtree( CONV string( lv_node_key ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD delete_node.
    IF find_node( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    delete_subtree( CONV string( node_key ) ).
  ENDMETHOD.

  METHOD delete_all_nodes.
    CLEAR mt_html_nodes.
    CLEAR mv_html_top_node.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD move_node.
    DATA lt_subtree TYPE ty_html_node_states.
    DATA lv_position TYPE i.
    DATA lv_parent TYPE string.

    DATA(lv_index) = find_node( node_key ).
    IF lv_index = 0.
      RAISE node_not_found.
    ENDIF.
    IF relatship < relat_last_sibling OR relatship > relat_last_child.
      RAISE illegal_relatship.
    ENDIF.
    IF relatkey IS NOT INITIAL AND find_node( relatkey ) = 0.
      RAISE relative_not_found.
    ENDIF.
    DATA(lv_last) = subtree_end( lv_index ) - 1.
    LOOP AT mt_html_nodes INTO DATA(ls_node) FROM lv_index TO lv_last.
      IF ls_node-node_key = relatkey.
        RAISE move_error.
      ENDIF.
      APPEND ls_node TO lt_subtree.
    ENDLOOP.
    DELETE mt_html_nodes FROM lv_index TO lv_last.
    insert_position(
      EXPORTING
        relatkey   = CONV string( relatkey )
        relatship  = relatship
      IMPORTING
        position   = lv_position
        parent_key = lv_parent ).
    lt_subtree[ 1 ]-parent_key = lv_parent.
    LOOP AT lt_subtree INTO ls_node.
      INSERT ls_node INTO mt_html_nodes INDEX lv_position + sy-tabix - 1.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD refresh_tree_html.
    mv_html_outdated = abap_true.
  ENDMETHOD.

  METHOD prepare_render.
    IF mv_html_outdated = abap_false.
      RETURN.
    ENDIF.
    CLEAR mv_html_outdated.
    cl_gui_control=>set_html( control = me
                              html    = tree_html( ) ).
  ENDMETHOD.

  METHOD leave_page.
    ms_open_menu = ms_menu.
    CLEAR ms_menu.
    CLEAR mv_ensure_visible.
    CLEAR mv_scroll_command.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD receive_frontend_values.
    READ TABLE values INTO DATA(ls_top) WITH KEY name = 'top'.
    IF sy-subrc = 0 AND find_node( ls_top-value ) > 0.
      mv_html_top_node = ls_top-value.
    ENDIF.
  ENDMETHOD.

  METHOD node_has_children.
    result = xsdbool(
      line_exists( mt_html_nodes[ parent_key = node_key ] )
      OR line_exists( mt_html_nodes[ node_key = node_key
                                     expander = abap_true ] ) ).
  ENDMETHOD.

  METHOD shown_nodes.
    TYPES: BEGIN OF ty_parent,
             node_key TYPE string,
             level    TYPE i,
             open     TYPE abap_bool,
           END OF ty_parent.
    DATA lt_parents TYPE HASHED TABLE OF ty_parent WITH UNIQUE KEY node_key.
    DATA lt_with_children TYPE ty_node_keys.
    DATA ls_parent TYPE ty_parent.
    DATA ls_shown TYPE ty_shown_node.
    DATA lv_deepest TYPE i.
    DATA lv_level_above TYPE i.

    LOOP AT mt_html_nodes INTO DATA(ls_node) WHERE parent_key IS NOT INITIAL.
      INSERT ls_node-parent_key INTO TABLE lt_with_children.
    ENDLOOP.
    LOOP AT mt_html_nodes INTO ls_node.
      CLEAR ls_parent.
      READ TABLE lt_parents INTO ls_parent WITH TABLE KEY node_key = ls_node-parent_key.
      ls_shown-node = ls_node.
      ls_shown-level = ls_parent-level + 1.
      ls_shown-visible = xsdbool( ls_node-hidden = abap_false
                                  AND ( ls_parent-level = 0 OR ls_parent-open = abap_true ) ).
      ls_shown-has_children = xsdbool( ls_node-expander = abap_true
                                       OR line_exists( lt_with_children[ table_line = ls_node-node_key ] ) ).
      IF ls_shown-visible = abap_true.
        lv_deepest = nmax( val1 = lv_deepest
                           val2 = ls_shown-level ).
      ENDIF.
      APPEND ls_shown TO result.
      INSERT VALUE #( node_key = ls_node-node_key
                      level    = ls_shown-level
                      open     = xsdbool( ls_shown-visible = abap_true AND ls_node-expanded = abap_true ) ) INTO TABLE lt_parents.
    ENDLOOP.
    LOOP AT result ASSIGNING FIELD-SYMBOL(<shown>).
      <shown>-shade = nmax( val1 = 0
                            val2 = nmin( val1 = 2
                                         val2 = lv_deepest - <shown>-level ) ).
      IF <shown>-visible = abap_true.
        <shown>-line = xsdbool( lv_level_above > 0 AND lv_level_above <> <shown>-level ).
        lv_level_above = <shown>-level.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD event_id.
    CASE event.
      WHEN 'TOGGLE'.
        result = eventid_expand_no_children.
      WHEN 'SELECT'.
        result = eventid_selection_changed.
      WHEN 'NODE_DOUBLE_CLICK'.
        result = eventid_node_double_click.
      WHEN 'CONTEXT'.
        result = eventid_node_context_menu_req.
      WHEN 'DEFAULT_CONTEXT'.
        result = eventid_def_context_menu_req.
      WHEN 'KEY'.
        result = eventid_node_keypress.
      WHEN OTHERS.
        result = -1.
    ENDCASE.
  ENDMETHOD.

  METHOD is_registered.
    result = xsdbool( line_exists( mt_frontend_events[ eventid = event_id( event ) ] ) ).
  ENDMETHOD.

  METHOD is_application_event.
    CASE event.
      WHEN 'DROP'.
        result = abap_true.
      WHEN 'MENU'.
        result = mv_context_appl.
      WHEN OTHERS.
        READ TABLE mt_frontend_events INTO DATA(ls_event) WITH KEY eventid = event_id( event ).
        result = xsdbool( sy-subrc = 0 AND ls_event-appl_event IS NOT INITIAL ).
    ENDCASE.
  ENDMETHOD.

  METHOD dispatch_frontend_event.
* Expanding and selecting happen in the frontend; the program hears of
* them only through the events it registered.
    DATA(lv_key) = VALUE string( params[ 1 ] OPTIONAL ).
    CASE event.
      WHEN 'DROP'.
        drop_on_node( params ).
        RETURN.
      WHEN 'MENU'.
        select_menu_function( params ).
        RETURN.
      WHEN 'DEFAULT_CONTEXT'.
        IF is_registered( event ) = abap_true.
          DATA(lo_menu) = NEW cl_ctmenu( ).
          RAISE EVENT default_context_menu_request EXPORTING menu = lo_menu.
          open_menu( kind = 'DEFAULT'
                     menu = lo_menu ).
        ENDIF.
        RETURN.
    ENDCASE.
    DATA(lv_index) = find_node( lv_key ).
    IF lv_index = 0 OR ( event <> 'TOGGLE' AND mt_html_nodes[ lv_index ]-disabled = abap_true ).
      RETURN.
    ENDIF.
    DATA(lv_registered) = is_registered( event ).
    CASE event.
      WHEN 'TOGGLE'.
        toggle_by_user( lv_key ).
      WHEN 'SELECT'.
        select_by_user( node_key = lv_key
                        mode     = VALUE #( params[ 2 ] OPTIONAL ) ).
        IF lv_registered = abap_true.
          RAISE EVENT selection_changed EXPORTING node_key = CONV tv_nodekey( lv_key ).
        ENDIF.
      WHEN 'NODE_DOUBLE_CLICK'.
        select_by_user( node_key = lv_key ).
        IF lv_registered = abap_true.
          RAISE EVENT node_double_click EXPORTING node_key = CONV tv_nodekey( lv_key ).
        ENDIF.
      WHEN 'KEY'.
        IF lv_registered = abap_true AND line_exists( mt_keys[ table_line = CONV i( params[ 2 ] ) ] ).
          RAISE EVENT node_keypress EXPORTING node_key = CONV tv_nodekey( lv_key )
                                              key      = CONV i( params[ 2 ] ).
        ENDIF.
      WHEN 'CONTEXT'.
        IF mv_keep_selection = abap_false AND mt_html_nodes[ lv_index ]-selected = abap_false.
          select_by_user( node_key = lv_key ).
        ENDIF.
        IF lv_registered = abap_true.
          lo_menu = NEW cl_ctmenu( ).
          RAISE EVENT node_context_menu_request EXPORTING node_key = CONV tv_nodekey( lv_key )
                                                          menu     = lo_menu.
          open_menu( kind     = 'NODE'
                     node_key = lv_key
                     menu     = lo_menu ).
        ENDIF.
    ENDCASE.
  ENDMETHOD.

  METHOD select_by_user.
    READ TABLE mt_html_nodes ASSIGNING FIELD-SYMBOL(<node>) WITH KEY node_key = node_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF mv_selection_mode = node_sel_mode_multiple AND mode = 'CTRL'.
      <node>-selected = xsdbool( <node>-selected = abap_false ).
      mv_anchor = node_key.
    ELSEIF mv_selection_mode = node_sel_mode_multiple AND mode = 'SHIFT' AND find_node( mv_anchor ) > 0.
      select_range( node_key ).
    ELSE.
      unselect_all( ).
      <node>-selected = abap_true.
      mv_anchor = node_key.
    ENDIF.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD select_range.
    DATA(lt_shown) = shown_nodes( ).
    DATA(lv_from) = find_node( mv_anchor ).
    DATA(lv_to) = find_node( node_key ).
    LOOP AT mt_html_nodes ASSIGNING FIELD-SYMBOL(<node>).
      DATA(lv_index) = sy-tabix.
      <node>-selected = xsdbool( lt_shown[ lv_index ]-visible = abap_true
                                 AND <node>-disabled = abap_false
                                 AND lv_index BETWEEN nmin( val1 = lv_from
                                                            val2 = lv_to )
                                                  AND nmax( val1 = lv_from
                                                            val2 = lv_to ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD toggle_by_user.
    DATA(ls_node) = mt_html_nodes[ find_node( node_key ) ].
    IF ls_node-expanded = abap_true.
      change_node( node_key = node_key
                   field    = 'EXPANDED'
                   value    = abap_false ).
      RETURN.
    ENDIF.
    IF NOT line_exists( mt_html_nodes[ parent_key = node_key ] ) AND is_registered( 'TOGGLE' ) = abap_true.
      RAISE EVENT expand_no_children EXPORTING node_key = CONV tv_nodekey( node_key ).
    ENDIF.
* The node stays closed when its handler added no nodes below it.
    change_node( node_key = node_key
                 field    = 'EXPANDED'
                 value    = xsdbool( line_exists( mt_html_nodes[ parent_key = node_key ] ) ) ).
  ENDMETHOD.

  METHOD drop_on_node.
    DATA(lv_node_key) = CONV tv_nodekey( VALUE string( params[ 1 ] OPTIONAL ) ).
    DATA(lv_source) = VALUE string( params[ 2 ] OPTIONAL ).
    DATA(lv_source_key) = VALUE string( params[ 3 ] OPTIONAL ).

    IF lv_node_key IS NOT INITIAL AND find_node( lv_node_key ) = 0.
      RETURN.
    ENDIF.
    DATA(lo_drop) = cl_gui_control=>start_drag( source_id = lv_source
                                                key       = lv_source_key
                                                flavor    = VALUE #( params[ 4 ] OPTIONAL ) ).
    IF lo_drop IS NOT BOUND.
      RETURN.
    ENDIF.
    RAISE EVENT on_drop_get_flavor EXPORTING node_key         = lv_node_key
                                             drag_drop_object = lo_drop
                                             flavors          = VALUE cndd_flavors( ( lo_drop->flavor ) ).
    IF lo_drop->state <> -1.
      RAISE EVENT on_drop EXPORTING node_key         = lv_node_key
                                    drag_drop_object = lo_drop.
      cl_gui_control=>end_drag( source_id = lv_source
                                key       = lv_source_key
                                object    = lo_drop ).
    ENDIF.
  ENDMETHOD.

  METHOD open_menu.
    ms_menu = VALUE #( kind     = kind
                       node_key = node_key
                       name     = name
                       items    = zcl_gg_context_menu_state=>get_items( menu ) ).
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD open_menu_html.
    IF ms_menu-items IS INITIAL OR ms_menu-kind <> kind OR ms_menu-node_key <> node_key OR ms_menu-name <> name.
      RETURN.
    ENDIF.
    result = |<div class="gg-context-popup">{ menu_html(
      items  = ms_menu-items
      event  = 'MENU'
      params = VALUE #( ( kind ) ( node_key ) ( name ) ) ) }</div>|.
  ENDMETHOD.

  METHOD select_menu_function.
    DATA(lv_kind) = VALUE string( params[ 1 ] OPTIONAL ).
    DATA(lv_node_key) = VALUE string( params[ 2 ] OPTIONAL ).
    DATA(lv_name) = VALUE string( params[ 3 ] OPTIONAL ).
    DATA(lv_fcode) = VALUE string( params[ 4 ] OPTIONAL ).

    DATA(lt_functions) = menu_functions( ms_open_menu-items ).
    IF ms_open_menu-kind = lv_kind AND ms_open_menu-node_key = lv_node_key AND ms_open_menu-name = lv_name
        AND line_exists( lt_functions[ table_line = lv_fcode ] ).
      raise_menu_select( kind     = lv_kind
                         node_key = lv_node_key
                         name     = lv_name
                         fcode    = CONV #( lv_fcode ) ).
    ENDIF.
  ENDMETHOD.

  METHOD raise_menu_select.
    CASE kind.
      WHEN 'NODE'.
        RAISE EVENT node_context_menu_select EXPORTING node_key = CONV tv_nodekey( node_key )
                                                       fcode    = fcode.
      WHEN 'DEFAULT'.
        RAISE EVENT default_context_menu_select EXPORTING fcode = fcode.
    ENDCASE.
  ENDMETHOD.

  METHOD context_attribute.
    IF is_registered( event ) = abap_true.
      result = | data-gg-context-event="{ frontend_event_value( event  = event
                                                                params = params ) }"|.
    ENDIF.
  ENDMETHOD.

  METHOD key_attributes.
    DATA lt_params TYPE string_table.

    IF is_registered( event ) = abap_false.
      RETURN.
    ENDIF.
    LOOP AT mt_keys INTO DATA(lv_key).
      lt_params = params.
      APPEND |{ lv_key }| TO lt_params.
      result = result && | data-gg-key-{ lv_key }="{ frontend_event_value( event  = event
                                                                           params = lt_params ) }"|.
    ENDLOOP.
  ENDMETHOD.

  METHOD node_event_attributes.
    DATA(lt_params) = VALUE string_table( ( node-node_key ) ).

    IF node-disabled = abap_true.
      RETURN.
    ENDIF.
    result = | data-gg-click-event="{ frontend_event_value( event  = 'SELECT'
                                                            params = lt_params ) }"|
             && | data-gg-dblclick-event="{ frontend_event_value( event  = 'NODE_DOUBLE_CLICK'
                                                                  params = lt_params ) }"|
             && context_attribute( event  = 'CONTEXT'
                                   params = lt_params )
             && key_attributes( event  = 'KEY'
                                params = lt_params ).
    IF mv_selection_mode = node_sel_mode_multiple.
      result = result
               && | data-gg-ctrl-click-event="{ frontend_event_value( event  = 'SELECT'
                                                                      params = VALUE #( ( node-node_key ) ( `CTRL` ) ) ) }"|
               && | data-gg-shift-click-event="{ frontend_event_value( event  = 'SELECT'
                                                                       params = VALUE #( ( node-node_key ) ( `SHIFT` ) ) ) }"|.
    ENDIF.
  ENDMETHOD.

  METHOD style_attributes.
    DATA(lv_class) = class.
    IF style > style_default.
      lv_class = |{ lv_class } gg-tree-style-{ style }|.
    ENDIF.
    result = | class="{ condense( lv_class ) }"|.
    READ TABLE mt_style_infos INTO DATA(ls_info) WITH KEY style = style.
    IF sy-subrc = 0.
      result = result && | aria-description="{ escape_html( ls_info-info ) }"|.
    ENDIF.
  ENDMETHOD.

  METHOD node_text.
    result = node-text.
  ENDMETHOD.

  METHOD node_content_html.
    result = |<span{ style_attributes( style = node-style
                                       class = COND #( WHEN node-disabled = abap_true THEN `gg-tree-label gg-state-disabled` ELSE `gg-tree-label` ) ) } tabindex="0"|
             && |{ node_event_attributes( node ) }>{ escape_html( node-text ) }</span>|.
  ENDMETHOD.

  METHOD toggle_html.
    IF shown-has_children = abap_false.
      result = '<span class="gg-tree-toggle" aria-hidden="true">&#8226;</span>'.
      RETURN.
    ENDIF.
    DATA(lv_open) = shown-node-expanded.
    result = |<button type="submit" class="gg-tree-toggle" name="gg_control_event" value="{ frontend_event_value( event  = 'TOGGLE'
                                                                                                                  params = VALUE #( ( shown-node-node_key ) ) ) }" formnovalidate|
             && | aria-label="{ COND string( WHEN lv_open = abap_true THEN 'Collapse' ELSE 'Expand' ) } { escape_html( node_text( shown-node ) ) }">|
             && |{ COND string( WHEN lv_open = abap_true THEN '&#9662;' ELSE '&#9656;' ) }</button>|.
  ENDMETHOD.

  METHOD icon_html.
    DATA lv_image TYPE string.

    DATA(ls_node) = shown-node.
    DATA(lv_folder) = xsdbool( ls_node-isfolder = abap_true OR shown-has_children = abap_true ).
    DATA(lv_open) = xsdbool( ls_node-expanded = abap_true AND shown-has_children = abap_true ).
    lv_image = ls_node-n_image.
    IF lv_folder = abap_true AND ls_node-exp_image IS NOT INITIAL AND ( lv_open = abap_true OR mv_show_exp_image = abap_true ).
      lv_image = ls_node-exp_image.
    ENDIF.
* BNONE stands for no image at all.
    IF lv_image = 'BNONE'.
      RETURN.
    ENDIF.
    DATA(lv_default) = COND string( WHEN lv_folder = abap_false THEN 'file-text'
                                    WHEN lv_open = abap_true THEN 'folder-open'
                                    ELSE 'folder' ).
    result = |<span class="gg-tree-node-icon" aria-hidden="true"{ COND string( WHEN lv_image IS NOT INITIAL
                                                                               THEN | data-gg-image="{ escape_html( lv_image ) }"| ) }|
             && |{ node_event_attributes( ls_node ) }>{ zcl_gg_host_icons=>icon( iv_name     = lv_image
                                                                                 iv_fallback = lv_default ) }</span>|.
  ENDMETHOD.

  METHOD row_attributes.
    DATA(ls_node) = shown-node.
    DATA(lv_class) = |{ class } { state_class( iv_selected = ls_node-selected
                                               iv_disabled = ls_node-disabled ) } gg-tree-shade-{ shown-shade }|.
    IF shown-line = abap_true.
      lv_class = lv_class && ` gg-tree-line`.
    ENDIF.
    DATA(lv_drag) = drag_attributes( handle     = ls_node-dragdropid
                                     control_id = control_id
                                     key        = ls_node-node_key ).
    DATA(lv_drop) = drop_attributes( handle     = ls_node-dragdropid
                                     control_id = control_id
                                     row        = ls_node-node_key ).
    IF lv_drag IS NOT INITIAL.
      REPLACE FIRST OCCURRENCE OF ' tabindex="0"' IN lv_drop WITH ''.
    ENDIF.
    result = | class="{ lv_class }" role="treeitem" aria-level="{ shown-level }"|
             && | data-tree-level="{ shown-level }" data-has-children="{ COND string( WHEN shown-has_children = abap_true THEN 'true' ELSE 'false' ) }"|
             && | data-node-key="{ escape_html( ls_node-node_key ) }" data-parent-key="{ escape_html( ls_node-parent_key ) }"|
             && COND string( WHEN shown-has_children = abap_false THEN ``
                             WHEN ls_node-expanded = abap_true THEN ` aria-expanded="true"`
                             ELSE ` aria-expanded="false"` )
             && COND string( WHEN ls_node-selected = abap_true THEN ` aria-selected="true"` ELSE ` aria-selected="false"` )
             && COND string( WHEN ls_node-disabled = abap_true THEN ` aria-disabled="true"` )
             && lv_drag && lv_drop.
  ENDMETHOD.

  METHOD node_tail_html.
    RETURN.
  ENDMETHOD.

  METHOD cell_attributes.
    RETURN.
  ENDMETHOD.

  METHOD header_html.
    RETURN.
  ENDMETHOD.

  METHOD frame_html.
    DATA lv_attributes TYPE string.

* The free area has the shade of the root nodes.
    DATA(lv_shade) = VALUE #( nodes[ 1 ]-shade OPTIONAL ).
    IF mv_html_top_node IS NOT INITIAL.
      lv_attributes = | data-gg-top-node="{ escape_html( mv_html_top_node ) }"|.
    ENDIF.
    IF mv_ensure_visible IS NOT INITIAL.
      lv_attributes = |{ lv_attributes } data-gg-ensure-visible="{ escape_html( mv_ensure_visible ) }"|.
    ENDIF.
    IF mv_scroll_command > 0.
      lv_attributes = |{ lv_attributes } data-gg-scroll-command="{ mv_scroll_command }"|.
    ENDIF.
    lv_attributes = lv_attributes
                    && context_attribute( 'DEFAULT_CONTEXT' )
                    && drop_attributes( handle     = mv_default_drop
                                        control_id = control_id
                                        row        = `` ).
    result = |<div class="gg-tree-control gg-tree-shade-{ lv_shade }{ COND string( WHEN mv_no_frame = abap_true THEN ` gg-tree-no-frame` ) }"{ lv_attributes }>|
             && |<input type="hidden" name="{ frontend_field_name( 'top' ) }" value="{ escape_html( mv_html_top_node ) }">|
             && |{ content }{ open_menu_html( 'DEFAULT' ) }</div>|.
  ENDMETHOD.

  METHOD tree_html.
    DATA(lt_shown) = shown_nodes( ).
    DATA(lv_html) = header_html( )
                    && |<ul class="gg-tree" role="tree" aria-label="Tree"{ COND string( WHEN mv_selection_mode = node_sel_mode_multiple THEN ` aria-multiselectable="true"` ) }>|.
    LOOP AT lt_shown INTO DATA(ls_shown) WHERE visible = abap_true.
      lv_html = lv_html
                && |<li{ row_attributes( shown = ls_shown
                                         class = 'gg-tree-node' ) } style="padding-left:{ ( ls_shown-level - 1 ) * 18 }px">|
                && |<span class="gg-tree-cell"{ cell_attributes( ls_shown-level ) }>|
                && toggle_html( ls_shown )
                && icon_html( ls_shown )
                && node_content_html( ls_shown-node )
                && `</span>`
                && node_tail_html( ls_shown-node )
                && open_menu_html( kind     = 'NODE'
                                   node_key = ls_shown-node-node_key )
                && `</li>`.
    ENDLOOP.
    result = frame_html( nodes   = lt_shown
                         content = lv_html && `</ul>` ).
  ENDMETHOD.

ENDCLASS.
