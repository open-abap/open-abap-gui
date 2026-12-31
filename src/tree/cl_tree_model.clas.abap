CLASS cl_tree_model DEFINITION PUBLIC.
  PUBLIC SECTION.
    CONSTANTS node_sel_mode_single TYPE i VALUE 0.
    CONSTANTS node_sel_mode_multiple TYPE i VALUE 1.

    CONSTANTS relat_first_child TYPE i VALUE 0.
    CONSTANTS relat_last_child TYPE i VALUE 1.
    CONSTANTS relat_prev_sibling TYPE i VALUE 2.
    CONSTANTS relat_next_sibling TYPE i VALUE 3.
    CONSTANTS relat_first_sibling TYPE i VALUE 4.
    CONSTANTS relat_last_sibling TYPE i VALUE 5.

    CONSTANTS eventid_def_context_menu_req TYPE i VALUE 1.
    CONSTANTS eventid_node_context_menu_req TYPE i VALUE 2.
    CONSTANTS eventid_node_double_click TYPE i VALUE 3.
    CONSTANTS eventid_node_keypress TYPE i VALUE 4.
    CONSTANTS eventid_selection_changed TYPE i VALUE 5.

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

* What a search found.
    CONSTANTS find_no_match TYPE i VALUE 0.
    CONSTANTS find_match TYPE i VALUE 1.
    CONSTANTS find_expander_node_hit TYPE i VALUE 2.
    CONSTANTS find_canceled TYPE i VALUE 3.

    EVENTS default_context_menu_request
      EXPORTING
        VALUE(menu) TYPE REF TO cl_ctmenu.

    EVENTS default_context_menu_select
      EXPORTING
        VALUE(fcode) TYPE sy-ucomm.

    EVENTS drop
      EXPORTING
        VALUE(node_key)         TYPE tm_nodekey
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS drop_get_flavor
      EXPORTING
        VALUE(node_key)         TYPE tm_nodekey
        VALUE(flavors)          TYPE cndd_flavors
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS expand_no_children
      EXPORTING
        VALUE(node_key) TYPE tm_nodekey.

    EVENTS node_context_menu_request
      EXPORTING
        VALUE(node_key) TYPE tm_nodekey
        VALUE(menu)     TYPE REF TO cl_ctmenu.

    EVENTS node_context_menu_select
      EXPORTING
        VALUE(node_key) TYPE tm_nodekey
        VALUE(fcode)    TYPE sy-ucomm.

    EVENTS node_double_click
      EXPORTING
        VALUE(node_key) TYPE tm_nodekey.

    EVENTS node_keypress
      EXPORTING
        VALUE(node_key) TYPE tm_nodekey
        VALUE(key)      TYPE i.

    EVENTS selection_changed
      EXPORTING
        VALUE(node_key) TYPE tm_nodekey.

    METHODS constructor
      IMPORTING
        node_selection_mode TYPE i
        hide_selection      TYPE abap_bool OPTIONAL
      EXCEPTIONS
        illegal_node_selection_mode.

* The model exists without a control. After the control was destroyed with its
* container, a new one shows the model as it was.
    METHODS create_tree_control
      IMPORTING
        lifetime   TYPE i OPTIONAL
        parent     TYPE REF TO cl_gui_container
        shellstyle TYPE i OPTIONAL
      EXPORTING
        control    TYPE REF TO cl_gui_control
      EXCEPTIONS
        lifetime_error
        cntl_system_error
        create_error
        failed
        tree_control_already_created.

    METHODS node_set_disabled
      IMPORTING
        node_key TYPE tm_nodekey
        disabled TYPE abap_bool
      EXCEPTIONS
        node_not_found.

    METHODS node_set_dragdropid
      IMPORTING
        node_key   TYPE tm_nodekey
        dragdropid TYPE int2
      EXCEPTIONS
        node_not_found.

    METHODS node_set_expanded_image
      IMPORTING
        node_key  TYPE tm_nodekey
        exp_image TYPE tv_image
      EXCEPTIONS
        node_not_found.

    METHODS node_set_expander
      IMPORTING
        node_key TYPE tm_nodekey
        expander TYPE abap_bool
      EXCEPTIONS
        node_not_found.

    METHODS node_set_hidden
      IMPORTING
        node_key TYPE tm_nodekey
        hidden   TYPE abap_bool
      EXCEPTIONS
        node_not_found.

    METHODS node_set_image
      IMPORTING
        node_key TYPE tm_nodekey
        image    TYPE tv_image
      EXCEPTIONS
        node_not_found.

    METHODS node_set_is_folder
      IMPORTING
        node_key  TYPE tm_nodekey
        is_folder TYPE abap_bool
      EXCEPTIONS
        node_not_found
        node_has_children.

    METHODS node_set_no_branch
      IMPORTING
        node_key  TYPE tm_nodekey
        no_branch TYPE abap_bool
      EXCEPTIONS
        node_not_found.

    METHODS node_set_style
      IMPORTING
        node_key TYPE tm_nodekey
        style    TYPE i
      EXCEPTIONS
        node_not_found.

    METHODS node_set_user_object
      IMPORTING
        node_key    TYPE tm_nodekey
        user_object TYPE REF TO object
      EXCEPTIONS
        node_not_found.

    METHODS node_get_user_object
      IMPORTING
        node_key    TYPE tm_nodekey
      EXPORTING
        user_object TYPE REF TO object
      EXCEPTIONS
        node_not_found.

    METHODS node_get_parent
      IMPORTING
        node_key        TYPE tm_nodekey
      EXPORTING
        parent_node_key TYPE tm_nodekey
      EXCEPTIONS
        node_not_found.

    METHODS node_get_children
      IMPORTING
        node_key       TYPE tm_nodekey
      EXPORTING
        node_key_table TYPE treemnotab
      EXCEPTIONS
        node_not_found.

    METHODS node_get_nr_of_children
      IMPORTING
        node_key       TYPE tm_nodekey
      EXPORTING
        nr_of_children TYPE i
      EXCEPTIONS
        node_not_found.

    METHODS node_get_first_child
      IMPORTING
        node_key       TYPE tm_nodekey
      EXPORTING
        child_node_key TYPE tm_nodekey
      EXCEPTIONS
        node_not_found.

    METHODS node_get_last_child
      IMPORTING
        node_key       TYPE tm_nodekey
      EXPORTING
        child_node_key TYPE tm_nodekey
      EXCEPTIONS
        node_not_found.

    METHODS node_get_next_sibling
      IMPORTING
        node_key         TYPE tm_nodekey
      EXPORTING
        sibling_node_key TYPE tm_nodekey
      EXCEPTIONS
        node_not_found.

    METHODS node_get_prev_sibling
      IMPORTING
        node_key         TYPE tm_nodekey
      EXPORTING
        sibling_node_key TYPE tm_nodekey
      EXCEPTIONS
        node_not_found.

    METHODS node_key_in_tree
      IMPORTING
        node_key           TYPE tm_nodekey
      RETURNING
        VALUE(key_in_tree) TYPE abap_bool.

    METHODS node_keys_in_tree
      IMPORTING
        node_key_table        TYPE treemnotab
      EXPORTING
        node_keys_in_tree     TYPE treemnotab
        node_keys_not_in_tree TYPE treemnotab.

    METHODS get_all_node_keys
      EXPORTING
        node_key_table TYPE treemnotab.

    METHODS get_root_nodes
      EXPORTING
        node_key_table TYPE treemnotab.

    METHODS get_first_root_node
      RETURNING
        VALUE(node_key) TYPE tm_nodekey.

    METHODS get_last_root_node
      RETURNING
        VALUE(node_key) TYPE tm_nodekey.

    METHODS get_nr_of_nodes
      RETURNING
        VALUE(nr_of_nodes) TYPE i.

    METHODS get_nr_of_root_nodes
      RETURNING
        VALUE(nr_of_root_nodes) TYPE i.

    METHODS move_node
      IMPORTING
        node_key          TYPE tm_nodekey
        relative_node_key TYPE tm_nodekey
        relationship      TYPE i
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed
        node_not_found
        move_error
        relative_node_not_found
        illegal_relationship.

    METHODS delete_node
      IMPORTING
        node_key TYPE tm_nodekey
      EXCEPTIONS
        node_not_found.

    METHODS delete_nodes
      IMPORTING
        node_key_table TYPE treemnotab
      EXCEPTIONS
        error_in_node_key_table.

    METHODS delete_all_nodes.

    METHODS expand_node
      IMPORTING
        node_key            TYPE tm_nodekey
        expand_predecessors TYPE abap_bool OPTIONAL
        expand_subtree      TYPE abap_bool OPTIONAL
        level_count         TYPE i OPTIONAL
      EXCEPTIONS
        node_not_found.

    METHODS expand_nodes
      IMPORTING
        node_key_table TYPE treemnotab
      EXCEPTIONS
        error_in_node_key_table.

    METHODS expand_node_predecessors
      IMPORTING
        node_key TYPE tm_nodekey
      EXCEPTIONS
        node_not_found.

    METHODS expand_root_nodes
      IMPORTING
        expand_subtree TYPE abap_bool OPTIONAL
        level_count    TYPE i OPTIONAL
      EXCEPTIONS
        illegal_level_count.

* SAP GUI limits how many nodes these two open; a page has no such limit.
    METHODS save_expand_all_nodes
      EXPORTING
        all_nodes_expanded TYPE abap_bool.

    METHODS save_expand_subtree
      IMPORTING
        node_key           TYPE tm_nodekey
      EXPORTING
        all_nodes_expanded TYPE abap_bool
      EXCEPTIONS
        node_not_found.

    METHODS collapse_node
      IMPORTING
        node_key         TYPE tm_nodekey
        collapse_subtree TYPE abap_bool OPTIONAL
      EXCEPTIONS
        node_not_found.

    METHODS collapse_all_nodes.

    METHODS get_expanded_nodes
      IMPORTING
        no_hidden_nodes TYPE abap_bool OPTIONAL
      EXPORTING
        node_key_table  TYPE treemnotab
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed.

    METHODS get_selected_node
      EXPORTING
        node_key TYPE tm_nodekey
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed
        single_node_selection_only.

    METHODS get_selected_nodes
      EXPORTING
        node_key_table TYPE treemnotab
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed
        multiple_node_selection_only.

    METHODS set_selected_node
      IMPORTING
        node_key TYPE tm_nodekey
      EXCEPTIONS
        single_node_selection_only
        node_not_found.

    METHODS select_nodes
      IMPORTING
        node_key_table TYPE treemnotab
      EXCEPTIONS
        multiple_node_selection_only
        error_in_node_key_table.

    METHODS unselect_nodes
      IMPORTING
        node_key_table TYPE treemnotab
      EXCEPTIONS
        multiple_node_selection_only
        error_in_node_key_table.

    METHODS unselect_all.

    METHODS ensure_visible
      IMPORTING
        node_key TYPE tm_nodekey
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed
        node_not_found.

    METHODS set_top_node
      IMPORTING
        node_key TYPE tm_nodekey
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed
        node_not_found.

    METHODS get_top_node
      EXPORTING
        node_key TYPE tm_nodekey
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed.

    METHODS scroll
      IMPORTING
        scroll_command TYPE i
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed
        illegal_scroll_command.

* The page always shows the model as it is when the page is built.
    METHODS update_view
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed.

    METHODS add_key_stroke
      IMPORTING
        key TYPE i
      EXCEPTIONS
        illegal_key.

    METHODS remove_all_key_strokes.

    METHODS get_key_strokes
      EXPORTING
        key_strokes TYPE treeminteg.

    METHODS set_ctx_menu_select_event_appl
      IMPORTING
        appl_event TYPE abap_bool.

    METHODS get_ctx_menu_select_event_appl
      RETURNING
        VALUE(appl_event) TYPE abap_bool.

    METHODS set_disable_sel_change_ctx_men
      IMPORTING
        disable_sel_change_ctx_men TYPE abap_bool.

    METHODS set_default_drop
      IMPORTING
        drag_drop TYPE REF TO cl_dragdrop.

    METHODS get_default_drop
      RETURNING
        VALUE(drag_drop) TYPE REF TO cl_dragdrop.

    METHODS set_folder_show_exp_image
      IMPORTING
        folder_show_exp_image TYPE abap_bool.

    METHODS get_folder_show_exp_image
      RETURNING
        VALUE(folder_show_exp_image) TYPE abap_bool.

    METHODS set_has_3d_frame
      IMPORTING
        has_3d_frame TYPE abap_bool.

    METHODS get_hide_selection
      RETURNING
        VALUE(hide_selection) TYPE abap_bool.

    METHODS get_node_selection_mode
      RETURNING
        VALUE(node_selection_mode) TYPE i.

    METHODS add_style_info
      IMPORTING
        style TYPE i
        info  TYPE clike.

    METHODS clear_style_info
      IMPORTING
        style TYPE i.

    METHODS clear_all_style_infos.

  PROTECTED SECTION.
* A node with the fields of the node tables of all models.
    TYPES: BEGIN OF ty_node_row,
             node_key   TYPE string,
             relatkey   TYPE string,
             relatship  TYPE i,
             hidden     TYPE abap_bool,
             disabled   TYPE abap_bool,
             isfolder   TYPE abap_bool,
             n_image    TYPE tv_image,
             exp_image  TYPE tv_image,
             style      TYPE i,
             no_branch  TYPE abap_bool,
             expander   TYPE abap_bool,
             dragdropid TYPE i,
             userobject TYPE REF TO object,
             itemsincom TYPE abap_bool,
             last_hitem TYPE string,
             text       TYPE string,
           END OF ty_node_row.
    TYPES ty_node_rows TYPE STANDARD TABLE OF ty_node_row WITH DEFAULT KEY.

    CONSTANTS c_alive TYPE i VALUE 0.
    CONSTANTS c_not_existing TYPE i VALUE 1.
    CONSTANTS c_dead TYPE i VALUE 2.

* The control behind the model holds the nodes, also before it is on a screen.
    DATA mo_tree TYPE REF TO cl_tree_control_base.
    DATA mt_events TYPE cntl_simple_events.

    METHODS set_tree
      IMPORTING
        tree TYPE REF TO cl_tree_control_base.

    METHODS control_state
      RETURNING
        VALUE(result) TYPE i.

* The number the control has for an event of the model; 0 for no event.
    METHODS view_event_id
      IMPORTING
        eventid       TYPE i
      RETURNING
        VALUE(result) TYPE i.

    METHODS register_events
      IMPORTING
        events        TYPE cntl_simple_events
      RETURNING
        VALUE(result) TYPE abap_bool.

* The control knows twelve characters of a key; longer ones get a stand-in.
    METHODS view_key
      IMPORTING
        node_key      TYPE tm_nodekey
      RETURNING
        VALUE(result) TYPE string.

    METHODS model_key
      IMPORTING
        view_key      TYPE string
      RETURNING
        VALUE(result) TYPE tm_nodekey.

    METHODS model_keys
      IMPORTING
        view_keys     TYPE treev_nks
      RETURNING
        VALUE(result) TYPE treemnotab.

* The place of a node in the table of the control; 0 if there is none.
    METHODS find
      IMPORTING
        node_key      TYPE tm_nodekey
      RETURNING
        VALUE(result) TYPE i.

    METHODS change
      IMPORTING
        node_key      TYPE tm_nodekey
        field         TYPE string
        value         TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

* The result is the exception to raise, empty when the node was added.
    METHODS insert_row
      IMPORTING
        row           TYPE ty_node_row
      RETURNING
        VALUE(result) TYPE string.

* Adds all rows of a node table, or none if one of them is wrong.
    METHODS insert_rows
      IMPORTING
        node_table    TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS update_rows
      IMPORTING
        node_table    TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS node_row
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE ty_node_row.

* The nodes from ROOT_NODE_KEY down, or all, ready to be added to a model.
    METHODS tree_rows
      IMPORTING
        root_node_key TYPE tm_nodekey OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_node_rows.

* False when START_NODE does not exist.
    METHODS start_search
      IMPORTING
        search_string         TYPE string
        pattern_search        TYPE abap_bool OPTIONAL
        start_node            TYPE tm_nodekey OPTIONAL
        stop_at_expander_node TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(result)         TYPE abap_bool.

* Goes on behind the last hit. Nodes that were added below an expander since
* then are searched too.
    METHODS search_next
      EXPORTING
        result_type TYPE i
        node_key    TYPE tm_nodekey.

    METHODS text_matches
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS node_matches
      IMPORTING
        view_key      TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

  PRIVATE SECTION.
    CONSTANTS c_view_key_length TYPE i VALUE 12.
    CONSTANTS c_unknown_key TYPE string VALUE `?unknown?key?`.

    TYPES: BEGIN OF ty_long_key,
             node_key TYPE string,
             view_key TYPE string,
           END OF ty_long_key.
    TYPES: BEGIN OF ty_user_object,
             node_key   TYPE string,
             object     TYPE REF TO object,
             incomplete TYPE abap_bool,
           END OF ty_user_object.
* STEP counts what was done at the node: 1 compared its text, 2 looked at its
* expander.
    TYPES: BEGIN OF ty_search,
             text     TYPE string,
             pattern  TYPE abap_bool,
             stop     TYPE abap_bool,
             node_key TYPE string,
             step     TYPE i,
           END OF ty_search.

    DATA mv_node_selection_mode TYPE i.
    DATA mv_hide_selection TYPE abap_bool.
    DATA mv_created TYPE abap_bool.
    DATA mo_default_drop TYPE REF TO cl_dragdrop.
    DATA mv_last_long_key TYPE i.
    DATA mt_long_keys TYPE HASHED TABLE OF ty_long_key WITH UNIQUE KEY node_key.
    DATA mt_user_objects TYPE HASHED TABLE OF ty_user_object WITH UNIQUE KEY node_key.
    DATA ms_search TYPE ty_search.

    METHODS add_long_key
      IMPORTING
        node_key TYPE string.

    METHODS forget_deleted_nodes.

    METHODS set_user_object
      IMPORTING
        node_key    TYPE tm_nodekey
        user_object TYPE REF TO object
        incomplete  TYPE abap_bool OPTIONAL.

* FIRST_CHILD is also what a row without a relationship has, so such a root
* follows the roots that are there.
    METHODS view_relationship
      IMPORTING
        relationship  TYPE i
        relative      TYPE tm_nodekey
      RETURNING
        VALUE(result) TYPE i.

* The children of a node; the roots for no node.
    METHODS children
      IMPORTING
        node_key      TYPE tm_nodekey
      RETURNING
        VALUE(result) TYPE treemnotab.

    METHODS sibling
      IMPORTING
        node_key      TYPE tm_nodekey
        offset        TYPE i
      RETURNING
        VALUE(result) TYPE tm_nodekey.

    METHODS expand_above
      IMPORTING
        index TYPE i.

    METHODS on_default_menu_request FOR EVENT default_context_menu_request OF cl_tree_control_base
      IMPORTING
        menu.

    METHODS on_default_menu_select FOR EVENT default_context_menu_select OF cl_tree_control_base
      IMPORTING
        fcode.

    METHODS on_drop FOR EVENT on_drop OF cl_tree_control_base
      IMPORTING
        node_key
        drag_drop_object.

    METHODS on_drop_get_flavor FOR EVENT on_drop_get_flavor OF cl_tree_control_base
      IMPORTING
        node_key
        flavors
        drag_drop_object.

    METHODS on_expand_no_children FOR EVENT expand_no_children OF cl_tree_control_base
      IMPORTING
        node_key.

    METHODS on_node_menu_request FOR EVENT node_context_menu_request OF cl_tree_control_base
      IMPORTING
        node_key
        menu.

    METHODS on_node_menu_select FOR EVENT node_context_menu_select OF cl_tree_control_base
      IMPORTING
        node_key
        fcode.

    METHODS on_node_double_click FOR EVENT node_double_click OF cl_tree_control_base
      IMPORTING
        node_key.

    METHODS on_node_keypress FOR EVENT node_keypress OF cl_tree_control_base
      IMPORTING
        node_key
        key.

    METHODS on_selection_changed FOR EVENT selection_changed OF cl_tree_control_base
      IMPORTING
        node_key.
ENDCLASS.

CLASS cl_tree_model IMPLEMENTATION.

  METHOD constructor.
    IF node_selection_mode <> node_sel_mode_single AND node_selection_mode <> node_sel_mode_multiple.
      RAISE illegal_node_selection_mode.
    ENDIF.
    mv_node_selection_mode = node_selection_mode.
    mv_hide_selection = xsdbool( hide_selection IS NOT INITIAL ).
  ENDMETHOD.

  METHOD create_tree_control.
    CLEAR control.
    IF control_state( ) = c_alive.
      RAISE tree_control_already_created.
    ENDIF.
    IF parent IS NOT BOUND.
      RAISE create_error.
    ENDIF.
    mo_tree->attach( parent ).
    mv_created = abap_true.
    control = mo_tree.
  ENDMETHOD.

  METHOD node_set_disabled.
    IF change( node_key = node_key
               field    = 'DISABLED'
               value    = disabled ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_dragdropid.
    IF change( node_key = node_key
               field    = 'DRAGDROPID'
               value    = dragdropid ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_expanded_image.
    IF change( node_key = node_key
               field    = 'EXP_IMAGE'
               value    = exp_image ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_expander.
    IF change( node_key = node_key
               field    = 'EXPANDER'
               value    = expander ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_hidden.
    IF change( node_key = node_key
               field    = 'HIDDEN'
               value    = hidden ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_image.
    IF change( node_key = node_key
               field    = 'N_IMAGE'
               value    = image ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_is_folder.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    IF is_folder IS INITIAL AND children( node_key ) IS NOT INITIAL.
      RAISE node_has_children.
    ENDIF.
    change( node_key = node_key
            field    = 'ISFOLDER'
            value    = is_folder ).
  ENDMETHOD.

  METHOD node_set_no_branch.
    IF change( node_key = node_key
               field    = 'NO_BRANCH'
               value    = no_branch ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_style.
    IF change( node_key = node_key
               field    = 'STYLE'
               value    = style ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD node_set_user_object.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    set_user_object( node_key    = node_key
                     user_object = user_object ).
  ENDMETHOD.

  METHOD node_get_user_object.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    user_object = VALUE #( mt_user_objects[ node_key = node_key ]-object OPTIONAL ).
  ENDMETHOD.

  METHOD node_get_parent.
    DATA(lv_index) = find( node_key ).
    IF lv_index = 0.
      RAISE node_not_found.
    ENDIF.
    parent_node_key = model_key( mo_tree->mt_html_nodes[ lv_index ]-parent_key ).
  ENDMETHOD.

  METHOD node_get_children.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    node_key_table = children( node_key ).
  ENDMETHOD.

  METHOD node_get_nr_of_children.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    nr_of_children = lines( children( node_key ) ).
  ENDMETHOD.

  METHOD node_get_first_child.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    DATA(lt_children) = children( node_key ).
    child_node_key = VALUE #( lt_children[ 1 ] OPTIONAL ).
  ENDMETHOD.

  METHOD node_get_last_child.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    DATA(lt_children) = children( node_key ).
    child_node_key = VALUE #( lt_children[ lines( lt_children ) ] OPTIONAL ).
  ENDMETHOD.

  METHOD node_get_next_sibling.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    sibling_node_key = sibling( node_key = node_key
                                offset   = 1 ).
  ENDMETHOD.

  METHOD node_get_prev_sibling.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    sibling_node_key = sibling( node_key = node_key
                                offset   = -1 ).
  ENDMETHOD.

  METHOD node_key_in_tree.
    key_in_tree = xsdbool( find( node_key ) > 0 ).
  ENDMETHOD.

  METHOD node_keys_in_tree.
    CLEAR: node_keys_in_tree, node_keys_not_in_tree.
    LOOP AT node_key_table INTO DATA(lv_node_key).
      IF find( lv_node_key ) > 0.
        APPEND lv_node_key TO node_keys_in_tree.
      ELSE.
        APPEND lv_node_key TO node_keys_not_in_tree.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_all_node_keys.
    CLEAR node_key_table.
    LOOP AT mo_tree->mt_html_nodes INTO DATA(ls_node).
      APPEND model_key( ls_node-node_key ) TO node_key_table.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_root_nodes.
    node_key_table = children( `` ).
  ENDMETHOD.

  METHOD get_first_root_node.
    DATA(lt_roots) = children( `` ).
    node_key = VALUE #( lt_roots[ 1 ] OPTIONAL ).
  ENDMETHOD.

  METHOD get_last_root_node.
    DATA(lt_roots) = children( `` ).
    node_key = VALUE #( lt_roots[ lines( lt_roots ) ] OPTIONAL ).
  ENDMETHOD.

  METHOD get_nr_of_nodes.
    nr_of_nodes = lines( mo_tree->mt_html_nodes ).
  ENDMETHOD.

  METHOD get_nr_of_root_nodes.
    nr_of_root_nodes = lines( children( `` ) ).
  ENDMETHOD.

  METHOD move_node.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    IF relationship < relat_first_child OR relationship > relat_last_sibling.
      RAISE illegal_relationship.
    ENDIF.
    mo_tree->move_node(
      EXPORTING
        node_key           = CONV #( view_key( node_key ) )
        relatkey           = CONV #( view_key( relative_node_key ) )
        relatship          = view_relationship( relationship = relationship
                                                relative     = relative_node_key )
      EXCEPTIONS
        node_not_found     = 1
        relative_not_found = 2
        OTHERS             = 3 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE relative_node_not_found.
      WHEN 3.
        RAISE move_error.
    ENDCASE.
    change( node_key = node_key
            field    = 'RELATKEY'
            value    = view_key( relative_node_key ) ).
    change( node_key = node_key
            field    = 'RELATSHIP'
            value    = view_relationship( relationship = relationship
                                          relative     = relative_node_key ) ).
  ENDMETHOD.

  METHOD delete_node.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    mo_tree->delete_subtree( view_key( node_key ) ).
    forget_deleted_nodes( ).
  ENDMETHOD.

  METHOD delete_nodes.
    LOOP AT node_key_table INTO DATA(lv_node_key).
      IF find( lv_node_key ) = 0.
        RAISE error_in_node_key_table.
      ENDIF.
    ENDLOOP.
* A node of the table may be gone already, with a node above it.
    LOOP AT node_key_table INTO lv_node_key.
      mo_tree->delete_subtree( view_key( lv_node_key ) ).
    ENDLOOP.
    forget_deleted_nodes( ).
  ENDMETHOD.

  METHOD delete_all_nodes.
    mo_tree->delete_all_nodes( ).
    forget_deleted_nodes( ).
  ENDMETHOD.

  METHOD expand_node.
    DATA(lv_index) = find( node_key ).
    IF lv_index = 0.
      RAISE node_not_found.
    ENDIF.
    IF expand_predecessors IS NOT INITIAL.
      expand_above( lv_index ).
    ENDIF.
    mo_tree->expand_levels( index          = lv_index
                            level_count    = level_count
                            expand_subtree = expand_subtree ).
  ENDMETHOD.

  METHOD expand_nodes.
    LOOP AT node_key_table INTO DATA(lv_node_key).
      IF find( lv_node_key ) = 0.
        RAISE error_in_node_key_table.
      ENDIF.
    ENDLOOP.
    LOOP AT node_key_table INTO lv_node_key.
      expand_node( lv_node_key ).
    ENDLOOP.
  ENDMETHOD.

  METHOD expand_node_predecessors.
    DATA(lv_index) = find( node_key ).
    IF lv_index = 0.
      RAISE node_not_found.
    ENDIF.
    expand_above( lv_index ).
  ENDMETHOD.

  METHOD expand_root_nodes.
    mo_tree->expand_root_nodes(
      EXPORTING
        level_count         = level_count
        expand_subtree      = expand_subtree
      EXCEPTIONS
        illegal_level_count = 1
        OTHERS              = 2 ).
    IF sy-subrc <> 0.
      RAISE illegal_level_count.
    ENDIF.
  ENDMETHOD.

  METHOD save_expand_all_nodes.
    mo_tree->expand_root_nodes( expand_subtree = abap_true ).
    all_nodes_expanded = abap_true.
  ENDMETHOD.

  METHOD save_expand_subtree.
    CLEAR all_nodes_expanded.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    expand_node( node_key       = node_key
                 expand_subtree = abap_true ).
    all_nodes_expanded = abap_true.
  ENDMETHOD.

  METHOD collapse_node.
    DATA(lv_view_key) = view_key( node_key ).
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    IF collapse_subtree IS NOT INITIAL.
      mo_tree->collapse_subtree( CONV #( lv_view_key ) ).
    ELSE.
      change( node_key = node_key
              field    = 'EXPANDED'
              value    = abap_false ).
    ENDIF.
  ENDMETHOD.

  METHOD collapse_all_nodes.
    mo_tree->collapse_all_nodes( ).
  ENDMETHOD.

  METHOD get_expanded_nodes.
    DATA lt_view_keys TYPE treev_nks.

    CLEAR node_key_table.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    mo_tree->get_expanded_nodes(
      EXPORTING
        no_hidden_nodes = no_hidden_nodes
      CHANGING
        node_key_table  = lt_view_keys ).
    node_key_table = model_keys( lt_view_keys ).
  ENDMETHOD.

  METHOD get_selected_node.
    CLEAR node_key.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    IF mv_node_selection_mode = node_sel_mode_multiple.
      RAISE single_node_selection_only.
    ENDIF.
    LOOP AT mo_tree->mt_html_nodes INTO DATA(ls_node) WHERE selected = abap_true.
      node_key = model_key( ls_node-node_key ).
    ENDLOOP.
  ENDMETHOD.

  METHOD get_selected_nodes.
    CLEAR node_key_table.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    IF mv_node_selection_mode = node_sel_mode_single.
      RAISE multiple_node_selection_only.
    ENDIF.
    LOOP AT mo_tree->mt_html_nodes INTO DATA(ls_node) WHERE selected = abap_true.
      APPEND model_key( ls_node-node_key ) TO node_key_table.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_selected_node.
    IF mv_node_selection_mode = node_sel_mode_multiple.
      RAISE single_node_selection_only.
    ENDIF.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    mo_tree->set_selected_node( CONV #( view_key( node_key ) ) ).
  ENDMETHOD.

  METHOD select_nodes.
    IF mv_node_selection_mode = node_sel_mode_single.
      RAISE multiple_node_selection_only.
    ENDIF.
    LOOP AT node_key_table INTO DATA(lv_node_key).
      IF find( lv_node_key ) = 0.
        RAISE error_in_node_key_table.
      ENDIF.
    ENDLOOP.
    LOOP AT node_key_table INTO lv_node_key.
      change( node_key = lv_node_key
              field    = 'SELECTED'
              value    = abap_true ).
    ENDLOOP.
  ENDMETHOD.

  METHOD unselect_nodes.
    IF mv_node_selection_mode = node_sel_mode_single.
      RAISE multiple_node_selection_only.
    ENDIF.
    LOOP AT node_key_table INTO DATA(lv_node_key).
      IF find( lv_node_key ) = 0.
        RAISE error_in_node_key_table.
      ENDIF.
    ENDLOOP.
    LOOP AT node_key_table INTO lv_node_key.
      change( node_key = lv_node_key
              field    = 'SELECTED'
              value    = abap_false ).
    ENDLOOP.
  ENDMETHOD.

  METHOD unselect_all.
    mo_tree->unselect_all( ).
  ENDMETHOD.

  METHOD ensure_visible.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    mo_tree->ensure_visible( CONV #( view_key( node_key ) ) ).
  ENDMETHOD.

  METHOD set_top_node.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    mo_tree->set_top_node( CONV #( view_key( node_key ) ) ).
  ENDMETHOD.

  METHOD get_top_node.
    DATA lv_view_key TYPE tv_nodekey.

    CLEAR node_key.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    mo_tree->get_top_node( IMPORTING node_key = lv_view_key ).
    node_key = model_key( CONV #( lv_view_key ) ).
  ENDMETHOD.

  METHOD scroll.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    mo_tree->scroll(
      EXPORTING
        scroll_command         = scroll_command
      EXCEPTIONS
        illegal_scroll_command = 1
        OTHERS                 = 2 ).
    IF sy-subrc <> 0.
      RAISE illegal_scroll_command.
    ENDIF.
  ENDMETHOD.

  METHOD update_view.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
  ENDMETHOD.

  METHOD add_key_stroke.
    mo_tree->add_key_stroke(
      EXPORTING
        key         = key
      EXCEPTIONS
        illegal_key = 1
        OTHERS      = 2 ).
    IF sy-subrc <> 0.
      RAISE illegal_key.
    ENDIF.
  ENDMETHOD.

  METHOD remove_all_key_strokes.
    mo_tree->remove_all_key_strokes( ).
  ENDMETHOD.

  METHOD get_key_strokes.
    key_strokes = mo_tree->mt_keys.
  ENDMETHOD.

  METHOD set_ctx_menu_select_event_appl.
    mo_tree->set_ctx_menu_select_event_appl( appl_event ).
  ENDMETHOD.

  METHOD get_ctx_menu_select_event_appl.
    appl_event = mo_tree->mv_context_appl.
  ENDMETHOD.

  METHOD set_disable_sel_change_ctx_men.
    mo_tree->set_disable_sel_change_ctx_men( disable_sel_change_ctx_men ).
  ENDMETHOD.

  METHOD set_default_drop.
    mo_default_drop = drag_drop.
    IF drag_drop IS BOUND.
      mo_tree->set_default_drop( drag_drop ).
    ENDIF.
  ENDMETHOD.

  METHOD get_default_drop.
    drag_drop = mo_default_drop.
  ENDMETHOD.

  METHOD set_folder_show_exp_image.
    mo_tree->set_folder_show_exp_image( folder_show_exp_image ).
  ENDMETHOD.

  METHOD get_folder_show_exp_image.
    folder_show_exp_image = mo_tree->mv_show_exp_image.
  ENDMETHOD.

  METHOD set_has_3d_frame.
    mo_tree->set_has_3d_frame( has_3d_frame ).
  ENDMETHOD.

  METHOD get_hide_selection.
    hide_selection = mv_hide_selection.
  ENDMETHOD.

  METHOD get_node_selection_mode.
    node_selection_mode = mv_node_selection_mode.
  ENDMETHOD.

  METHOD add_style_info.
    mo_tree->add_style_info( style = style
                             info  = info ).
  ENDMETHOD.

  METHOD clear_style_info.
    mo_tree->clear_style_info( style ).
  ENDMETHOD.

  METHOD clear_all_style_infos.
    mo_tree->clear_all_style_infos( ).
  ENDMETHOD.

  METHOD set_tree.
    mo_tree = tree.
    mo_tree->free( ).
    SET HANDLER on_default_menu_request FOR mo_tree.
    SET HANDLER on_default_menu_select FOR mo_tree.
    SET HANDLER on_drop FOR mo_tree.
    SET HANDLER on_drop_get_flavor FOR mo_tree.
    SET HANDLER on_expand_no_children FOR mo_tree.
    SET HANDLER on_node_menu_request FOR mo_tree.
    SET HANDLER on_node_menu_select FOR mo_tree.
    SET HANDLER on_node_double_click FOR mo_tree.
    SET HANDLER on_node_keypress FOR mo_tree.
    SET HANDLER on_selection_changed FOR mo_tree.
    register_events( mt_events ).
  ENDMETHOD.

  METHOD control_state.
    IF mv_created = abap_false.
      result = c_not_existing.
    ELSEIF mo_tree->mv_alive = abap_false.
      result = c_dead.
    ENDIF.
  ENDMETHOD.

  METHOD view_event_id.
    result = SWITCH #( eventid
                       WHEN eventid_def_context_menu_req THEN cl_tree_control_base=>eventid_def_context_menu_req
                       WHEN eventid_node_context_menu_req THEN cl_tree_control_base=>eventid_node_context_menu_req
                       WHEN eventid_node_double_click THEN cl_tree_control_base=>eventid_node_double_click
                       WHEN eventid_node_keypress THEN cl_tree_control_base=>eventid_node_keypress
                       WHEN eventid_selection_changed THEN cl_tree_control_base=>eventid_selection_changed ).
  ENDMETHOD.

  METHOD register_events.
    DATA lt_view_events TYPE cntl_simple_events.

    LOOP AT events INTO DATA(ls_event).
      ls_event-eventid = view_event_id( ls_event-eventid ).
      IF ls_event-eventid = 0.
        RETURN.
      ENDIF.
      APPEND ls_event TO lt_view_events.
    ENDLOOP.
* EXPAND_NO_CHILDREN needs no registration.
    APPEND VALUE #( eventid = cl_tree_control_base=>eventid_expand_no_children ) TO lt_view_events.
    mt_events = events.
    mo_tree->set_registered_events( lt_view_events ).
    result = abap_true.
  ENDMETHOD.

  METHOD view_key.
    result = node_key.
    IF strlen( result ) > c_view_key_length.
      result = VALUE #( mt_long_keys[ node_key = result ]-view_key DEFAULT c_unknown_key ).
    ENDIF.
  ENDMETHOD.

  METHOD model_key.
    result = view_key.
    READ TABLE mt_long_keys INTO DATA(ls_long_key) WITH KEY view_key = view_key.
    IF sy-subrc = 0.
      result = ls_long_key-node_key.
    ENDIF.
  ENDMETHOD.

  METHOD model_keys.
    LOOP AT view_keys INTO DATA(lv_view_key).
      APPEND model_key( CONV #( lv_view_key ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD find.
    result = mo_tree->find_node( view_key( node_key ) ).
  ENDMETHOD.

  METHOD change.
    result = mo_tree->change_node( node_key = view_key( node_key )
                                   field    = field
                                   value    = value ).
  ENDMETHOD.

  METHOD insert_row.
    IF row-node_key IS INITIAL.
      result = 'NODE_KEY_EMPTY'.
    ELSEIF find( row-node_key ) > 0.
      result = 'NODE_KEY_EXISTS'.
    ELSEIF row-relatkey IS NOT INITIAL AND find( row-relatkey ) = 0.
      result = 'RELATIVE_NODE_NOT_FOUND'.
    ELSEIF insert_rows( VALUE ty_node_rows( ( row ) ) ) = abap_false.
      result = 'ILLEGAL_RELATIONSHIP'.
    ENDIF.
  ENDMETHOD.

  METHOD insert_rows.
    DATA ls_row TYPE ty_node_row.
    DATA lt_rows TYPE ty_node_rows.
    DATA lt_view_rows TYPE ty_node_rows.

    LOOP AT node_table ASSIGNING FIELD-SYMBOL(<row>).
      CLEAR ls_row.
      MOVE-CORRESPONDING <row> TO ls_row.
      IF ls_row-relatship < relat_first_child OR ls_row-relatship > relat_last_sibling.
        forget_deleted_nodes( ).
        RETURN.
      ENDIF.
      APPEND ls_row TO lt_rows.
      ls_row-relatship = view_relationship( relationship = ls_row-relatship
                                            relative     = ls_row-relatkey ).
      ls_row-relatkey = view_key( ls_row-relatkey ).
      add_long_key( ls_row-node_key ).
      ls_row-node_key = view_key( ls_row-node_key ).
      APPEND ls_row TO lt_view_rows.
    ENDLOOP.
    result = mo_tree->insert_nodes( lt_view_rows ).
    IF result = abap_false.
      forget_deleted_nodes( ).
      RETURN.
    ENDIF.
    LOOP AT lt_rows INTO ls_row WHERE userobject IS BOUND OR itemsincom IS NOT INITIAL.
      set_user_object( node_key    = ls_row-node_key
                       user_object = ls_row-userobject
                       incomplete  = ls_row-itemsincom ).
    ENDLOOP.
  ENDMETHOD.

  METHOD update_rows.
    DATA lt_keys TYPE treemnotab.
    DATA lv_node_key TYPE tm_nodekey.
    FIELD-SYMBOLS <field> TYPE any.
    FIELD-SYMBOLS <update> TYPE any.

    LOOP AT node_table ASSIGNING FIELD-SYMBOL(<row>).
      ASSIGN COMPONENT 'NODE_KEY' OF STRUCTURE <row> TO <field>.
      lv_node_key = <field>.
      IF find( lv_node_key ) = 0.
        RETURN.
      ENDIF.
      APPEND lv_node_key TO lt_keys.
    ENDLOOP.
    LOOP AT node_table ASSIGNING <row>.
      lv_node_key = lt_keys[ sy-tabix ].
      mo_tree->update_node_fields( node_key = view_key( lv_node_key )
                                   row      = <row> ).
      ASSIGN COMPONENT 'U_USEROBJE' OF STRUCTURE <row> TO <update>.
      IF <update> IS INITIAL.
        ASSIGN COMPONENT 'U_ALL' OF STRUCTURE <row> TO <update>.
      ENDIF.
      IF <update> IS NOT INITIAL.
        ASSIGN COMPONENT 'USEROBJECT' OF STRUCTURE <row> TO <field>.
        set_user_object( node_key    = lv_node_key
                         user_object = <field> ).
      ENDIF.
    ENDLOOP.
    result = abap_true.
  ENDMETHOD.

  METHOD node_row.
    DATA(ls_node) = mo_tree->mt_html_nodes[ index ].
    MOVE-CORRESPONDING ls_node TO result.
    result-node_key = model_key( ls_node-node_key ).
    result-relatkey = model_key( ls_node-relatkey ).
    result-relatship = SWITCH #( ls_node-relatship
                                 WHEN cl_tree_control_base=>relat_last_child THEN relat_last_child
                                 WHEN cl_tree_control_base=>relat_prev_sibling THEN relat_prev_sibling
                                 WHEN cl_tree_control_base=>relat_next_sibling THEN relat_next_sibling
                                 WHEN cl_tree_control_base=>relat_first_sibling THEN relat_first_sibling
                                 WHEN cl_tree_control_base=>relat_last_sibling THEN COND i( WHEN ls_node-relatkey IS NOT INITIAL
                                                                                            THEN relat_last_sibling ) ).
    READ TABLE mt_user_objects INTO DATA(ls_user_object) WITH TABLE KEY node_key = result-node_key.
    IF sy-subrc = 0.
      result-userobject = ls_user_object-object.
      result-itemsincom = ls_user_object-incomplete.
    ENDIF.
  ENDMETHOD.

  METHOD tree_rows.
    DATA(lv_from) = 1.
    DATA(lv_to) = lines( mo_tree->mt_html_nodes ).
    IF root_node_key IS NOT INITIAL.
      lv_from = find( root_node_key ).
      lv_to = mo_tree->subtree_end( lv_from ) - 1.
    ENDIF.
    LOOP AT mo_tree->mt_html_nodes INTO DATA(ls_node) FROM lv_from TO lv_to.
      DATA(ls_row) = node_row( sy-tabix ).
      ls_row-relatkey = COND #( WHEN ls_row-node_key <> root_node_key THEN model_key( ls_node-parent_key ) ).
      ls_row-relatship = relat_last_child.
      APPEND ls_row TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD start_search.
    CLEAR ms_search.
    DATA(lv_index) = COND i( WHEN start_node IS INITIAL THEN 1 ELSE find( start_node ) ).
    IF lv_index = 0.
      RETURN.
    ENDIF.
    ms_search-text = search_string.
    ms_search-pattern = pattern_search.
    ms_search-stop = stop_at_expander_node.
    ms_search-node_key = VALUE #( mo_tree->mt_html_nodes[ lv_index ]-node_key OPTIONAL ).
    result = abap_true.
  ENDMETHOD.

  METHOD search_next.
    CLEAR node_key.
    result_type = find_no_match.
    DATA(lv_index) = mo_tree->find_node( ms_search-node_key ).
    WHILE lv_index > 0 AND lv_index <= lines( mo_tree->mt_html_nodes ).
      DATA(ls_node) = mo_tree->mt_html_nodes[ lv_index ].
      IF ms_search-node_key <> ls_node-node_key.
        ms_search-node_key = ls_node-node_key.
        ms_search-step = 0.
      ENDIF.
      ms_search-step = ms_search-step + 1.
      IF ms_search-step = 1 AND node_matches( ls_node-node_key ) = abap_true.
        result_type = find_match.
      ELSEIF ms_search-step = 2 AND ms_search-stop IS NOT INITIAL AND ls_node-expander IS NOT INITIAL
          AND children( model_key( ls_node-node_key ) ) IS INITIAL.
        result_type = find_expander_node_hit.
      ENDIF.
      IF result_type <> find_no_match.
        node_key = model_key( ls_node-node_key ).
        RETURN.
      ENDIF.
      IF ms_search-step > 1.
        lv_index = lv_index + 1.
      ENDIF.
    ENDWHILE.
  ENDMETHOD.

  METHOD text_matches.
    IF ms_search-pattern IS NOT INITIAL.
      result = xsdbool( text CP ms_search-text ).
    ELSE.
      result = xsdbool( text CS ms_search-text ).
    ENDIF.
  ENDMETHOD.

  METHOD node_matches.
    result = text_matches( mo_tree->mt_html_nodes[ mo_tree->find_node( view_key ) ]-text ).
  ENDMETHOD.

  METHOD add_long_key.
    IF strlen( node_key ) > c_view_key_length AND NOT line_exists( mt_long_keys[ node_key = node_key ] ).
      mv_last_long_key = mv_last_long_key + 1.
      INSERT VALUE #( node_key = node_key
                      view_key = |~{ mv_last_long_key }| ) INTO TABLE mt_long_keys.
    ENDIF.
  ENDMETHOD.

  METHOD forget_deleted_nodes.
    LOOP AT mt_user_objects INTO DATA(ls_user_object).
      IF find( ls_user_object-node_key ) = 0.
        DELETE TABLE mt_user_objects FROM ls_user_object.
      ENDIF.
    ENDLOOP.
    LOOP AT mt_long_keys INTO DATA(ls_long_key).
      IF find( ls_long_key-node_key ) = 0.
        DELETE TABLE mt_long_keys FROM ls_long_key.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_user_object.
    DELETE TABLE mt_user_objects WITH TABLE KEY node_key = node_key.
    INSERT VALUE #( node_key   = node_key
                    object     = user_object
                    incomplete = incomplete ) INTO TABLE mt_user_objects.
  ENDMETHOD.

  METHOD view_relationship.
    result = SWITCH #( relationship
                       WHEN relat_last_child THEN cl_tree_control_base=>relat_last_child
                       WHEN relat_prev_sibling THEN cl_tree_control_base=>relat_prev_sibling
                       WHEN relat_next_sibling THEN cl_tree_control_base=>relat_next_sibling
                       WHEN relat_first_sibling THEN cl_tree_control_base=>relat_first_sibling
                       WHEN relat_last_sibling THEN cl_tree_control_base=>relat_last_sibling
                       ELSE cl_tree_control_base=>relat_first_child ).
    IF relative IS INITIAL AND relationship = relat_first_child.
      result = cl_tree_control_base=>relat_last_sibling.
    ENDIF.
  ENDMETHOD.

  METHOD children.
    DATA(lv_parent) = view_key( node_key ).
    LOOP AT mo_tree->mt_html_nodes INTO DATA(ls_node) WHERE parent_key = lv_parent.
      APPEND model_key( ls_node-node_key ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD sibling.
    DATA(lt_siblings) = children( model_key( mo_tree->mt_html_nodes[ find( node_key ) ]-parent_key ) ).
    DATA(lv_index) = line_index( lt_siblings[ table_line = node_key ] ) + offset.
    result = VALUE #( lt_siblings[ lv_index ] OPTIONAL ).
  ENDMETHOD.

  METHOD expand_above.
    DATA(lv_parent) = mo_tree->mt_html_nodes[ index ]-parent_key.
    WHILE lv_parent IS NOT INITIAL.
      mo_tree->change_node( node_key = lv_parent
                            field    = 'EXPANDED'
                            value    = abap_true ).
      lv_parent = mo_tree->mt_html_nodes[ mo_tree->find_node( lv_parent ) ]-parent_key.
    ENDWHILE.
  ENDMETHOD.

  METHOD on_default_menu_request.
    RAISE EVENT default_context_menu_request
      EXPORTING
        menu = menu.
  ENDMETHOD.

  METHOD on_default_menu_select.
    RAISE EVENT default_context_menu_select
      EXPORTING
        fcode = fcode.
  ENDMETHOD.

  METHOD on_drop.
    RAISE EVENT drop
      EXPORTING
        node_key         = model_key( CONV #( node_key ) )
        drag_drop_object = drag_drop_object.
  ENDMETHOD.

  METHOD on_drop_get_flavor.
    RAISE EVENT drop_get_flavor
      EXPORTING
        node_key         = model_key( CONV #( node_key ) )
        flavors          = flavors
        drag_drop_object = drag_drop_object.
  ENDMETHOD.

  METHOD on_expand_no_children.
    RAISE EVENT expand_no_children
      EXPORTING
        node_key = model_key( CONV #( node_key ) ).
  ENDMETHOD.

  METHOD on_node_menu_request.
    RAISE EVENT node_context_menu_request
      EXPORTING
        node_key = model_key( CONV #( node_key ) )
        menu     = menu.
  ENDMETHOD.

  METHOD on_node_menu_select.
    RAISE EVENT node_context_menu_select
      EXPORTING
        node_key = model_key( CONV #( node_key ) )
        fcode    = fcode.
  ENDMETHOD.

  METHOD on_node_double_click.
    RAISE EVENT node_double_click
      EXPORTING
        node_key = model_key( CONV #( node_key ) ).
  ENDMETHOD.

  METHOD on_node_keypress.
    RAISE EVENT node_keypress
      EXPORTING
        node_key = model_key( CONV #( node_key ) )
        key      = key.
  ENDMETHOD.

  METHOD on_selection_changed.
    RAISE EVENT selection_changed
      EXPORTING
        node_key = model_key( CONV #( node_key ) ).
  ENDMETHOD.

ENDCLASS.
