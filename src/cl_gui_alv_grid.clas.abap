* cl_salv_table is a friend so a SALV table renders through this grid: it
* supplies its function toolbar and reads the grid markup for fullscreen output.
CLASS cl_gui_alv_grid DEFINITION PUBLIC INHERITING FROM cl_gui_alv_grid_base GLOBAL FRIENDS cl_salv_table cl_alv_changed_data_protocol.
  PUBLIC SECTION.
    METHODS enable_fullscreen_events.

* What the program of REUSE_ALV_GRID_DISPLAY gives a list on the full screen:
* the texts around it, and a GUI status of its own.
    METHODS set_fullscreen_frame
      IMPORTING
        iv_top_html TYPE string
        iv_end_html TYPE string.

    METHODS set_fullscreen_status
      IMPORTING
        ir_status TYPE REF TO data.

    METHODS constructor
      IMPORTING
        i_parent         TYPE REF TO cl_gui_container
        i_applogparent   TYPE REF TO cl_gui_container OPTIONAL
        i_shellstyle     TYPE any OPTIONAL
        i_lifetime       TYPE any OPTIONAL
        i_parentdbg      TYPE any OPTIONAL
        i_graphicsparent TYPE any OPTIONAL
        i_name           TYPE any OPTIONAL
        i_fcat_complete  TYPE any OPTIONAL
        i_appl_events    TYPE char1 DEFAULT space.

    METHODS get_selected_cells_id
      EXPORTING
        et_cells TYPE lvc_t_ceno.

    METHODS set_selected_cells_id
      IMPORTING
        it_cells TYPE lvc_t_ceno.

    METHODS set_frontend_layout
      IMPORTING
        is_layout TYPE any.

    METHODS select_text_in_curr_cell.

    METHODS get_selected_columns
      EXPORTING
        et_index_columns TYPE lvc_t_col.

    METHODS set_user_command
      IMPORTING
        i_ucomm TYPE sy-ucomm.

    CLASS-METHODS cell_display
      IMPORTING
        is_data     TYPE any
        i_int_value TYPE any
      EXPORTING
        e_ext_value TYPE any
      CHANGING
        cs_fieldcat TYPE lvc_s_fcat.

    METHODS set_table_for_first_display
      IMPORTING
        i_buffer_active      TYPE any OPTIONAL
        i_bypassing_buffer   TYPE abap_bool OPTIONAL
        i_consistency_check  TYPE abap_bool OPTIONAL
        i_structure_name     TYPE any OPTIONAL
        VALUE(is_variant)    TYPE disvariant OPTIONAL
        i_save               TYPE c OPTIONAL
        i_default            TYPE abap_bool DEFAULT abap_true
        VALUE(is_layout)     TYPE lvc_s_layo OPTIONAL
        is_print             TYPE any OPTIONAL
        it_special_groups    TYPE lvc_t_sgrp OPTIONAL
        it_toolbar_excluding TYPE any OPTIONAL
        it_hyperlink         TYPE any OPTIONAL
        it_alv_graphics      TYPE any OPTIONAL
        it_except_qinfo      TYPE lvc_t_qinf OPTIONAL
        ir_salv_adapter      TYPE REF TO object OPTIONAL
      CHANGING
        it_outtab            TYPE STANDARD TABLE
        it_fieldcatalog      TYPE any OPTIONAL
        it_sort              TYPE any OPTIONAL
        it_filter            TYPE any OPTIONAL
      EXCEPTIONS
        invalid_parameter_combination
        program_error
        too_many_lines.

    METHODS get_selected_rows
      EXPORTING
        et_index_rows TYPE lvc_t_row
        et_row_no     TYPE lvc_t_roid.

    METHODS refresh_table_display
      IMPORTING
        VALUE(is_stable)      TYPE lvc_s_stbl OPTIONAL
        VALUE(i_soft_refresh) TYPE char1 OPTIONAL
      EXCEPTIONS
        finished.

    METHODS get_filtered_entries
      EXPORTING
        et_filtered_entries TYPE lvc_t_fidx.

    METHODS list_processing_events
      IMPORTING
        i_event_name   TYPE char30
        i_dyndoc_id    TYPE REF TO cl_dd_document OPTIONAL
        ip_subtot_line TYPE REF TO data OPTIONAL
        i_table_index  TYPE i OPTIONAL.

    EVENTS double_click
      EXPORTING
        VALUE(e_row)     TYPE lvc_s_row OPTIONAL
        VALUE(e_column)  TYPE lvc_s_col OPTIONAL
        VALUE(es_row_no) TYPE lvc_s_roid OPTIONAL.

    EVENTS subtotal_text
      EXPORTING
        VALUE(es_subtottxt_info) TYPE lvc_s_stxt OPTIONAL
        VALUE(ep_subtot_line)    TYPE REF TO data OPTIONAL
        VALUE(e_event_data)      TYPE REF TO cl_alv_event_data OPTIONAL.

    EVENTS onf4
      EXPORTING
        VALUE(e_fieldname)   TYPE lvc_fname OPTIONAL
        VALUE(e_fieldvalue)  TYPE lvc_value OPTIONAL
        VALUE(es_row_no)     TYPE lvc_s_roid OPTIONAL
        VALUE(er_event_data) TYPE REF TO cl_alv_event_data OPTIONAL
        VALUE(et_bad_cells)  TYPE lvc_t_modi OPTIONAL
        VALUE(e_display)     TYPE char1 OPTIONAL.

    EVENTS ondropcomplete
      EXPORTING
        VALUE(e_row)         TYPE lvc_s_row OPTIONAL
        VALUE(e_column)      TYPE lvc_s_col OPTIONAL
        VALUE(es_row_no)     TYPE lvc_s_roid OPTIONAL
        VALUE(e_dragdropobj) TYPE REF TO cl_dragdropobject OPTIONAL.

    EVENTS ondrop
      EXPORTING
        VALUE(e_row)         TYPE lvc_s_row OPTIONAL
        VALUE(e_column)      TYPE lvc_s_col OPTIONAL
        VALUE(es_row_no)     TYPE lvc_s_roid OPTIONAL
        VALUE(e_dragdropobj) TYPE REF TO cl_dragdropobject OPTIONAL.

    EVENTS ondrag
      EXPORTING
        VALUE(e_row)         TYPE lvc_s_row OPTIONAL
        VALUE(e_column)      TYPE lvc_s_col OPTIONAL
        VALUE(es_row_no)     TYPE lvc_s_roid OPTIONAL
        VALUE(e_dragdropobj) TYPE REF TO cl_dragdropobject OPTIONAL.

    EVENTS data_changed
      EXPORTING
        VALUE(er_data_changed) TYPE REF TO cl_alv_changed_data_protocol OPTIONAL
        VALUE(e_onf4)          TYPE char1 OPTIONAL
        VALUE(e_onf4_before)   TYPE char1 OPTIONAL
        VALUE(e_onf4_after)    TYPE char1 OPTIONAL
        VALUE(e_ucomm)         TYPE sy-ucomm OPTIONAL.

    EVENTS onf1
      EXPORTING
        VALUE(e_fieldname)   TYPE lvc_fname OPTIONAL
        VALUE(es_row_no)     TYPE lvc_s_roid OPTIONAL
        VALUE(er_event_data) TYPE REF TO cl_alv_event_data OPTIONAL.

    EVENTS before_user_command
      EXPORTING
        VALUE(e_ucomm) TYPE sy-ucomm OPTIONAL.

    EVENTS ondropgetflavor
      EXPORTING
        VALUE(e_row)         TYPE lvc_s_row OPTIONAL
        VALUE(e_column)      TYPE lvc_s_col OPTIONAL
        VALUE(es_row_no)     TYPE lvc_s_roid OPTIONAL
        VALUE(e_dragdropobj) TYPE REF TO cl_dragdropobject OPTIONAL
        VALUE(e_flavors)     TYPE cndd_flavors OPTIONAL.

    EVENTS after_user_command
      EXPORTING
        VALUE(e_ucomm)         TYPE sy-ucomm OPTIONAL
        VALUE(e_saved)         TYPE abap_bool OPTIONAL
        VALUE(e_not_processed) TYPE abap_bool OPTIONAL.

* Raised once the selection has settled, after REGISTER_DELAYED_EVENT was
* called with MC_EVT_DELAYED_CHANGE_SELECT. The event carries no parameters.
    EVENTS delayed_changed_sel_callback.

    EVENTS user_command
      EXPORTING
        VALUE(e_ucomm) TYPE sy-ucomm OPTIONAL.

    EVENTS hotspot_click
      EXPORTING
        VALUE(e_row_id)    TYPE lvc_s_row OPTIONAL
        VALUE(e_column_id) TYPE lvc_s_col OPTIONAL
        VALUE(es_row_no)   TYPE lvc_s_roid OPTIONAL.

    EVENTS toolbar
      EXPORTING
        VALUE(e_object)      TYPE REF TO cl_alv_event_toolbar_set OPTIONAL
        VALUE(e_interactive) TYPE char1 OPTIONAL.

    EVENTS button_click
      EXPORTING
        VALUE(es_col_id) TYPE lvc_s_col OPTIONAL
        VALUE(es_row_no) TYPE lvc_s_roid OPTIONAL.

    EVENTS data_changed_finished
      EXPORTING
        VALUE(e_modified)    TYPE abap_bool
        VALUE(et_good_cells) TYPE lvc_t_modi OPTIONAL.

    EVENTS menu_button
      EXPORTING
        VALUE(e_object) TYPE REF TO cl_ctmenu OPTIONAL
        VALUE(e_ucomm)  TYPE sy-ucomm OPTIONAL.

    EVENTS context_menu_request
      EXPORTING
        VALUE(e_object) TYPE REF TO cl_ctmenu.

    EVENTS after_refresh.

    EVENTS delayed_callback.

    EVENTS end_of_list
      EXPORTING
        VALUE(e_dyndoc_id) TYPE REF TO cl_dd_document OPTIONAL.

    EVENTS print_top_of_list.

    EVENTS print_end_of_list.

    EVENTS print_top_of_page
      EXPORTING
        VALUE(table_index) TYPE i OPTIONAL.

    EVENTS print_end_of_page.

    EVENTS top_of_page
      EXPORTING
        VALUE(e_dyndoc_id) TYPE REF TO cl_dd_document OPTIONAL
        VALUE(table_index) TYPE i OPTIONAL.

    CLASS-METHODS offline
      RETURNING
        VALUE(e_offline) TYPE i.

    METHODS set_sort_criteria
      IMPORTING
        it_sort TYPE lvc_t_sort
      EXCEPTIONS
        no_fieldcatalog_available.

    METHODS save_variant
      IMPORTING
        i_dialog      TYPE abap_bool DEFAULT abap_true
      EXPORTING
        VALUE(e_exit) TYPE abap_bool.

    METHODS set_variant
      IMPORTING
        is_variant TYPE disvariant
        i_save     TYPE c OPTIONAL.

    METHODS set_ready_for_input
      IMPORTING
        i_ready_for_input TYPE i.

    METHODS set_selected_rows
      IMPORTING
        it_index_rows            TYPE any OPTIONAL
        it_row_no                TYPE any OPTIONAL
        is_keep_other_selections TYPE abap_bool OPTIONAL.

    METHODS set_toolbar_interactive.

    METHODS set_gridtitle
      IMPORTING
        i_gridtitle TYPE lvc_title.

    METHODS set_delta_cells
      IMPORTING
        it_delta_cells  TYPE lvc_t_modi
        i_modified      TYPE abap_bool OPTIONAL
        i_frontend_only TYPE abap_bool OPTIONAL.

    METHODS check_changed_data
      EXPORTING
        e_valid   TYPE abap_bool
      CHANGING
        c_refresh TYPE abap_bool DEFAULT abap_true.

    METHODS get_frontend_layout
      EXPORTING
        es_layout TYPE lvc_s_layo.

    METHODS get_frontend_fieldcatalog
      EXPORTING
        et_fieldcatalog TYPE lvc_t_fcat.

    METHODS set_frontend_fieldcatalog
      IMPORTING
        it_fieldcatalog TYPE lvc_t_fcat.

    METHODS get_current_cell
      EXPORTING
        e_row     TYPE i
        e_value   TYPE c
        e_col     TYPE i
        es_row_id TYPE lvc_s_row
        es_col_id TYPE lvc_s_col
        es_row_no TYPE lvc_s_roid.

    METHODS set_current_cell_via_id
      IMPORTING
        is_row_id    TYPE lvc_s_row OPTIONAL
        is_column_id TYPE lvc_s_col OPTIONAL
        is_row_no    TYPE lvc_s_roid OPTIONAL.

    METHODS get_scroll_info_via_id
      EXPORTING
        es_row_no   TYPE lvc_s_roid
        es_row_info TYPE lvc_s_row
        es_col_info TYPE lvc_s_col.

    METHODS register_edit_event
      IMPORTING
        i_event_id TYPE i
      EXCEPTIONS
        error.

    METHODS set_scroll_info_via_id
      IMPORTING
        is_row_info TYPE lvc_s_row OPTIONAL
        is_col_info TYPE lvc_s_col
        is_row_no   TYPE lvc_s_roid OPTIONAL.

    METHODS get_subtotals
      EXPORTING
        ep_collect00   TYPE REF TO data
        ep_collect01   TYPE REF TO data
        ep_collect02   TYPE REF TO data
        ep_collect03   TYPE REF TO data
        ep_collect04   TYPE REF TO data
        ep_collect05   TYPE REF TO data
        ep_collect06   TYPE REF TO data
        ep_collect07   TYPE REF TO data
        ep_collect08   TYPE REF TO data
        ep_collect09   TYPE REF TO data
        et_grouplevels TYPE lvc_t_grpl.

    METHODS set_selected_columns
      IMPORTING
        it_col_table             TYPE lvc_t_col
        is_keep_other_selections TYPE abap_bool OPTIONAL.

    METHODS register_f4_for_fields
      IMPORTING
        it_f4 TYPE lvc_t_f4.

    METHODS get_frontend_print
      EXPORTING
        es_print TYPE lvc_s_prnt.

    METHODS get_sort_criteria
      EXPORTING
        et_sort TYPE lvc_t_sort.

    METHODS get_variant
      EXPORTING
        es_variant TYPE disvariant
        e_save     TYPE char1.

    METHODS set_drop_down_table
      IMPORTING
        it_drop_down       TYPE lvc_t_drop OPTIONAL
        it_drop_down_alias TYPE lvc_t_dral OPTIONAL.

    METHODS get_filter_criteria
      EXPORTING
        et_filter TYPE lvc_t_filt.

    METHODS get_selected_cells
      EXPORTING
        et_cell TYPE lvc_t_cell.

    METHODS register_delayed_event
      IMPORTING
        i_event_id TYPE i.

    METHODS is_ready_for_input
      IMPORTING
        i_row_id               TYPE i OPTIONAL
        is_col_id              TYPE lvc_s_col OPTIONAL
      RETURNING
        VALUE(ready_for_input) TYPE i.

    METHODS set_function_code
      IMPORTING
        has_lvc_format TYPE abap_bool DEFAULT abap_false
      CHANGING
        c_ucomm        TYPE sy-ucomm.

    METHODS set_filter_criteria
      IMPORTING
        it_filter TYPE lvc_t_filt.

    METHODS set_selected_cells
      IMPORTING
        it_cells TYPE lvc_t_cell.

    METHODS set_3d_border
      IMPORTING
        border TYPE i
      EXCEPTIONS
        error.

    METHODS raise_event
      IMPORTING
      i_ucomm         TYPE sy-ucomm OPTIONAL
      i_user_command  TYPE abap_bool OPTIONAL
      i_not_processed TYPE abap_bool OPTIONAL
      PREFERRED PARAMETER i_ucomm.

    CONSTANTS mc_fc_average TYPE ui_func VALUE '&AVERAGE'.
    CONSTANTS mc_fc_back_classic TYPE ui_func VALUE '&F03'.
    CONSTANTS mc_fc_call_abc TYPE ui_func VALUE '&ABC'.
    CONSTANTS mc_fc_call_chain TYPE ui_func VALUE '&BEBN'.
    CONSTANTS mc_fc_call_crbatch TYPE ui_func VALUE '&CRBATCH'.
    CONSTANTS mc_fc_call_crweb TYPE ui_func VALUE '&CRWEB'.
    CONSTANTS mc_fc_call_lineitems TYPE ui_func VALUE '&BEB1'.
    CONSTANTS mc_fc_call_master_data TYPE ui_func VALUE '&BEB2'.
    CONSTANTS mc_fc_call_more TYPE ui_func VALUE '&BEB3'.
    CONSTANTS mc_fc_call_report TYPE ui_func VALUE '&BEB9'.
    CONSTANTS mc_fc_call_xint TYPE ui_func VALUE '&XINT'.
    CONSTANTS mc_fc_call_xxl TYPE ui_func VALUE '&XXL'.
    CONSTANTS mc_fc_check TYPE ui_func VALUE '&CHECK'.
    CONSTANTS mc_fc_col_invisible TYPE ui_func VALUE '&COL_INV'.
    CONSTANTS mc_fc_col_optimize TYPE ui_func VALUE '&OPTIMIZE'.
    CONSTANTS mc_fc_count TYPE ui_func VALUE '&COUNT'.
    CONSTANTS mc_fc_current_variant TYPE ui_func VALUE '&COL0'.
    CONSTANTS mc_fc_data_save TYPE ui_func VALUE '&DATA_SAVE'.
    CONSTANTS mc_fc_delete_filter TYPE ui_func VALUE '&DELETE_FILTER'.
    CONSTANTS mc_fc_deselect_all TYPE ui_func VALUE '&SAL'.
    CONSTANTS mc_fc_detail TYPE ui_func VALUE '&DETAIL'.
    CONSTANTS mc_fc_excl_all TYPE ui_func VALUE '&EXCLALLFC'.
    CONSTANTS mc_fc_expcrdata TYPE ui_func VALUE '&CRDATA'.
    CONSTANTS mc_fc_expcrdesig TYPE ui_func VALUE '&CRDESIG'.
    CONSTANTS mc_fc_expcrtempl TYPE ui_func VALUE '&CRTEMPL'.
    CONSTANTS mc_fc_expmdb TYPE ui_func VALUE '&MDB'.
    CONSTANTS mc_fc_extend TYPE ui_func VALUE '&EXT'.
    CONSTANTS mc_fc_f4 TYPE ui_func VALUE '&F4'.
    CONSTANTS mc_fc_filter TYPE ui_func VALUE '&FILTER'.
    CONSTANTS mc_fc_find TYPE ui_func VALUE '&FIND'.
    CONSTANTS mc_fc_fix_columns TYPE ui_func VALUE '&CFI'.
    CONSTANTS mc_fc_graph TYPE ui_func VALUE '&GRAPH'.
    CONSTANTS mc_fc_help TYPE ui_func VALUE '&HELP'.
    CONSTANTS mc_fc_html TYPE ui_func VALUE '&HTML'.
    CONSTANTS mc_fc_info TYPE ui_func VALUE '&INFO'.
    CONSTANTS mc_fc_load_variant TYPE ui_func VALUE '&LOAD'.
    CONSTANTS mc_fc_loc_append_row TYPE ui_func VALUE '&LOCAL&APPEND'.
    CONSTANTS mc_fc_loc_copy TYPE ui_func VALUE '&LOCAL&COPY'.
    CONSTANTS mc_fc_loc_copy_row TYPE ui_func VALUE '&LOCAL&COPY_ROW'.
    CONSTANTS mc_fc_loc_cut TYPE ui_func VALUE '&LOCAL&CUT'.
    CONSTANTS mc_fc_loc_delete_row TYPE ui_func VALUE '&LOCAL&DELETE_ROW'.
    CONSTANTS mc_fc_loc_insert_row TYPE ui_func VALUE '&LOCAL&INSERT_ROW'.
    CONSTANTS mc_fc_loc_move_row TYPE ui_func VALUE '&LOCAL&MOVE_ROW'.
    CONSTANTS mc_fc_loc_paste TYPE ui_func VALUE '&LOCAL&PASTE'.
    CONSTANTS mc_fc_loc_paste_new_row TYPE ui_func VALUE '&LOCAL&PASTE_NEW_ROW'.
    CONSTANTS mc_fc_loc_undo TYPE ui_func VALUE '&LOCAL&UNDO'.
    CONSTANTS mc_fc_maintain_variant TYPE ui_func VALUE '&MAINTAIN'.
    CONSTANTS mc_fc_maximum TYPE ui_func VALUE '&MAXIMUM'.
    CONSTANTS mc_fc_minimum TYPE ui_func VALUE '&MINIMUM'.
    CONSTANTS mc_fc_pc_file TYPE ui_func VALUE '&PC'.
    CONSTANTS mc_fc_print TYPE ui_func VALUE '&PRINT'.
    CONSTANTS mc_fc_print_back TYPE ui_func VALUE '&PRINT_BACK'.
    CONSTANTS mc_fc_print_prev TYPE ui_func VALUE '&PRINT_BACK_PREVIEW'.
    CONSTANTS mc_fc_refresh TYPE ui_func VALUE '&REFRESH'.
    CONSTANTS mc_fc_reprep TYPE ui_func VALUE '&REPREP'.
    CONSTANTS mc_fc_save_variant TYPE ui_func VALUE '&SAVE'.
    CONSTANTS mc_fc_select_all TYPE ui_func VALUE '&ALL'.
    CONSTANTS mc_fc_send TYPE ui_func VALUE '&SEND'.
    CONSTANTS mc_fc_separator TYPE ui_func VALUE '&&SEP'.
    CONSTANTS mc_fc_sort TYPE ui_func VALUE '&SORT'.
    CONSTANTS mc_fc_sort_asc TYPE ui_func VALUE '&SORT_ASC'.
    CONSTANTS mc_fc_sort_dsc TYPE ui_func VALUE '&SORT_DSC'.
    CONSTANTS mc_fc_subtot TYPE ui_func VALUE '&SUBTOT'.
    CONSTANTS mc_fc_sum TYPE ui_func VALUE '&SUMC'.
    CONSTANTS mc_fc_to_office TYPE ui_func VALUE '&ML'.
    CONSTANTS mc_fc_to_rep_tree TYPE ui_func VALUE '&SERP'.
    CONSTANTS mc_fc_unfix_columns TYPE ui_func VALUE '&CDF'.
    CONSTANTS mc_fc_url_copy_to_clipboard TYPE ui_func VALUE '&URL_COPY_TO_CLIPBOARD'.
    CONSTANTS mc_fc_variant_admin TYPE ui_func VALUE '&VARI_ADMIN'.
    CONSTANTS mc_fc_view_crystal TYPE ui_func VALUE '&VCRYSTAL'.
    CONSTANTS mc_fc_view_excel TYPE ui_func VALUE '&VEXCEL'.
    CONSTANTS mc_fc_view_grid TYPE ui_func VALUE '&VGRID'.
    CONSTANTS mc_fc_view_lotus TYPE ui_func VALUE '&VLOTUS'.
    CONSTANTS mc_fc_views TYPE ui_func VALUE '&VIEW'.
    CONSTANTS mc_fc_word_processor TYPE ui_func VALUE '&AQW'.
    CONSTANTS mc_fc_call_xml_export TYPE ui_func VALUE '&XML'.
    CONSTANTS mc_fg_edit TYPE ui_func VALUE '&FG_EDIT'.

    CONSTANTS mc_style_disabled TYPE x LENGTH 4 VALUE '00100000'.
    CONSTANTS mc_style_enabled TYPE x LENGTH 4 VALUE '00080000'.
    CONSTANTS mc_style4_link_no TYPE x LENGTH 4 VALUE '00000008'.
    CONSTANTS mc_style_button TYPE x LENGTH 4 VALUE '20000000'.
    CONSTANTS mc_style_f4 TYPE x LENGTH 4 VALUE '02000000'.
    CONSTANTS mc_style_f4_no TYPE x LENGTH 4 VALUE '04000000'.
    CONSTANTS mc_style_hotspot TYPE x LENGTH 4 VALUE '00200000'.
    CONSTANTS mc_style_hotspot_no TYPE x LENGTH 4 VALUE '00400000'.
    CONSTANTS mc_style_no_delete_row TYPE x LENGTH 4 VALUE '10000000'.

    CONSTANTS mc_mb_paste TYPE ui_func VALUE '&MB_PASTE'.
    CONSTANTS mc_mb_sum TYPE ui_func VALUE '&MB_SUM'.
    CONSTANTS mc_mb_subtot TYPE ui_func VALUE '&MB_SUBTOT'.

    CONSTANTS mc_evt_enter TYPE i VALUE 19.
    CONSTANTS mc_evt_modified TYPE i VALUE 18.

    CONSTANTS mc_evt_delayed_move_curr_cell TYPE i VALUE 5.
    CONSTANTS mc_evt_delayed_change_select TYPE i VALUE 7.
    CONSTANTS mc_fc_auf TYPE ui_func VALUE '&AUF'.
    CONSTANTS mc_fc_find_more TYPE ui_func VALUE '&FIND_MORE'.
    CONSTANTS mc_fg_sort TYPE ui_func VALUE '&FG_SORT'.
    CONSTANTS mc_mb_export TYPE ui_func VALUE '&MB_EXPORT'.
    CONSTANTS mc_mb_filter TYPE ui_func VALUE '&MB_FILTER'.
    CONSTANTS mc_mb_variant TYPE ui_func VALUE '&MB_VARIANT'.
    CONSTANTS mc_mb_view TYPE ui_func VALUE '&MB_VIEW'.
    DATA m_display_protocol TYPE abap_bool VALUE abap_true.

  PROTECTED SECTION.
    METHODS drag REDEFINITION.
    METHODS drop_complete REDEFINITION.
    METHODS receive_frontend_values REDEFINITION.
    METHODS frontend_values_received REDEFINITION.
    METHODS dispatch_frontend_event REDEFINITION.
    METHODS is_application_event REDEFINITION.
    METHODS screen_functions REDEFINITION.
    METHODS screen_status REDEFINITION.
    DATA mt_outtab TYPE REF TO data.
    DATA mt_toolbar TYPE ttb_button.
* Set by a SALV output: functions in front of the standard ones, and the
* standard functions that are shown but cannot be used.
    DATA mt_toolbar_left TYPE ttb_button.
    DATA mt_disabled_functions TYPE ui_functions.
* The program and the name of the GUI status of a full-screen list.
    DATA mv_status_program TYPE string.
    DATA mv_status_name TYPE string.
    DATA mr_status TYPE REF TO data.
    DATA mv_list_output TYPE abap_bool.
* The cells of a SALV output with a type or a link of their own.
    TYPES: BEGIN OF ty_salv_cell,
             row       TYPE i,
             fieldname TYPE lvc_fname,
             cell_type TYPE i,
             handle    TYPE i,
           END OF ty_salv_cell.
    TYPES ty_salv_cells TYPE STANDARD TABLE OF ty_salv_cell WITH DEFAULT KEY.
    DATA mt_salv_cells TYPE ty_salv_cells.
    DATA mt_tooltips TYPE lvc_t_qinf.
    DATA mv_fit_columns TYPE abap_bool.
    DATA mt_f4 TYPE lvc_t_f4.
    DATA m_cl_variant TYPE REF TO cl_alv_variant.
    DATA mt_hyperlinks TYPE lvc_t_hype.
    DATA m_init_toolbar TYPE c LENGTH 1.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_html_cell,
             fieldname       TYPE lvc_fname,
             text            TYPE string,
* The value as the program holds it, for sorting, filters and totals.
             value           TYPE string,
             type_class      TYPE string,
             key             TYPE abap_bool,
             editable        TYPE abap_bool,
             checkbox        TYPE abap_bool,
             icon            TYPE abap_bool,
             symbol          TYPE abap_bool,
             exception_light TYPE abap_bool,
             emphasize       TYPE string,
             color_code      TYPE string,
             color_style     TYPE string,
             style_button    TYPE abap_bool,
             style_disabled  TYPE abap_bool,
             f4              TYPE abap_bool,
             dropdown        TYPE i,
             subtotal        TYPE abap_bool,
             hotspot         TYPE abap_bool,
             href            TYPE string,
             merged          TYPE abap_bool,
             tooltip         TYPE string,
             currency        TYPE string,
           END OF ty_html_cell.
    TYPES ty_html_cells TYPE STANDARD TABLE OF ty_html_cell WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_user_width,
             fieldname TYPE lvc_fname,
             pixels    TYPE i,
             outputlen TYPE i,
           END OF ty_user_width.
    TYPES ty_user_widths TYPE STANDARD TABLE OF ty_user_width WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_html_row,
             index       TYPE i,
             color_code  TYPE string,
             color_style TYPE string,
             cells       TYPE ty_html_cells,
           END OF ty_html_row.
    TYPES ty_html_rows TYPE STANDARD TABLE OF ty_html_row WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_group,
             path      TYPE string,
             text      TYPE string,
             collapsed TYPE abap_bool,
             rows      TYPE ty_html_rows,
           END OF ty_group.
    TYPES ty_groups TYPE STANDARD TABLE OF ty_group WITH DEFAULT KEY.
    DATA mt_fieldcatalog TYPE lvc_t_fcat.
    DATA mt_special_groups TYPE lvc_t_sgrp.
    DATA mt_html_rows TYPE ty_html_rows.
    DATA mt_source_rows TYPE ty_html_rows.
    DATA mt_selected_rows TYPE lvc_t_row.
    DATA mt_selected_cells TYPE lvc_t_cell.
    DATA mt_selected_columns TYPE lvc_t_col.
    DATA mt_filtered_entries TYPE lvc_t_fidx.
    DATA mv_menu_html TYPE string.
* The column up to which the user froze the grid; an unfrozen grid scrolls
* its key columns as well.
    DATA mv_frozen_column TYPE lvc_fname.
    DATA mv_unfrozen TYPE abap_bool.
    DATA mv_menu_button TYPE ui_func.
    DATA mv_fullscreen TYPE abap_bool.
    DATA mt_menu_fcodes TYPE ui_functions.
* The functions of that status that are the program's own.
    DATA mt_status_fcodes TYPE ui_functions.
    DATA mt_sort TYPE lvc_t_sort.
    DATA mt_filter TYPE lvc_t_filt.
    DATA mt_delta_cells TYPE lvc_t_modi.
    DATA mt_drop_down TYPE lvc_t_drop.
    DATA mt_drop_down_alias TYPE lvc_t_dral.
    DATA mv_cell_moved TYPE abap_bool.
    DATA mv_rows_changed TYPE abap_bool.

    METHODS event_attributes
      RETURNING
        VALUE(result) TYPE string.

    DATA mt_registered_events TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA mv_appl_events TYPE abap_bool.
* Cells the user changed in the browser that are not in the output table yet.
    DATA mt_frontend_cells TYPE lvc_t_modi.
* The last check of changed cells: what it logged marks the cells, and shows in
* a window, or in the container for the log.
    DATA mt_protocol TYPE lvc_t_msg1.
    DATA mo_protocol TYPE REF TO cl_alv_changed_data_protocol.
    DATA mo_log_parent TYPE REF TO cl_gui_container.
* The widths the user gave to columns with the mouse. They hold as long as the
* output length that was made of them.
    DATA mt_user_widths TYPE ty_user_widths.
* The styles a data_changed handler gave to cells.
    DATA mt_changed_styles TYPE lvc_t_modi.
* Application functions a friend (cl_salv_table) supplies; the toolbar event
* adds to them.
    DATA mt_toolbar_base TYPE ttb_button.
    DATA ms_layout TYPE lvc_s_layo.
    DATA ms_print TYPE lvc_s_prnt.
    DATA ms_variant TYPE disvariant.
    DATA mv_variant_save TYPE c LENGTH 1.
    DATA mv_variant_default TYPE abap_bool.
    DATA ms_current_row TYPE lvc_s_row.
    DATA ms_current_col TYPE lvc_s_col.
    DATA ms_current_row_no TYPE lvc_s_roid.
    DATA mv_current_row_index TYPE i.
    DATA mv_current_col_index TYPE i.
    DATA mv_current_value TYPE string.
    DATA mv_select_text TYPE abap_bool.
    DATA mv_3d_border TYPE i.
* The groups the user opened or closed against the sort criterion's setting.
    DATA mt_toggled_groups TYPE string_table.
    DATA mv_row_inputs TYPE string.
    DATA ms_row_above TYPE ty_html_row.
    DATA ms_scroll_row TYPE lvc_s_row.
    DATA ms_scroll_col TYPE lvc_s_col.
    DATA ms_scroll_row_no TYPE lvc_s_roid.
* A grid takes input in its editable columns until the program locks it.
    DATA mv_ready_for_input TYPE i VALUE 1.
* A SALV table without a selection mode marks nothing.
    DATA mv_no_selection TYPE abap_bool.
    DATA mt_leading_spaces TYPE STANDARD TABLE OF lvc_fname WITH DEFAULT KEY.
    DATA mv_gridtitle TYPE lvc_title.
    DATA mt_toolbar_excluding TYPE ui_functions.

    METHODS render_model
      RETURNING
        VALUE(result) TYPE string.

    METHODS is_function_offered
      IMPORTING
        iv_function   TYPE ui_func
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS standard_menu
      IMPORTING
        iv_function   TYPE ui_func
      RETURNING
        VALUE(result) TYPE ttb_button.

    METHODS context_functions
      IMPORTING
        iv_fieldname  TYPE lvc_fname
      RETURNING
        VALUE(result) TYPE ttb_button.

    METHODS open_context_menu
      IMPORTING
        iv_row       TYPE i
        iv_fieldname TYPE lvc_fname.

    METHODS close_menu.

    METHODS open_menu
      IMPORTING
        io_menu     TYPE REF TO cl_ctmenu
        it_standard TYPE ttb_button.

    METHODS add_standard_functions
      IMPORTING
        io_menu     TYPE REF TO cl_ctmenu
        it_standard TYPE ttb_button.

    METHODS arrange_columns
      IMPORTING
        iv_fcode TYPE ui_func
        iv_field TYPE lvc_fname.

    METHODS last_frozen_column
      RETURNING
        VALUE(result) TYPE lvc_fname.

    METHODS text_to_copy
      RETURNING
        VALUE(result) TYPE string.

    METHODS is_function_disabled
      IMPORTING
        iv_function   TYPE ui_func
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS add_screen_function
      IMPORTING
        iv_function  TYPE ui_func
        iv_place     TYPE string
        iv_text      TYPE string
        iv_key       TYPE string OPTIONAL
      CHANGING
        ct_functions TYPE ty_screen_functions.
    METHODS is_popup
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS fullscreen_buttons
      RETURNING
        VALUE(result) TYPE ttb_button.
    METHODS standard_buttons
      RETURNING
        VALUE(result) TYPE ttb_button.

    METHODS shown_fields
      RETURNING
        VALUE(result) TYPE lvc_t_fcat.

    METHODS merge_cells
      CHANGING
        cs_row TYPE ty_html_row.

    METHODS hyperlink
      IMPORTING
        iv_handle     TYPE i
      RETURNING
        VALUE(result) TYPE string.

    METHODS row_link
      IMPORTING
        is_fieldcat TYPE lvc_s_fcat
        is_row      TYPE any
      CHANGING
        cs_cell     TYPE ty_html_cell.

    METHODS cell_tooltip
      IMPORTING
        is_cell       TYPE ty_html_cell
      RETURNING
        VALUE(result) TYPE string.

    METHODS apply_salv_cells
      CHANGING
        cs_row TYPE ty_html_row.

    METHODS table_class
      RETURNING
        VALUE(result) TYPE string.

* The rows of one level of subtotals, group by group, each with its subtotal
* below or, if the layout says so, above them.
    METHODS render_groups
      IMPORTING
        it_rows       TYPE ty_html_rows
        iv_level      TYPE i
        iv_path       TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_row
      IMPORTING
        is_row        TYPE ty_html_row
      RETURNING
        VALUE(result) TYPE string.

* The sort criteria with subtotals, outermost first.
    METHODS subtotal_levels
      RETURNING
        VALUE(result) TYPE lvc_t_sort.

    METHODS split_groups
      IMPORTING
        it_rows       TYPE ty_html_rows
        is_level      TYPE lvc_s_sort
        iv_path       TYPE string
      RETURNING
        VALUE(result) TYPE ty_groups.

    METHODS collect_groups
      IMPORTING
        it_groups     TYPE ty_groups
        iv_level      TYPE i
      RETURNING
        VALUE(result) TYPE REF TO data.

* The total of a column; with a unit only of the rows in that unit.
    METHODS aggregate
      IMPORTING
        it_rows     TYPE ty_html_rows
        is_fieldcat TYPE lvc_s_fcat
        iv_unit     TYPE string OPTIONAL
      EXPORTING
        ev_total    TYPE decfloat34
        ev_sample   TYPE string.

* The currencies or units of the rows; a total has a line for each.
    METHODS units
      IMPORTING
        it_rows       TYPE ty_html_rows
        iv_field      TYPE lvc_fname
      RETURNING
        VALUE(result) TYPE string_table.

    CLASS-METHODS unit_field
      IMPORTING
        is_fieldcat   TYPE lvc_s_fcat
      RETURNING
        VALUE(result) TYPE lvc_fname.

* The program may change the text of a subtotal.
    METHODS subtotal_text_of
      IMPORTING
        is_group      TYPE ty_group
        is_level      TYPE lvc_s_sort
        iv_level      TYPE i
      RETURNING
        VALUE(result) TYPE string.

* The levels to choose from: the rows, or the subtotals from the innermost out.
    METHODS render_drilldown
      RETURNING
        VALUE(result) TYPE string.

    METHODS drill_down
      IMPORTING
        iv_level TYPE i.

    METHODS toggle_group
      IMPORTING
        iv_path TYPE string.

* The arrow of a sorted column and the sign of a totalled one.
    METHODS heading_marks
      IMPORTING
        is_fieldcat   TYPE lvc_s_fcat
      RETURNING
        VALUE(result) TYPE string.

    METHODS redraw.

    METHODS write_cell
      IMPORTING
        is_cell TYPE lvc_s_modi.

* The function codes of the ALV status that leave the list.
    CONSTANTS c_leave_back TYPE ui_func VALUE '&F03'.
    CONSTANTS c_leave_exit TYPE ui_func VALUE '&F15'.
    CONSTANTS c_leave_cancel TYPE ui_func VALUE '&F12'.
    METHODS own_status
      RETURNING
        VALUE(result) TYPE zif_gg_session_types_v1=>ty_gui_status.
    METHODS has_own_status
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS is_program_function
      IMPORTING
        iv_function   TYPE csequence
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS is_foreign_function
      IMPORTING
        iv_ucomm      TYPE csequence
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS is_browser_function
      IMPORTING
        iv_function   TYPE ui_func
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS leave_function
      IMPORTING
        iv_ucomm      TYPE csequence
      RETURNING
        VALUE(result) TYPE sy-ucomm.
    METHODS with_leave_functions
      IMPORTING
        is_status     TYPE zif_gg_session_types_v1=>ty_gui_status
      RETURNING
        VALUE(result) TYPE zif_gg_session_types_v1=>ty_gui_status.
* The grid's code for a function code of the classic list.
    CLASS-METHODS list_function
      IMPORTING
        iv_ucomm      TYPE sy-ucomm
      RETURNING
        VALUE(result) TYPE sy-ucomm.

    METHODS has_totals
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS is_editable
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS render_menu_button
      IMPORTING
        is_button     TYPE stb_button
        iv_class      TYPE string
        iv_label      TYPE string
        iv_content    TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS mark_browser_functions
      IMPORTING
        iv_html       TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS heading
      IMPORTING
        is_fieldcat   TYPE lvc_s_fcat
      RETURNING
        VALUE(result) TYPE string.

    METHODS can_aggregate
      IMPORTING
        is_fieldcat   TYPE lvc_s_fcat
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS aggregate_columns
      IMPORTING
        iv_fcode TYPE sy-ucomm
        iv_field TYPE lvc_fname.

    METHODS set_current
      IMPORTING
        iv_row       TYPE i
        iv_fieldname TYPE lvc_fname.

    METHODS dropdown_entries
      IMPORTING
        iv_handle     TYPE i
      RETURNING
        VALUE(result) TYPE tihttpnvp.

    METHODS dropdown_handle
      IMPORTING
        is_fieldcat   TYPE lvc_s_fcat
        is_row        TYPE any
      RETURNING
        VALUE(result) TYPE i.

    METHODS alias_text
      IMPORTING
        is_cell       TYPE ty_html_cell
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_dropdown
      IMPORTING
        iv_name       TYPE string
        iv_row_index  TYPE i
        is_cell       TYPE ty_html_cell
      RETURNING
        VALUE(result) TYPE string.

    METHODS validate_input
      IMPORTING
        io_protocol TYPE REF TO cl_alv_changed_data_protocol.

    METHODS insert_rows
      IMPORTING
        iv_copy TYPE abap_bool.

    METHODS render_information
      RETURNING
        VALUE(result) TYPE string.

    METHODS information_row
      IMPORTING
        iv_label      TYPE string
        iv_value      TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_details
      RETURNING
        VALUE(result) TYPE string.

    METHODS menu_as_buttons
      IMPORTING
        is_button     TYPE stb_button
        it_menu       TYPE ttb_button
      RETURNING
        VALUE(result) TYPE ttb_button.

    METHODS render_application_buttons
      IMPORTING
        it_buttons    TYPE ttb_button
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_toolbar
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_cell
      IMPORTING
        is_row        TYPE ty_html_row
        is_cell       TYPE ty_html_cell
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_cell_content
      IMPORTING
        iv_row_index  TYPE i
        is_cell       TYPE ty_html_cell
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_aggregate_row
      IMPORTING
        it_rows       TYPE ty_html_rows
        is_level      TYPE lvc_s_sort OPTIONAL
        is_group      TYPE ty_group OPTIONAL
        iv_level      TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE string.

    "! Turns one output field of one row into the cell the renderer reads. The
    "! field catalogue decides how the value is formatted and which of the cell
    "! flags are set; IV_VALUE is the raw value as it was read from the row.
    METHODS type_class
      IMPORTING
        is_fieldcat   TYPE lvc_s_fcat
      RETURNING
        VALUE(result) TYPE string.

* The catalog entry as it holds for one row: the currency, the decimals and
* the rounding can come from other fields of the row.
    METHODS row_fieldcat
      IMPORTING
        is_fieldcat   TYPE lvc_s_fcat
        is_row        TYPE any
      RETURNING
        VALUE(result) TYPE lvc_s_fcat.

    METHODS build_cell
      IMPORTING
        is_fieldcat   TYPE lvc_s_fcat
        iv_value      TYPE string
      RETURNING
        VALUE(result) TYPE ty_html_cell.

    METHODS apply_row_display
      IMPORTING
        is_source_row TYPE any
      CHANGING
        cs_row        TYPE ty_html_row.

    METHODS apply_row_colors
      IMPORTING
        is_source_row TYPE any
      CHANGING
        cs_row        TYPE ty_html_row.

    METHODS apply_cell_color
      IMPORTING
        is_color_row TYPE any
      CHANGING
        ct_cells     TYPE ty_html_cells.

    METHODS apply_row_styles
      IMPORTING
        is_source_row TYPE any
      CHANGING
        cs_row        TYPE ty_html_row.

* The columns the user moved, and those with a new width.
    METHODS receive_columns
      IMPORTING
        it_values     TYPE ty_frontend_values
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS move_columns
      IMPORTING
        iv_order TYPE string.

    METHODS user_width
      IMPORTING
        iv_fieldname  TYPE lvc_fname
      RETURNING
        VALUE(result) TYPE i.

    CLASS-METHODS has_style
      IMPORTING
        iv_style      TYPE x
        iv_part       TYPE x
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS move_value
      IMPORTING
        iv_value     TYPE string
        iv_fieldname TYPE lvc_fname
      CHANGING
        cs_row       TYPE any.

    METHODS read_value
      IMPORTING
        iv_row       TYPE i
        iv_fieldname TYPE lvc_fname
      CHANGING
        cv_value     TYPE any.

    METHODS apply_cell_style
      IMPORTING
        is_style_row TYPE any
      CHANGING
        ct_cells     TYPE ty_html_cells.

    METHODS lvc_color_style
      IMPORTING
        iv_color      TYPE i
        iv_intensity  TYPE i
        iv_inverse    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    METHODS color_code_style
      IMPORTING
        iv_code       TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS alv_icon_html
      IMPORTING
        iv_code       TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS alv_light_html
      IMPORTING
        iv_value      TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS alv_led_html
      IMPORTING
        iv_value      TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS alv_symbol_html
      IMPORTING
        iv_value      TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS apply_criteria.
    METHODS build_rows.
    METHODS build_toolbar
      IMPORTING
        iv_interactive TYPE abap_bool.
    METHODS execute_standard_function
      IMPORTING
        iv_fcode TYPE sy-ucomm.
    METHODS submit_attributes
      IMPORTING
        iv_event      TYPE string
        iv_param1     TYPE string OPTIONAL
        iv_param2     TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.
    METHODS function_attributes
      IMPORTING
        iv_function   TYPE string
      RETURNING
        VALUE(result) TYPE string.
    METHODS cell_name
      IMPORTING
        iv_row_index  TYPE i
        iv_fieldname  TYPE lvc_fname
      RETURNING
        VALUE(result) TYPE string.
* The layout functions: Change layout (&COL0), Choose layout (&LOAD) and Save
* layout (&SAVE) open a dialog of the grid; its buttons post LAYOUT events.
    DATA mv_layout_dialog TYPE string.
* What a SALV list shows above and below the grid.
    DATA mv_top_html TYPE string.
    DATA mv_end_html TYPE string.
    DATA mo_layout_dialog TYPE REF TO cl_alv_layout_dialog.
    DATA mo_search_dialog TYPE REF TO cl_alv_search_dialog.
* The page scrolls to the cell a search has found.
    DATA mv_reveal TYPE abap_bool.
    METHODS search_dialog
      RETURNING
        VALUE(result) TYPE REF TO cl_alv_search_dialog.
    METHODS search_cells
      RETURNING
        VALUE(result) TYPE cl_alv_search_dialog=>ty_cells.
    METHODS show_hit
      IMPORTING
        is_hit TYPE cl_alv_search_dialog=>ty_cell.
    METHODS sort_by
      IMPORTING
        it_sort TYPE lvc_t_sort.
    DATA mt_layout_input TYPE ty_frontend_values.

    METHODS layout_dialog
      RETURNING
        VALUE(result) TYPE REF TO cl_alv_layout_dialog.

    METHODS render_layout_dialog
      RETURNING
        VALUE(result) TYPE string.

    METHODS layout_action
      IMPORTING
        iv_action TYPE string
        iv_name   TYPE string OPTIONAL.

    METHODS start_layout_dialog.

    METHODS is_layout_function
      IMPORTING
        iv_function   TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS change_layout
      IMPORTING
        iv_action TYPE string
        iv_name   TYPE string.

    METHODS apply_layout
      IMPORTING
        is_layout TYPE zcl_gg_alv_layouts=>ty_layout.

    METHODS layout_input
      IMPORTING
        iv_name         TYPE string
      RETURNING
        VALUE(rv_value) TYPE string.

    METHODS row_matches
      IMPORTING
        is_row        TYPE ty_html_row
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS row_marks
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS row_click
      RETURNING
        VALUE(result) TYPE string.

    METHODS filter_matches
      IMPORTING
        is_row        TYPE ty_html_row
        is_filter     TYPE lvc_s_filt
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS row_before
      IMPORTING
        is_left       TYPE ty_html_row
        is_right      TYPE ty_html_row
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.

CLASS cl_gui_alv_grid IMPLEMENTATION.
  METHOD drag.
    RAISE EVENT ondrag EXPORTING e_row         = VALUE lvc_s_row( index = CONV i( key ) )
      es_row_no                                = VALUE lvc_s_roid( row_id = key )
                                 e_dragdropobj = object.
  ENDMETHOD.

  METHOD drop_complete.
    RAISE EVENT ondropcomplete EXPORTING e_row         = VALUE lvc_s_row( index = CONV i( key ) )
      es_row_no                                        = VALUE lvc_s_roid( row_id = key )
                                         e_dragdropobj = object.
  ENDMETHOD.

  METHOD set_fullscreen_frame.
    mv_top_html = iv_top_html.
    mv_end_html = iv_end_html.
  ENDMETHOD.

  METHOD set_fullscreen_status.
    mr_status = ir_status.
  ENDMETHOD.

  METHOD own_status.
    FIELD-SYMBOLS <ls_status> TYPE any.

    IF mv_fullscreen = abap_false.
      RETURN.
    ENDIF.
    IF mr_status IS BOUND.
      ASSIGN mr_status->* TO <ls_status>.
      result = <ls_status>.
    ELSEIF mv_status_name IS NOT INITIAL.
      result = zcl_gg_gui_runtime=>find_status( iv_program = mv_status_program
                                                iv_status  = mv_status_name ).
    ENDIF.
  ENDMETHOD.

  METHOD enable_fullscreen_events.
    mv_fullscreen = abap_true.
    IF control_id IS INITIAL.
      zcl_gg_gui_runtime=>initialize(
        control = me
        kind    = 'SALV_FULLSCREEN' ).
    ENDIF.
  ENDMETHOD.

  METHOD set_selected_cells_id.
* The same selection as set_selected_cells, with the number of the column.
    CLEAR mt_selected_cells.
    LOOP AT it_cells INTO DATA(ls_cell).
      READ TABLE mt_fieldcatalog INTO DATA(ls_fieldcat) INDEX ls_cell-col_id.
      IF sy-subrc = 0.
        APPEND VALUE #( row_id = VALUE #( index = ls_cell-row_id )
                        col_id = VALUE #( fieldname = ls_fieldcat-fieldname ) ) TO mt_selected_cells.
      ENDIF.
    ENDLOOP.
    redraw( ).
  ENDMETHOD.

  METHOD get_selected_cells_id.
    CLEAR et_cells.
    LOOP AT mt_selected_cells INTO DATA(ls_cell).
      APPEND VALUE #( row_id = ls_cell-row_id-index
                      col_id = line_index( mt_fieldcatalog[ fieldname = ls_cell-col_id-fieldname ] ) ) TO et_cells.
    ENDLOOP.
  ENDMETHOD.

  METHOD save_variant.
* Without the dialog the grid saves its current state under the name of the
* current layout; the dialog asks for the name.
    e_exit = abap_false.
    IF i_dialog = abap_true.
      mv_layout_dialog = mc_fc_save_variant.
      start_layout_dialog( ).
    ELSEIF ms_variant-variant IS NOT INITIAL.
      DATA(ls_saved) = zcl_gg_alv_layouts=>layout_of( it_fieldcat = mt_fieldcatalog
                                                      it_sort     = mt_sort
                                                      it_filter   = mt_filter
                                                      is_layout   = ms_layout ).
      ls_saved-variant = ms_variant-variant.
      ls_saved-text = ms_variant-text.
      ls_saved-report = ms_variant-report.
      ls_saved-handle = ms_variant-handle.
      IF ls_saved-variant(1) <> '/'.
        ls_saved-username = sy-uname.
      ENDIF.
      zcl_gg_alv_layouts=>save_layout( ls_saved ).
    ELSE.
      e_exit = abap_true.
    ENDIF.
    redraw( ).
  ENDMETHOD.

  METHOD set_variant.
    ms_variant = is_variant.
    IF i_save IS SUPPLIED.
      mv_variant_save = i_save.
    ENDIF.
    redraw( ).
  ENDMETHOD.

  METHOD cell_display.
* The value as a cell of the column shows it.
    IF cs_fieldcat-inttype IS INITIAL.
      DESCRIBE FIELD i_int_value TYPE cs_fieldcat-inttype.
    ENDIF.
    e_ext_value = cl_gui_control=>format_field_value( iv_value    = |{ i_int_value }|
                                                      is_fieldcat = cs_fieldcat ).
  ENDMETHOD.

  METHOD set_user_command.
    raise_event(
      i_ucomm        = i_ucomm
      i_user_command = abap_true ).
  ENDMETHOD.

  METHOD set_delta_cells.
* Changes single cells: as input of the user the program still has to check,
* in the grid alone until the next refresh, or in the output table as well.
    LOOP AT it_delta_cells INTO DATA(ls_cell).
      IF i_modified = abap_true.
        DELETE mt_frontend_cells WHERE row_id = ls_cell-row_id AND fieldname = ls_cell-fieldname.
        ls_cell-tabix = ls_cell-row_id.
        APPEND ls_cell TO mt_frontend_cells.
        CONTINUE.
      ENDIF.
      DELETE mt_delta_cells WHERE row_id = ls_cell-row_id AND fieldname = ls_cell-fieldname.
      IF i_frontend_only = abap_true.
        APPEND ls_cell TO mt_delta_cells.
      ELSE.
        write_cell( ls_cell ).
      ENDIF.
    ENDLOOP.
    redraw( ).
  ENDMETHOD.

  METHOD raise_event.
    IF i_user_command = abap_true.
      RAISE EVENT before_user_command EXPORTING e_ucomm = i_ucomm.
      RAISE EVENT user_command EXPORTING e_ucomm = i_ucomm.
      RAISE EVENT after_user_command
        EXPORTING
          e_ucomm         = i_ucomm
          e_not_processed = i_not_processed.
    ENDIF.
  ENDMETHOD.

  METHOD set_3d_border.
    mv_3d_border = border.
    redraw( ).
  ENDMETHOD.

  METHOD set_selected_cells.
    mt_selected_cells = it_cells.
    redraw( ).
  ENDMETHOD.

  METHOD get_selected_columns.
    et_index_columns = mt_selected_columns.
  ENDMETHOD.

  METHOD select_text_in_curr_cell.
* The browser marks the content of the cell when the page opens.
    mv_select_text = abap_true.
    redraw( ).
  ENDMETHOD.

  METHOD set_selected_columns.
    IF is_keep_other_selections = abap_false.
      CLEAR: mt_selected_rows, mt_selected_cells.
    ENDIF.
    mt_selected_columns = it_col_table.
    redraw( ).
  ENDMETHOD.

  METHOD set_sort_criteria.
    mt_sort = it_sort.
    SORT mt_sort BY spos.
    CLEAR mt_toggled_groups.
    apply_criteria( ).
    redraw( ).
  ENDMETHOD.

  METHOD get_filtered_entries.
    et_filtered_entries = mt_filtered_entries.
  ENDMETHOD.

  METHOD set_filter_criteria.
    mt_filter = it_filter.
    apply_criteria( ).
    redraw( ).
  ENDMETHOD.

  METHOD set_function_code.
* Runs a function of the grid from the program's own status. The codes of the
* classic list are translated; a code the grid does not know stays with the
* program.
    DATA(lv_ucomm) = COND sy-ucomm( WHEN has_lvc_format = abap_true THEN c_ucomm ELSE list_function( c_ucomm ) ).
    IF lv_ucomm IS INITIAL.
      RAISE EVENT before_user_command EXPORTING e_ucomm = c_ucomm.
      RETURN.
    ENDIF.
    CLEAR c_ucomm.
    execute_standard_function( lv_ucomm ).
  ENDMETHOD.

  METHOD is_ready_for_input.
    ready_for_input = mv_ready_for_input.
  ENDMETHOD.

  METHOD register_delayed_event.
    IF NOT line_exists( mt_registered_events[ table_line = i_event_id ] ).
      APPEND i_event_id TO mt_registered_events.
    ENDIF.
  ENDMETHOD.

  METHOD get_selected_cells.
    et_cell = mt_selected_cells.
  ENDMETHOD.

  METHOD get_filter_criteria.
    et_filter = mt_filter.
  ENDMETHOD.

  METHOD set_drop_down_table.
    mt_drop_down = it_drop_down.
    mt_drop_down_alias = it_drop_down_alias.
    redraw( ).
    cl_gui_control=>set_payload(
      control = me
      payload = |ALV dropdown entries={ lines( mt_drop_down ) + lines( mt_drop_down_alias ) }| ).
  ENDMETHOD.

  METHOD get_variant.
    es_variant = ms_variant.
    e_save = mv_variant_save.
  ENDMETHOD.

  METHOD get_sort_criteria.
    et_sort = mt_sort.
  ENDMETHOD.

  METHOD get_frontend_print.
    es_print = ms_print.
  ENDMETHOD.

  METHOD list_processing_events.
    CASE to_upper( i_event_name ).
      WHEN 'TOP_OF_PAGE'.
        RAISE EVENT top_of_page
          EXPORTING
            e_dyndoc_id = i_dyndoc_id
            table_index = i_table_index.
      WHEN 'END_OF_LIST'.
        RAISE EVENT end_of_list
          EXPORTING
            e_dyndoc_id = i_dyndoc_id.
      WHEN 'PRINT_TOP_OF_LIST'.
        RAISE EVENT print_top_of_list.
      WHEN 'PRINT_END_OF_LIST'.
        RAISE EVENT print_end_of_list.
      WHEN 'PRINT_TOP_OF_PAGE'.
        RAISE EVENT print_top_of_page
          EXPORTING
            table_index = i_table_index.
      WHEN 'PRINT_END_OF_PAGE'.
        RAISE EVENT print_end_of_page.
    ENDCASE.
  ENDMETHOD.

  METHOD register_f4_for_fields.
    mt_f4 = it_f4.
  ENDMETHOD.

  METHOD get_subtotals.
* One table per level, highest sort level first, with a line per group; the
* grand total is table 0. The group levels tell which rows a line sums up.
    DATA lt_collected TYPE STANDARD TABLE OF REF TO data WITH DEFAULT KEY.
    DATA lt_groups TYPE ty_groups.
    DATA lv_level TYPE i.
    DATA lv_from TYPE i.

    CLEAR: ep_collect00, ep_collect01, ep_collect02, ep_collect03,
      ep_collect04, ep_collect05, ep_collect06, ep_collect07,
      ep_collect08, ep_collect09, et_grouplevels.
    IF mt_outtab IS NOT BOUND OR has_totals( ) = abap_false.
      RETURN.
    ENDIF.
    lt_groups = VALUE #( ( rows = mt_html_rows ) ).
    ep_collect00 = collect_groups( it_groups = lt_groups
                                   iv_level  = 0 ).
    LOOP AT subtotal_levels( ) INTO DATA(ls_level).
      lv_level = sy-tabix.
      DATA(lt_outer) = lt_groups.
      CLEAR lt_groups.
      LOOP AT lt_outer INTO DATA(ls_outer).
        APPEND LINES OF split_groups( it_rows  = ls_outer-rows
                                      is_level = ls_level
                                      iv_path  = ls_outer-path ) TO lt_groups.
      ENDLOOP.
      APPEND collect_groups( it_groups = lt_groups
                             iv_level  = lv_level ) TO lt_collected.
      lv_from = 1.
      LOOP AT lt_groups INTO DATA(ls_group).
        APPEND VALUE #( index_from = lv_from
                        index_to   = lv_from + lines( ls_group-rows ) - 1
                        level      = lv_level
                        counter    = lines( ls_group-rows )
                        subtot     = abap_true
                        compress   = ls_group-collapsed
                        compressed = ls_group-collapsed
                        collect    = lv_level
                        cindx_from = sy-tabix
                        cindx_to   = sy-tabix ) TO et_grouplevels.
        lv_from = lv_from + lines( ls_group-rows ).
      ENDLOOP.
    ENDLOOP.
    ep_collect01 = VALUE #( lt_collected[ 1 ] OPTIONAL ).
    ep_collect02 = VALUE #( lt_collected[ 2 ] OPTIONAL ).
    ep_collect03 = VALUE #( lt_collected[ 3 ] OPTIONAL ).
    ep_collect04 = VALUE #( lt_collected[ 4 ] OPTIONAL ).
    ep_collect05 = VALUE #( lt_collected[ 5 ] OPTIONAL ).
    ep_collect06 = VALUE #( lt_collected[ 6 ] OPTIONAL ).
    ep_collect07 = VALUE #( lt_collected[ 7 ] OPTIONAL ).
    ep_collect08 = VALUE #( lt_collected[ 8 ] OPTIONAL ).
    ep_collect09 = VALUE #( lt_collected[ 9 ] OPTIONAL ).
  ENDMETHOD.

  METHOD set_frontend_fieldcatalog.
* The columns stand in the order of their positions; without positions they
* keep the order of the catalog.
    mt_fieldcatalog = it_fieldcatalog.
    SORT mt_fieldcatalog STABLE BY col_pos.
    redraw( ).
  ENDMETHOD.

  METHOD set_scroll_info_via_id.
    IF is_row_info IS SUPPLIED.
      ms_scroll_row = is_row_info.
    ENDIF.
    ms_scroll_col = is_col_info.
    IF is_row_no IS SUPPLIED.
      ms_scroll_row_no = is_row_no.
    ENDIF.
    redraw( ).
  ENDMETHOD.

  METHOD register_edit_event.
    IF NOT line_exists( mt_registered_events[ table_line = i_event_id ] ).
      APPEND i_event_id TO mt_registered_events.
    ENDIF.
  ENDMETHOD.

  METHOD get_scroll_info_via_id.
    es_row_no = ms_scroll_row_no.
    es_row_info = ms_scroll_row.
    es_col_info = ms_scroll_col.
  ENDMETHOD.

  METHOD set_current_cell_via_id.
    IF is_row_id IS SUPPLIED.
      ms_current_row = is_row_id.
    ENDIF.
    IF is_column_id IS SUPPLIED.
      ms_current_col = is_column_id.
    ENDIF.
    IF is_row_no IS SUPPLIED.
      ms_current_row_no = is_row_no.
    ENDIF.
    redraw( ).
  ENDMETHOD.

  METHOD get_current_cell.
    e_row = mv_current_row_index.
    e_value = mv_current_value.
    e_col = mv_current_col_index.
    es_row_id = ms_current_row.
    es_col_id = ms_current_col.
    es_row_no = ms_current_row_no.
    e_row = ms_current_row-index.
    CLEAR: e_col, e_value.
    LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat) WHERE tech IS INITIAL AND no_out IS INITIAL.
      e_col = e_col + 1.
      IF ls_fieldcat-fieldname = ms_current_col-fieldname.
        DATA(lv_found) = abap_true.
        EXIT.
      ENDIF.
    ENDLOOP.
    IF lv_found = abap_false.
      CLEAR e_col.
      RETURN.
    ENDIF.
    READ TABLE mt_source_rows INTO DATA(ls_row) WITH KEY index = ms_current_row-index.
    READ TABLE ls_row-cells INTO DATA(ls_cell) WITH KEY fieldname = ms_current_col-fieldname.
    IF sy-subrc = 0.
      e_value = ls_cell-text.
    ENDIF.
  ENDMETHOD.

  METHOD get_frontend_fieldcatalog.
    et_fieldcatalog = mt_fieldcatalog.
  ENDMETHOD.

  METHOD get_frontend_layout.
    es_layout = ms_layout.
  ENDMETHOD.

  METHOD check_changed_data.
    DATA lo_protocol TYPE REF TO cl_alv_changed_data_protocol.

* The cells the user changed reach the program through data_changed. When a
* handler logs an error the output table keeps its values and the grid shows
* the log; otherwise the changed cells are written to the output table.
    e_valid = abap_true.
    IF mt_frontend_cells IS INITIAL.
      RETURN.
    ENDIF.
    lo_protocol = NEW #( i_calling_alv = me ).
    lo_protocol->mt_mod_cells = mt_frontend_cells.
    IF mt_outtab IS BOUND.
      lo_protocol->add_mod_rows( mt_outtab ).
    ENDIF.
    validate_input( lo_protocol ).
    RAISE EVENT data_changed
      EXPORTING
        er_data_changed = lo_protocol.
    mt_protocol = lo_protocol->mt_protocol.
    IF mo_protocol IS BOUND.
      mo_protocol->close_log( ).
    ENDIF.
    mo_protocol = lo_protocol.
    IF mt_protocol IS NOT INITIAL AND m_display_protocol = abap_true.
      lo_protocol->display_protocol( mo_log_parent ).
    ENDIF.
    IF lo_protocol->has_errors( ) = abap_true.
      e_valid = abap_false.
      redraw( ).
      RETURN.
    ENDIF.
    LOOP AT lo_protocol->mt_mod_cells INTO DATA(ls_cell).
      write_cell( ls_cell ).
      IF ls_cell-style IS NOT INITIAL.
        DELETE mt_changed_styles WHERE row_id = ls_cell-row_id AND fieldname = ls_cell-fieldname.
        APPEND ls_cell TO mt_changed_styles.
      ENDIF.
    ENDLOOP.
    CLEAR mt_frontend_cells.
    RAISE EVENT data_changed_finished
      EXPORTING
        e_modified    = abap_true
        et_good_cells = lo_protocol->mt_good_cells.
    IF c_refresh = abap_true.
      redraw( ).
    ENDIF.
  ENDMETHOD.

  METHOD set_gridtitle.
    mv_gridtitle = i_gridtitle.
    redraw( ).
  ENDMETHOD.

  METHOD constructor.
    super->constructor( ).
    mv_toolbar_visible = abap_true.
    mv_appl_events = xsdbool( i_appl_events = abap_true ).
    mo_log_parent = i_applogparent.
* Without a parent the grid is not a control on any screen; cl_salv_table
* uses such a grid to render fullscreen output.
    IF i_parent IS NOT BOUND.
      RETURN.
    ENDIF.
    zcl_gg_gui_runtime=>initialize(
      control = me
      parent  = i_parent
      kind    = 'ALV_GRID' ).
  ENDMETHOD.

  METHOD set_frontend_layout.
    ms_layout = is_layout.
    redraw( ).
  ENDMETHOD.

  METHOD set_toolbar_interactive.
    build_toolbar( abap_true ).
    redraw( ).
  ENDMETHOD.

  METHOD build_toolbar.
    DATA lo_toolbar TYPE REF TO cl_alv_event_toolbar_set.

* The grid raises toolbar when the toolbar is built; the handlers add the
* application functions to e_object->mt_toolbar.
    lo_toolbar = NEW #( ).
    lo_toolbar->mt_toolbar = mt_toolbar_base.
    RAISE EVENT toolbar
      EXPORTING
        e_object      = lo_toolbar
        e_interactive = iv_interactive.
    mt_toolbar = lo_toolbar->mt_toolbar.
  ENDMETHOD.

  METHOD event_attributes.
* What makes the page send a request of its own: Enter or a changed cell with
* an edit event registered, and a while after the cursor or the marked rows
* changed with a delayed event registered.
    DATA lv_on TYPE string.

    IF control_id IS INITIAL.
      RETURN.
    ENDIF.
    IF line_exists( mt_registered_events[ table_line = mc_evt_enter ] ).
      lv_on = ` enter`.
    ENDIF.
    IF line_exists( mt_registered_events[ table_line = mc_evt_modified ] ).
      lv_on = |{ lv_on } modified|.
    ENDIF.
    IF lv_on IS NOT INITIAL.
      result = | data-gg-edit-on="{ lv_on }" data-gg-edit-event="{ control_id }\|EDIT"|.
      CLEAR lv_on.
    ENDIF.
    IF line_exists( mt_registered_events[ table_line = mc_evt_delayed_move_curr_cell ] ).
      lv_on = |{ lv_on } cell{ nmax( val1 = mv_delay_move_current_cell
                                     val2 = 0 ) }|.
    ENDIF.
    IF line_exists( mt_registered_events[ table_line = mc_evt_delayed_change_select ] ).
      lv_on = |{ lv_on } rows{ nmax( val1 = mv_delay_change_selection
                                     val2 = 0 ) }|.
    ENDIF.
    IF lv_on IS NOT INITIAL.
      result = |{ result } data-gg-delayed-on="{ lv_on }" data-gg-delayed-event="{ control_id }\|DELAYED"|.
    ENDIF.
  ENDMETHOD.

  METHOD is_application_event.
* The layout dialog and the groups are the grid's own; the program sees none
* of it.
    result = xsdbool( mv_appl_events = abap_true AND event <> 'LAYOUT' AND event <> 'SUBTOTAL'
                      AND event <> 'EDIT' AND event <> 'DELAYED' ).
  ENDMETHOD.

  METHOD set_current.
    ms_current_row = VALUE #( index = iv_row ).
    ms_current_col = VALUE #( fieldname = iv_fieldname ).
    ms_current_row_no = VALUE #( row_id = iv_row ).
  ENDMETHOD.

  METHOD receive_frontend_values.
    DATA lt_rows TYPE lvc_t_row.
    DATA lt_parts TYPE string_table.
    DATA lv_row TYPE i.
    DATA lv_fieldname TYPE lvc_fname.

* The grid posts its row marks and its input cells with every round trip.
    IF NOT line_exists( values[ name = 'present' ] ).
      RETURN.
    ENDIF.
    DATA(lt_columns) = mt_selected_columns.
    DATA(lv_cursor) = |{ ms_current_row-index }:{ ms_current_col-fieldname }|.
    DATA(lv_scroll) = |{ ms_scroll_row-index }:{ ms_scroll_col-fieldname }|.
    DATA(lv_select_text) = mv_select_text.
    CLEAR mv_select_text.
    DATA(lv_reveal) = mv_reveal.
    CLEAR mv_reveal.
    DATA(lt_pending) = mt_frontend_cells.
    CLEAR: mt_frontend_cells, mt_layout_input, mt_selected_columns.
    LOOP AT values INTO DATA(ls_value).
      IF ls_value-name = 'current'.
        SPLIT ls_value-value AT ':' INTO TABLE lt_parts.
        IF lines( lt_parts ) = 2.
          set_current( iv_row       = CONV #( lt_parts[ 1 ] )
                       iv_fieldname = CONV #( lt_parts[ 2 ] ) ).
        ENDIF.
        CONTINUE.
      ENDIF.
      IF ls_value-name = 'scroll'.
        SPLIT ls_value-value AT ':' INTO TABLE lt_parts.
        ms_scroll_row = VALUE #( index = VALUE #( lt_parts[ 1 ] OPTIONAL ) ).
        ms_scroll_row_no = VALUE #( row_id = ms_scroll_row-index ).
        ms_scroll_col = VALUE #( fieldname = VALUE #( lt_parts[ 2 ] OPTIONAL ) ).
        CONTINUE.
      ENDIF.
      IF ls_value-name CP 'column:*' AND ls_value-value IS NOT INITIAL.
        APPEND VALUE #( fieldname = ls_value-value ) TO mt_selected_columns.
        CONTINUE.
      ENDIF.
      IF ls_value-name CP 'layout_*'.
        APPEND ls_value TO mt_layout_input.
        CONTINUE.
      ENDIF.
      SPLIT ls_value-name AT ':' INTO TABLE lt_parts.
      IF lines( lt_parts ) < 2 OR lt_parts[ 1 ] = 'width'.
        CONTINUE.
      ENDIF.
      lv_row = lt_parts[ 2 ].
      IF lt_parts[ 1 ] = 'row' AND ls_value-value IS NOT INITIAL.
        APPEND VALUE #( index = lv_row ) TO lt_rows.
      ELSEIF lt_parts[ 1 ] = 'cell' AND lines( lt_parts ) >= 3.
        lv_fieldname = lt_parts[ 3 ].
        DELETE mt_frontend_cells WHERE row_id = lv_row AND fieldname = lv_fieldname.
        READ TABLE mt_source_rows INTO DATA(ls_source) WITH KEY index = lv_row.
        READ TABLE ls_source-cells INTO DATA(ls_cell) WITH KEY fieldname = lv_fieldname.
        IF sy-subrc = 0 AND ls_cell-text <> ls_value-value
            AND ( ls_cell-dropdown = 0 OR ls_cell-value <> ls_value-value ).
* The user types the output format; the program gets the field's value.
          READ TABLE mt_fieldcatalog INTO DATA(ls_fieldcat) WITH KEY fieldname = lv_fieldname.
          ls_fieldcat-currency = ls_cell-currency.
          ls_fieldcat-decimals = cl_gui_control=>decimals_of( ls_cell-value ).
          APPEND VALUE #( row_id    = lv_row
                          tabix     = lv_row
                          fieldname = lv_fieldname
                          value     = cl_gui_control=>parse_field_value( iv_value    = ls_value-value
                                                                         is_fieldcat = ls_fieldcat ) ) TO mt_frontend_cells.
        ELSEIF line_exists( lt_pending[ row_id = lv_row fieldname = lv_fieldname ] ).
* Input the program has not checked yet stays input.
          APPEND lt_pending[ row_id = lv_row fieldname = lv_fieldname ] TO mt_frontend_cells.
        ENDIF.
      ENDIF.
    ENDLOOP.
* The page does not post the cells of a closed group or of a column without
* input; what is pending there stays pending.
    LOOP AT lt_pending INTO DATA(ls_pending).
      IF NOT line_exists( values[ name = |cell:{ ls_pending-row_id }:{ ls_pending-fieldname }| ] ).
        APPEND ls_pending TO mt_frontend_cells.
      ENDIF.
    ENDLOOP.
* What the user marked stays marked on the next page.
    DATA(lv_columns_changed) = receive_columns( values ).
    DATA(lv_changed) = xsdbool( lv_columns_changed = abap_true OR lt_rows <> mt_selected_rows OR lt_columns <> mt_selected_columns
      OR lv_cursor <> |{ ms_current_row-index }:{ ms_current_col-fieldname }| OR lv_select_text = abap_true OR lv_reveal = abap_true
      OR lv_scroll <> |{ ms_scroll_row-index }:{ ms_scroll_col-fieldname }| ).
    mv_cell_moved = xsdbool( lv_cursor <> |{ ms_current_row-index }:{ ms_current_col-fieldname }| ).
    mv_rows_changed = xsdbool( lt_rows <> mt_selected_rows ).
    mt_selected_rows = lt_rows.
    IF lv_changed = abap_true.
      redraw( ).
    ENDIF.
  ENDMETHOD.

  METHOD frontend_values_received.
    IF mv_cell_moved = abap_true
        AND line_exists( mt_registered_events[ table_line = mc_evt_delayed_move_curr_cell ] ).
      RAISE EVENT delayed_callback.
    ENDIF.
    IF mv_rows_changed = abap_true
        AND line_exists( mt_registered_events[ table_line = mc_evt_delayed_change_select ] ).
      RAISE EVENT delayed_changed_sel_callback.
    ENDIF.
    CLEAR: mv_cell_moved, mv_rows_changed.
* With an edit event registered the grid checks its changed cells by itself.
    IF mt_frontend_cells IS NOT INITIAL
        AND ( line_exists( mt_registered_events[ table_line = mc_evt_enter ] )
          OR line_exists( mt_registered_events[ table_line = mc_evt_modified ] ) ).
      check_changed_data( ).
    ENDIF.
  ENDMETHOD.

  METHOD dispatch_frontend_event.
    DATA lv_ucomm TYPE sy-ucomm.

    DATA lv_row TYPE i.

* A cell event names the row and the column; a function names its code.
    IF event <> 'FUNCTION' AND event <> 'LAYOUT' AND event <> 'MENU' AND event <> 'SUBTOTAL'.
      lv_row = VALUE string( params[ 1 ] OPTIONAL ).
    ENDIF.
    DATA(ls_row) = VALUE lvc_s_row( index = lv_row ).
    DATA(ls_column) = VALUE lvc_s_col( fieldname = VALUE string( params[ 2 ] OPTIONAL ) ).
    DATA(ls_row_no) = VALUE lvc_s_roid( row_id = lv_row ).
    CASE event.
      WHEN 'FUNCTION'.
        lv_ucomm = VALUE string( params[ 1 ] OPTIONAL ).
        close_menu( ).
        check_changed_data( ).
        IF is_program_function( lv_ucomm ) = abap_true.
          RAISE EVENT user_command EXPORTING e_ucomm = lv_ucomm.
        ELSE.
          RAISE EVENT before_user_command EXPORTING e_ucomm = lv_ucomm.
          execute_standard_function( lv_ucomm ).
* A function with a dialog is done when the dialog closes.
          IF mv_layout_dialog IS INITIAL.
            RAISE EVENT after_user_command EXPORTING e_ucomm = lv_ucomm.
          ENDIF.
        ENDIF.
      WHEN 'F4'.
        READ TABLE mt_source_rows INTO DATA(ls_f4row) WITH KEY index = lv_row.
        READ TABLE ls_f4row-cells INTO DATA(ls_f4cell) WITH KEY fieldname = ls_column-fieldname.
        DATA(lo_event_data) = NEW cl_alv_event_data( ).
        DATA(lr_modified) = NEW lvc_t_modi( ).
        lo_event_data->m_data = lr_modified.
        RAISE EVENT onf4
          EXPORTING
            e_fieldname   = ls_column-fieldname
            e_fieldvalue  = CONV lvc_value( ls_f4cell-text )
            es_row_no     = ls_row_no
            er_event_data = lo_event_data
            e_display     = xsdbool( ls_f4cell-editable = abap_false ).
* The values a handler puts into m_data become input of the user.
        LOOP AT lr_modified->* INTO DATA(ls_modified).
          DELETE mt_frontend_cells WHERE row_id = ls_modified-row_id AND fieldname = ls_modified-fieldname.
          ls_modified-tabix = ls_modified-row_id.
          APPEND ls_modified TO mt_frontend_cells.
        ENDLOOP.
        IF lr_modified->* IS NOT INITIAL.
          redraw( ).
        ENDIF.
      WHEN 'MENU'.
        DATA(lo_menu) = NEW cl_ctmenu( ).
        mv_menu_button = VALUE string( params[ 1 ] OPTIONAL ).
        DATA(lt_standard) = standard_menu( mv_menu_button ).
        add_standard_functions( io_menu     = lo_menu
                                it_standard = lt_standard ).
        RAISE EVENT menu_button EXPORTING e_object = lo_menu
                                          e_ucomm  = VALUE #( params[ 1 ] OPTIONAL ).
        open_menu( io_menu     = lo_menu
                   it_standard = lt_standard ).
      WHEN 'CONTEXT'.
        open_context_menu( iv_row       = lv_row
                           iv_fieldname = ls_column-fieldname ).
      WHEN 'HOTSPOT'.
        set_current( iv_row       = lv_row
                     iv_fieldname = ls_column-fieldname ).
        RAISE EVENT hotspot_click
          EXPORTING
            e_row_id    = ls_row
            e_column_id = ls_column
            es_row_no   = ls_row_no.
      WHEN 'DOUBLE_CLICK'.
        set_current( iv_row       = lv_row
                     iv_fieldname = ls_column-fieldname ).
        RAISE EVENT double_click
          EXPORTING
            e_row     = ls_row
            e_column  = ls_column
            es_row_no = ls_row_no.
      WHEN 'BUTTON_CLICK'.
        RAISE EVENT button_click
          EXPORTING
            es_col_id = ls_column
            es_row_no = ls_row_no.
      WHEN 'SUBTOTAL'.
        toggle_group( VALUE #( params[ 1 ] OPTIONAL ) ).
      WHEN 'LAYOUT'.
        lv_ucomm = mv_layout_dialog.
        layout_action( iv_action = VALUE #( params[ 1 ] OPTIONAL )
                       iv_name   = VALUE #( params[ 2 ] OPTIONAL ) ).
        IF mv_layout_dialog IS INITIAL.
          RAISE EVENT after_user_command EXPORTING e_ucomm = lv_ucomm.
        ENDIF.
      WHEN 'DROP'.
        DATA(lv_source) = VALUE string( params[ 2 ] OPTIONAL ).
        DATA(lv_source_key) = VALUE string( params[ 3 ] OPTIONAL ).
        DATA(lo_dragdrop) = cl_gui_control=>start_drag( source_id = lv_source
                                                        key       = lv_source_key
                                                        flavor    = VALUE #( params[ 4 ] OPTIONAL ) ).
* A drag the source aborted is not dropped.
        IF lo_dragdrop IS BOUND.
          RAISE EVENT ondropgetflavor EXPORTING e_row         = ls_row
                                                e_column      = ls_column
            es_row_no                                         = ls_row_no
                                                e_dragdropobj = lo_dragdrop
            e_flavors                                         = VALUE cndd_flavors( ( lo_dragdrop->flavor ) ).
        ENDIF.
        IF lo_dragdrop IS BOUND AND lo_dragdrop->state <> -1.
          RAISE EVENT ondrop
            EXPORTING
              e_row         = ls_row
              e_column      = ls_column
              es_row_no     = ls_row_no
              e_dragdropobj = lo_dragdrop.
          cl_gui_control=>end_drag( source_id = lv_source
                                    key       = lv_source_key
                                    object    = lo_dragdrop ).
        ENDIF.
    ENDCASE.
  ENDMETHOD.

  METHOD add_standard_functions.
    DATA lv_separator TYPE abap_bool.

    LOOP AT it_standard INTO DATA(ls_standard).
      IF ls_standard-function = mc_fc_separator.
        lv_separator = xsdbool( sy-tabix > 1 ).
        CONTINUE.
      ENDIF.
      IF lv_separator = abap_true.
        io_menu->add_separator( ).
        lv_separator = abap_false.
      ENDIF.
      io_menu->add_function( fcode    = ls_standard-function
                             text     = ls_standard-text
                             disabled = ls_standard-disabled ).
    ENDLOOP.
  ENDMETHOD.

  METHOD close_menu.
    IF mv_menu_html IS NOT INITIAL.
      CLEAR: mv_menu_html, mv_menu_button.
      redraw( ).
    ENDIF.
  ENDMETHOD.

  METHOD open_menu.
    CLEAR mt_menu_fcodes.
    DATA(lt_menu_items) = zcl_gg_context_menu_state=>get_items( io_menu ).
    LOOP AT menu_functions( lt_menu_items ) INTO DATA(lv_menu_fcode).
* The standard functions stay with the grid; the rest is the program's.
      IF NOT line_exists( it_standard[ function = lv_menu_fcode ] ).
        APPEND lv_menu_fcode TO mt_menu_fcodes.
      ENDIF.
    ENDLOOP.
    mv_menu_html = menu_html( items = lt_menu_items
                              event = 'FUNCTION' ).
    mv_menu_html = mark_browser_functions( mv_menu_html ).
    redraw( ).
  ENDMETHOD.

  METHOD open_context_menu.
* The grid offers its own functions; the program adds to them or clears them.
    DATA(lo_menu) = NEW cl_ctmenu( ).
    CLEAR mv_menu_button.
    IF NOT line_exists( mt_selected_columns[ fieldname = iv_fieldname ] ).
      CLEAR mt_selected_columns.
    ENDIF.
    IF iv_row = 0 AND mt_selected_columns IS INITIAL.
* On a heading the column is marked first.
      APPEND VALUE #( fieldname = iv_fieldname ) TO mt_selected_columns.
    ENDIF.
    IF iv_row > 0.
      set_current( iv_row       = iv_row
                   iv_fieldname = iv_fieldname ).
    ENDIF.
    DATA(lt_standard) = context_functions( iv_fieldname ).
    add_standard_functions( io_menu     = lo_menu
                            it_standard = lt_standard ).
    RAISE EVENT context_menu_request EXPORTING e_object = lo_menu.
    open_menu( io_menu     = lo_menu
               it_standard = lt_standard ).
    IF mv_menu_html IS NOT INITIAL.
      mv_menu_html = |<div class="gg-context-popup">{ mv_menu_html }</div>|.
      redraw( ).
    ENDIF.
  ENDMETHOD.

  METHOD context_functions.
    IF line_exists( mt_toolbar_excluding[ table_line = mc_fc_excl_all ] ).
      RETURN.
    ENDIF.
    DATA(ls_fieldcat) = VALUE #( mt_fieldcatalog[ fieldname = iv_fieldname ] OPTIONAL ).
    DATA(lt_functions) = VALUE ttb_button(
      ( function = mc_fc_loc_copy text = 'Copy Text' )
      ( function = mc_fc_separator )
      ( function = mc_fc_col_invisible text = 'Hide' disabled = xsdbool( lines( shown_fields( ) ) < 2 ) )
      ( function = mc_fc_current_variant text = 'Show...' )
      ( function = mc_fc_separator )
      ( function = mc_fc_col_optimize text = 'Optimize Width' )
      ( function = mc_fc_fix_columns text = 'Freeze to Column' )
      ( function = mc_fc_unfix_columns text = 'Unfreeze Columns' disabled = xsdbool( last_frozen_column( ) IS INITIAL ) )
      ( function = mc_fc_separator )
      ( function = mc_fc_sort_asc text = 'Sort in Ascending Order' )
      ( function = mc_fc_sort_dsc text = 'Sort in Descending Order' )
      ( function = mc_fc_separator )
      ( function = mc_fc_find text = 'Find...' )
      ( function = mc_fc_filter text = 'Set Filter...' )
      ( function = mc_fc_sum text = 'Total' )
      ( function = mc_fc_separator )
      ( function = mc_fc_call_xxl text = 'Spreadsheet...' ) ).
    IF can_aggregate( ls_fieldcat ) = abap_false.
      DELETE lt_functions WHERE function = mc_fc_sum.
    ENDIF.
    LOOP AT lt_functions INTO DATA(ls_function).
      IF is_function_offered( ls_function-function ) = abap_true.
        ls_function-disabled = xsdbool( ls_function-disabled = abap_true
          OR line_exists( mt_disabled_functions[ table_line = ls_function-function ] ) ).
        APPEND ls_function TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD arrange_columns.
    DATA lt_fields TYPE lvc_t_col.

    lt_fields = mt_selected_columns.
    IF lt_fields IS INITIAL.
      APPEND VALUE #( fieldname = iv_field ) TO lt_fields.
    ENDIF.
    CASE iv_fcode.
      WHEN mc_fc_fix_columns.
        mv_frozen_column = lt_fields[ lines( lt_fields ) ]-fieldname.
        mv_unfrozen = abap_false.
      WHEN mc_fc_unfix_columns.
        CLEAR mv_frozen_column.
        mv_unfrozen = abap_true.
      WHEN OTHERS.
        LOOP AT lt_fields INTO DATA(ls_field).
          READ TABLE mt_fieldcatalog ASSIGNING FIELD-SYMBOL(<fieldcat>) WITH KEY fieldname = ls_field-fieldname.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.
          IF iv_fcode = mc_fc_col_optimize.
            <fieldcat>-col_opt = abap_true.
            DELETE mt_user_widths WHERE fieldname = ls_field-fieldname.
          ELSEIF lines( shown_fields( ) ) > 1.
            <fieldcat>-no_out = abap_true.
            DELETE mt_selected_columns WHERE fieldname = ls_field-fieldname.
          ENDIF.
        ENDLOOP.
        build_rows( ).
    ENDCASE.
  ENDMETHOD.

  METHOD last_frozen_column.
* Without a choice of the user the key columns stay in place.
    DATA(lt_shown) = shown_fields( ).
    IF mv_unfrozen = abap_true.
      RETURN.
    ENDIF.
    IF line_exists( lt_shown[ fieldname = mv_frozen_column ] ).
      result = mv_frozen_column.
      RETURN.
    ENDIF.
    IF ms_layout-no_keyfix IS INITIAL.
      LOOP AT lt_shown INTO DATA(ls_shown).
        IF ls_shown-key IS INITIAL AND ls_shown-fieldname <> ms_layout-excp_fname.
          EXIT.
        ENDIF.
        IF ls_shown-key IS NOT INITIAL.
          result = ls_shown-fieldname.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD text_to_copy.
* The marked rows, else the marked columns, else the cell with the cursor.
    LOOP AT mt_html_rows INTO DATA(ls_row).
      DATA(lv_line) = ``.
      DATA(lv_marked) = xsdbool( line_exists( mt_selected_rows[ index = ls_row-index ] ) ).
      LOOP AT ls_row-cells INTO DATA(ls_cell).
        IF lv_marked = abap_true
            OR mt_selected_rows IS INITIAL AND line_exists( mt_selected_columns[ fieldname = ls_cell-fieldname ] )
            OR mt_selected_rows IS INITIAL AND mt_selected_columns IS INITIAL
              AND ls_row-index = ms_current_row-index AND ls_cell-fieldname = ms_current_col-fieldname.
          lv_line = |{ lv_line }\t{ ls_cell-text }|.
        ENDIF.
      ENDLOOP.
      IF lv_line IS NOT INITIAL.
        result = |{ result }\n{ substring( val = lv_line
                                           off = 1 ) }|.
      ENDIF.
    ENDLOOP.
    IF result IS NOT INITIAL.
      result = substring( val = result
                          off = 1 ).
    ENDIF.
  ENDMETHOD.

  METHOD mark_browser_functions.
* Export and print happen in the browser.
    result = iv_html.
    LOOP AT VALUE ui_functions( ( mc_fc_pc_file ) ( mc_fc_call_xml_export ) ( mc_fc_call_xxl ) ( mc_fc_html ) ( mc_fc_send ) ) INTO DATA(lv_function).
      DATA(lv_value) = |name="gg_control_event" value="{ frontend_event_value( event  = 'FUNCTION'
                                                                               params = VALUE #( ( CONV string( lv_function ) ) ) ) }"|.
      result = replace( val  = result
                        sub  = lv_value
                        with = |data-gg-alv-command="{ zcl_gg_gui_runtime=>escape_html( CONV string( lv_function ) ) }" { lv_value }| ).
    ENDLOOP.
    lv_value = |name="gg_control_event" value="{ frontend_event_value( event  = 'FUNCTION'
                                                                       params = VALUE #( ( CONV string( mc_fc_loc_copy ) ) ) ) }"|.
    result = replace( val  = result
                      sub  = lv_value
                      with = |data-gg-copy="{ zcl_gg_gui_runtime=>escape_html( text_to_copy( ) ) }" { lv_value }| ).
  ENDMETHOD.

  METHOD can_aggregate.
* Digits in a NUMC field are totalled only when the layout asks for it.
    result = xsdbool( is_fieldcat-no_sum IS INITIAL
      AND ( cl_gui_control=>is_numeric_type( is_fieldcat-inttype ) = abap_true AND is_fieldcat-inttype <> 'N'
        OR is_fieldcat-inttype = 'N' AND ms_layout-numc_total = abap_true ) ).
  ENDMETHOD.

  METHOD aggregate_columns.
    DATA lv_aggregation TYPE lvc_s_fcat-do_sum.

    lv_aggregation = SWITCH #( iv_fcode
      WHEN mc_fc_minimum THEN 'A'
      WHEN mc_fc_maximum THEN 'B'
      WHEN mc_fc_average THEN 'C'
      ELSE 'X' ).
* The same function a second time takes the total away again.
    LOOP AT mt_fieldcatalog ASSIGNING FIELD-SYMBOL(<ls_fieldcat>) WHERE fieldname = iv_field.
      IF can_aggregate( <ls_fieldcat> ) = abap_false.
        CONTINUE.
      ENDIF.
      <ls_fieldcat>-do_sum = COND #( WHEN <ls_fieldcat>-do_sum = lv_aggregation THEN space ELSE lv_aggregation ).
    ENDLOOP.
  ENDMETHOD.

  METHOD validate_input.
* The grid itself rejects what the field's type cannot hold; such a cell is
* not among the good cells the program checks.
    LOOP AT mt_frontend_cells INTO DATA(ls_cell).
      READ TABLE mt_fieldcatalog INTO DATA(ls_fieldcat) WITH KEY fieldname = ls_cell-fieldname.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      DATA(lv_value) = condense( CONV string( ls_cell-value ) ).
      DATA(lv_text) = COND string(
        WHEN cl_gui_control=>is_numeric_type( ls_fieldcat-inttype ) = abap_true AND ls_fieldcat-inttype <> 'F'
          AND cl_gui_control=>is_number( lv_value ) = abap_false THEN 'Enter a numeric value'
        WHEN ls_fieldcat-inttype = 'N' AND lv_value CN '0123456789 ' THEN 'Enter a numeric value'
        WHEN ls_fieldcat-inttype = 'D' AND ( strlen( lv_value ) <> 8 OR lv_value CN '0123456789' ) THEN 'Enter the date in the format __.__.____'
        WHEN ls_fieldcat-inttype = 'T' AND ( strlen( lv_value ) <> 6 OR lv_value CN '0123456789' ) THEN 'Enter the time in the format __:__:__' ).
      IF lv_text IS INITIAL.
        CONTINUE.
      ENDIF.
      DELETE io_protocol->mt_good_cells WHERE row_id = ls_cell-row_id AND fieldname = ls_cell-fieldname.
      io_protocol->add_protocol_entry(
        i_msgid     = '0K'
        i_msgty     = 'E'
        i_msgno     = '000'
        i_msgv1     = lv_text
        i_fieldname = ls_cell-fieldname
        i_row_id    = ls_cell-row_id ).
    ENDLOOP.
  ENDMETHOD.

  METHOD insert_rows.
    DATA lt_rows TYPE lvc_t_row.
    DATA lr_row TYPE REF TO data.
    FIELD-SYMBOLS <outtab> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <source> TYPE any.
    FIELD-SYMBOLS <row> TYPE any.

* New rows go above the marked rows, or above the current one.
    IF mt_outtab IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mt_outtab->* TO <outtab>.
    lt_rows = mt_selected_rows.
    IF lt_rows IS INITIAL AND ms_current_row-index > 0.
      APPEND ms_current_row TO lt_rows.
    ENDIF.
    IF lt_rows IS INITIAL AND iv_copy = abap_false.
      APPEND VALUE #( index = 1 ) TO lt_rows.
    ENDIF.
    SORT lt_rows BY index DESCENDING.
    CREATE DATA lr_row LIKE LINE OF <outtab>.
    ASSIGN lr_row->* TO <row>.
    LOOP AT lt_rows INTO DATA(ls_row).
      CLEAR <row>.
      IF iv_copy = abap_true.
        READ TABLE <outtab> ASSIGNING <source> INDEX ls_row-index.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        <row> = <source>.
      ENDIF.
      IF ls_row-index > lines( <outtab> ).
        APPEND <row> TO <outtab>.
      ELSE.
        INSERT <row> INTO <outtab> INDEX ls_row-index.
      ENDIF.
    ENDLOOP.
    CLEAR mt_selected_rows.
  ENDMETHOD.

  METHOD render_information.
* What the list shows: its records and the criteria it is sorted and filtered
* by.
    DATA lv_rows TYPE string.
    FIELD-SYMBOLS <outtab> TYPE STANDARD TABLE.

    IF mv_layout_dialog <> mc_fc_info.
      RETURN.
    ENDIF.
    ASSIGN mt_outtab->* TO <outtab>.
    IF sy-subrc = 0.
      lv_rows = information_row( iv_label = `Number of data records`
                                 iv_value = |{ lines( <outtab> ) }| )
                && information_row( iv_label = `Of which filtered out`
                                    iv_value = |{ lines( mt_filtered_entries ) }| ).
    ENDIF.
    LOOP AT mt_sort INTO DATA(ls_sort).
      READ TABLE mt_fieldcatalog INTO DATA(ls_fieldcat) WITH KEY fieldname = ls_sort-fieldname.
      IF sy-subrc = 0.
        lv_rows = lv_rows && information_row(
          iv_label = COND #( WHEN ls_sort-down IS INITIAL THEN `Sorted in ascending order by` ELSE `Sorted in descending order by` )
          iv_value = heading( ls_fieldcat ) ).
      ENDIF.
    ENDLOOP.
    LOOP AT mt_filter INTO DATA(ls_filter).
      READ TABLE mt_fieldcatalog INTO ls_fieldcat WITH KEY fieldname = ls_filter-fieldname.
      IF sy-subrc = 0.
        lv_rows = lv_rows && information_row(
          iv_label = `Filtered by`
          iv_value = |{ heading( ls_fieldcat ) } { ls_filter-sign } { ls_filter-option } { ls_filter-low } { ls_filter-high }| ).
      ENDIF.
    ENDLOOP.
    DATA(lv_close) = frontend_event_value( event  = 'LAYOUT'
                                           params = VALUE #( ( `CANCEL` ) ) ).
    result = dialog_html(
      title  = `Information`
      cancel = lv_close
      footer = dialog_button( event = lv_close
                              icon  = `ICON_SYSTEM_OKAY`
                              label = `Close` )
      body   = |<table><tbody>{ lv_rows }</tbody></table>| ).
  ENDMETHOD.

  METHOD information_row.
    result = |<tr><th scope="row">{ zcl_gg_gui_runtime=>escape_html( iv_label ) }</th><td>{ zcl_gg_gui_runtime=>escape_html( iv_value ) }</td></tr>|.
  ENDMETHOD.

  METHOD render_details.
    DATA lv_index TYPE i.

    IF mv_layout_dialog <> mc_fc_detail.
      RETURN.
    ENDIF.
    lv_index = VALUE #( mt_selected_rows[ 1 ]-index DEFAULT ms_current_row-index ).
    READ TABLE mt_html_rows INTO DATA(ls_row) WITH KEY index = lv_index.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    LOOP AT ls_row-cells INTO DATA(ls_cell).
      READ TABLE mt_fieldcatalog INTO DATA(ls_fieldcat) WITH KEY fieldname = ls_cell-fieldname.
      result = result && |<tr><td>{ zcl_gg_gui_runtime=>escape_html( heading( ls_fieldcat ) ) }</td><td>{ zcl_gg_gui_runtime=>escape_html( ls_cell-text ) }</td></tr>|.
    ENDLOOP.
    DATA(lv_close) = frontend_event_value( event  = 'LAYOUT'
                                           params = VALUE #( ( `CANCEL` ) ) ).
    result = dialog_html(
      title  = `Details`
      cancel = lv_close
      footer = dialog_button( event = lv_close
                              icon  = `ICON_SYSTEM_OKAY`
                              label = `Close` )
      body   = |<table><thead><tr><th scope="col">Column</th><th scope="col">Content</th></tr></thead><tbody>{ result }</tbody></table>| ).
  ENDMETHOD.

  METHOD heading.
    result = COND string( WHEN is_fieldcat-coltext IS NOT INITIAL THEN is_fieldcat-coltext
                          WHEN is_fieldcat-scrtext_l IS NOT INITIAL THEN is_fieldcat-scrtext_l
                          ELSE is_fieldcat-fieldname ).
  ENDMETHOD.

  METHOD execute_standard_function.
    FIELD-SYMBOLS <outtab> TYPE STANDARD TABLE.

    IF mt_outtab IS BOUND.
      ASSIGN mt_outtab->* TO <outtab>.
    ENDIF.
    CLEAR: mv_menu_html, mv_menu_button.
* Sorting and totals work on the marked column, else on the cursor's column.
    DATA(lv_field) = VALUE #( mt_selected_columns[ 1 ]-fieldname DEFAULT ms_current_col-fieldname ).
    IF lv_field IS INITIAL.
      LOOP AT mt_fieldcatalog INTO DATA(ls_first) WHERE tech IS INITIAL AND no_out IS INITIAL.
        lv_field = ls_first-fieldname.
        EXIT.
      ENDLOOP.
    ENDIF.
    CASE iv_fcode.
      WHEN mc_fc_select_all.
* A list without a selection mode has nothing to select.
        IF mv_no_selection = abap_false.
          mt_selected_rows = VALUE #( FOR ls_row IN mt_html_rows ( index = ls_row-index ) ).
        ENDIF.
      WHEN mc_fc_deselect_all.
        CLEAR mt_selected_rows.
      WHEN mc_fc_loc_append_row.
        IF <outtab> IS ASSIGNED.
          APPEND INITIAL LINE TO <outtab>.
        ENDIF.
      WHEN mc_fc_loc_insert_row OR mc_fc_loc_copy_row.
        insert_rows( xsdbool( iv_fcode = mc_fc_loc_copy_row ) ).
      WHEN mc_fc_loc_delete_row.
        IF <outtab> IS ASSIGNED.
          SORT mt_selected_rows BY index DESCENDING.
          LOOP AT mt_selected_rows INTO DATA(ls_selected).
            DELETE <outtab> INDEX ls_selected-index.
          ENDLOOP.
          CLEAR mt_selected_rows.
        ENDIF.
      WHEN mc_fc_sort_asc OR mc_fc_sort_dsc.
        DATA(lv_down) = xsdbool( iv_fcode = mc_fc_sort_dsc ).
        IF mt_selected_columns IS INITIAL.
          sort_by( VALUE #( ( fieldname = lv_field
                              up        = xsdbool( lv_down = abap_false )
                              down      = lv_down ) ) ).
        ELSE.
          sort_by( VALUE #( FOR ls_marked IN mt_selected_columns
                            ( fieldname = ls_marked-fieldname
                              up        = xsdbool( lv_down = abap_false )
                              down      = lv_down ) ) ).
        ENDIF.
      WHEN mc_fc_delete_filter.
        CLEAR mt_filter.
      WHEN mc_fc_col_invisible OR mc_fc_col_optimize OR mc_fc_fix_columns OR mc_fc_unfix_columns.
        arrange_columns( iv_fcode = iv_fcode
                         iv_field = lv_field ).
      WHEN mc_fc_print_prev OR mc_fc_view_grid.
        mv_list_output = xsdbool( iv_fcode = mc_fc_print_prev ).
      WHEN mc_fc_sum OR mc_fc_average OR mc_fc_minimum OR mc_fc_maximum.
        aggregate_columns( iv_fcode = iv_fcode
                           iv_field = lv_field ).
        LOOP AT mt_selected_columns INTO DATA(ls_total_column) FROM 2.
          aggregate_columns( iv_fcode = iv_fcode
                             iv_field = ls_total_column-fieldname ).
        ENDLOOP.
      WHEN mc_fc_subtot.
        IF mt_selected_columns IS INITIAL.
          sort_by( VALUE #( ( fieldname = lv_field
                              up        = abap_true
                              subtot    = abap_true ) ) ).
        ELSE.
          sort_by( VALUE #( FOR ls_grouped IN mt_selected_columns
                            ( fieldname = ls_grouped-fieldname
                              up        = abap_true
                              subtot    = abap_true ) ) ).
        ENDIF.
        CLEAR mt_toggled_groups.
      WHEN mc_fc_filter.
        mv_layout_dialog = iv_fcode.
        search_dialog( )->start_filter( it_filter = mt_filter
                                        it_marked = mt_selected_columns ).
        layout_action( iv_action = 'FLT_START'
                       iv_name   = `` ).
        RETURN.
      WHEN mc_fc_find.
        mv_layout_dialog = iv_fcode.
        search_dialog( )->start_find( ).
      WHEN mc_fc_find_more.
        DATA(ls_hit) = search_dialog( )->find_next(
          it_cells     = search_cells( )
          iv_row       = CONV #( ms_current_row-index )
          iv_fieldname = ms_current_col-fieldname ).
        show_hit( ls_hit ).
        IF ls_hit IS INITIAL.
          cl_gui_cfw=>set_message( search_dialog( )->get_message( ) ).
        ENDIF.
      WHEN mc_fc_auf OR mc_fc_current_variant OR mc_fc_load_variant OR mc_fc_save_variant OR mc_fc_maintain_variant OR mc_fc_detail
          OR mc_fc_info.
        mv_layout_dialog = iv_fcode.
        start_layout_dialog( ).
    ENDCASE.
    redraw( ).
  ENDMETHOD.

  METHOD submit_attributes.
    DATA lt_params TYPE string_table.

    IF iv_param1 IS SUPPLIED.
      APPEND iv_param1 TO lt_params.
    ENDIF.
    IF iv_param2 IS SUPPLIED.
      APPEND iv_param2 TO lt_params.
    ENDIF.
    result = |name="gg_control_event" value="{ frontend_event_value( event  = iv_event
                                                                     params = lt_params ) }" formnovalidate|.
  ENDMETHOD.

  METHOD function_attributes.
* A grid without a parent renders a SALV list; its functions are list
* commands. A grid control sends its functions to itself.
    IF iv_function = mc_fc_print OR iv_function = mc_fc_pc_file OR iv_function = mc_fc_call_xml_export
        OR iv_function = mc_fc_call_xxl OR iv_function = mc_fc_html OR iv_function = mc_fc_send.
      result = |data-gg-alv-command="{ zcl_gg_gui_runtime=>escape_html( iv_function ) }" |.
    ENDIF.
    IF control_id IS INITIAL.
      result = result && |name="gg_ucomm" value="{ iv_function }"|.
    ELSE.
      result = result && submit_attributes( iv_event = 'FUNCTION'
                                  iv_param1          = iv_function ).
    ENDIF.
  ENDMETHOD.

  METHOD cell_name.
    IF control_id IS INITIAL.
      result = |gg-alv-cell-{ iv_row_index }-{ zcl_gg_gui_runtime=>escape_html( CONV string( iv_fieldname ) ) }|.
    ELSE.
      result = frontend_field_name( |cell:{ iv_row_index }:{ iv_fieldname }| ).
    ENDIF.
  ENDMETHOD.

  METHOD render_layout_dialog.
    DATA lv_body TYPE string.
    DATA lv_title TYPE string.
    DATA lv_action TYPE string.

    IF is_layout_function( mv_layout_dialog ) = abap_true.
      result = layout_dialog( )->render( ).
      RETURN.
    ENDIF.
    result = search_dialog( )->render( iv_function = mv_layout_dialog
                                       it_fieldcat = mt_fieldcatalog ).
    IF result IS NOT INITIAL OR mv_layout_dialog <> mc_fc_auf.
      RETURN.
    ENDIF.
    DATA(lv_cancel) = frontend_event_value( event  = 'LAYOUT'
                                            params = VALUE #( ( `CANCEL` ) ) ).
    result = dialog_html(
      title  = `Determine drilldown totals level`
      body   = render_drilldown( )
      footer = dialog_button( event = frontend_event_value( event  = 'LAYOUT'
                                                            params = VALUE #( ( `DRILLDOWN` ) ) )
                              icon  = `ICON_SYSTEM_OKAY`
                              label = `Apply` )
        && dialog_button( event = lv_cancel
                          icon  = `ICON_CANCEL`
                          label = `Cancel` )
      cancel = lv_cancel ).
  ENDMETHOD.

  METHOD search_dialog.
    IF mo_search_dialog IS NOT BOUND.
      mo_search_dialog = NEW #( io_control = me ).
    ENDIF.
    result = mo_search_dialog.
  ENDMETHOD.

  METHOD search_cells.
    DATA(lt_fields) = shown_fields( ).
    LOOP AT mt_html_rows INTO DATA(ls_row).
      LOOP AT lt_fields INTO DATA(ls_field).
        READ TABLE ls_row-cells INTO DATA(ls_cell) WITH KEY fieldname = ls_field-fieldname.
        IF sy-subrc = 0.
          APPEND VALUE #( row       = ls_row-index
                          fieldname = ls_field-fieldname
                          text      = ls_cell-text ) TO result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD show_hit.
    IF is_hit IS INITIAL.
      RETURN.
    ENDIF.
    set_current( iv_row       = is_hit-row
                 iv_fieldname = is_hit-fieldname ).
    mv_reveal = abap_true.
  ENDMETHOD.

  METHOD sort_by.
* A criterion the program made obligatory stays in front of the user's.
    DATA lt_sort TYPE lvc_t_sort.

    LOOP AT mt_sort INTO DATA(ls_sort) WHERE obligatory = abap_true.
      READ TABLE it_sort INTO DATA(ls_new) WITH KEY fieldname = ls_sort-fieldname.
      IF sy-subrc = 0.
        ls_sort-up = ls_new-up.
        ls_sort-down = ls_new-down.
        ls_sort-subtot = ls_new-subtot.
      ENDIF.
      APPEND ls_sort TO lt_sort.
    ENDLOOP.
    LOOP AT it_sort INTO ls_new.
      IF NOT line_exists( lt_sort[ fieldname = ls_new-fieldname ] ).
        APPEND ls_new TO lt_sort.
      ENDIF.
    ENDLOOP.
    LOOP AT lt_sort ASSIGNING FIELD-SYMBOL(<ls_sort>).
      <ls_sort>-spos = sy-tabix.
    ENDLOOP.
    mt_sort = lt_sort.
  ENDMETHOD.

  METHOD layout_dialog.
    IF mo_layout_dialog IS NOT BOUND.
      mo_layout_dialog = NEW #( io_control = me ).
    ENDIF.
    result = mo_layout_dialog.
  ENDMETHOD.

  METHOD layout_input.
    READ TABLE mt_layout_input INTO DATA(ls_input) WITH KEY name = iv_name.
    IF sy-subrc = 0.
      rv_value = ls_input-value.
    ENDIF.
  ENDMETHOD.

  METHOD is_layout_function.
    result = xsdbool( iv_function = mc_fc_current_variant OR iv_function = mc_fc_load_variant
      OR iv_function = mc_fc_save_variant OR iv_function = mc_fc_maintain_variant ).
  ENDMETHOD.

  METHOD start_layout_dialog.
    IF is_layout_function( mv_layout_dialog ) = abap_false.
      RETURN.
    ENDIF.
    DATA(ls_options) = VALUE cl_alv_layout_dialog=>ty_options( save    = mv_variant_save
                                                               default = mv_variant_default
                                                               groups  = mt_special_groups ).
    LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat).
      IF can_aggregate( ls_fieldcat ) = abap_true.
        APPEND ls_fieldcat-fieldname TO ls_options-numeric.
      ENDIF.
    ENDLOOP.
    layout_dialog( )->start( iv_function = mv_layout_dialog
                             is_settings = VALUE #( fieldcat = mt_fieldcatalog
                                                    sort     = mt_sort
                                                    filter   = mt_filter
                                                    layout   = ms_layout
                                                    variant  = ms_variant )
                             is_options  = ls_options ).
  ENDMETHOD.

  METHOD change_layout.
    DATA(ls_settings) = VALUE cl_alv_layout_dialog=>ty_settings( fieldcat = mt_fieldcatalog
                                                                 sort     = mt_sort
                                                                 filter   = mt_filter
                                                                 layout   = ms_layout
                                                                 variant  = ms_variant ).
    layout_dialog( )->execute(
      EXPORTING
        iv_action   = iv_action
        iv_name     = iv_name
        it_input    = mt_layout_input
      IMPORTING
        ev_closed   = DATA(lv_closed)
      CHANGING
        cs_settings = ls_settings ).
    IF lv_closed = abap_true.
      CLEAR mv_layout_dialog.
      mt_fieldcatalog = ls_settings-fieldcat.
      mt_filter = ls_settings-filter.
      ms_layout = ls_settings-layout.
      ms_variant = ls_settings-variant.
      IF mt_sort <> ls_settings-sort.
        CLEAR mt_toggled_groups.
        sort_by( ls_settings-sort ).
      ENDIF.
    ENDIF.
    redraw( ).
  ENDMETHOD.

  METHOD layout_action.
    IF is_layout_function( mv_layout_dialog ) = abap_true.
      change_layout( iv_action = iv_action
                     iv_name   = iv_name ).
      RETURN.
    ENDIF.
    CASE iv_action.
      WHEN 'FILTER' OR 'FLT_START' OR 'FLT_ADD' OR 'FLT_REMOVE' OR 'FLT_VALUES' OR 'FLT_OK' OR 'FLT_MORE' OR 'FLT_OPTIONS' OR 'FLT_CLEAR'.
        search_dialog( )->filter(
          EXPORTING
            iv_action = iv_action
            iv_name   = iv_name
            it_input  = mt_layout_input
          IMPORTING
            ev_closed = DATA(lv_filtered)
          CHANGING
            ct_filter = mt_filter ).
        IF lv_filtered = abap_false.
          redraw( ).
          RETURN.
        ENDIF.
      WHEN 'DRILLDOWN'.
        drill_down( CONV i( layout_input( 'layout_level' ) ) ).
      WHEN 'FIND'.
* The dialog stays open, and every Continue goes to the next hit.
        show_hit( search_dialog( )->find(
          it_input     = mt_layout_input
          it_cells     = search_cells( )
          iv_row       = CONV #( ms_current_row-index )
          iv_fieldname = ms_current_col-fieldname ) ).
        redraw( ).
        RETURN.
    ENDCASE.
    CLEAR mv_layout_dialog.
    redraw( ).
  ENDMETHOD.

  METHOD apply_layout.
    zcl_gg_alv_layouts=>apply_layout(
      EXPORTING
        is_layout   = is_layout
      CHANGING
        ct_fieldcat = mt_fieldcatalog
        ct_sort     = mt_sort
        ct_filter   = mt_filter
        cs_layout   = ms_layout ).
    IF is_layout-variant IS NOT INITIAL.
      ms_variant-variant = is_layout-variant.
      ms_variant-text = is_layout-text.
    ENDIF.
  ENDMETHOD.

  METHOD set_ready_for_input.
    mv_ready_for_input = i_ready_for_input.
    set_enable( COND #( WHEN i_ready_for_input = 0 THEN space ELSE 'X' ) ).
    redraw( ).
  ENDMETHOD.

  METHOD set_selected_rows.
    CLEAR mt_selected_rows.
    IF is_keep_other_selections = abap_false.
      CLEAR: mt_selected_columns, mt_selected_cells.
    ENDIF.
    IF it_row_no IS SUPPLIED.
      mt_selected_rows = it_row_no.
    ELSEIF it_index_rows IS SUPPLIED.
      mt_selected_rows = it_index_rows.
    ENDIF.
    redraw( ).
  ENDMETHOD.

  METHOD offline.
    e_offline = 0.
  ENDMETHOD.

  METHOD redraw.
    build_rows( ).
    cl_gui_control=>set_html(
      control = me
      html    = render_model( ) ).
  ENDMETHOD.

  METHOD refresh_table_display.
* The program's refresh reads the table again and starts at the top, unless it
* asks to keep the position.
    CLEAR: mt_delta_cells, mt_changed_styles.
    IF is_stable-row IS INITIAL.
      CLEAR: ms_scroll_row, ms_scroll_row_no.
    ENDIF.
    IF is_stable-col IS INITIAL.
      CLEAR ms_scroll_col.
    ENDIF.
    redraw( ).
    RAISE EVENT after_refresh.
  ENDMETHOD.

  METHOD row_matches.
* The conditions of one column belong together, as in a select-option: one of
* the including ones must hold, and every excluding one.
    DATA lt_included TYPE SORTED TABLE OF lvc_fname WITH UNIQUE KEY table_line.
    DATA lt_matched TYPE SORTED TABLE OF lvc_fname WITH UNIQUE KEY table_line.

    LOOP AT mt_filter INTO DATA(ls_filter).
      DATA(lv_match) = filter_matches( is_row    = is_row
                                       is_filter = ls_filter ).
      IF ls_filter-sign = 'E'.
        IF lv_match = abap_false.
          RETURN.
        ENDIF.
        CONTINUE.
      ENDIF.
      INSERT ls_filter-fieldname INTO TABLE lt_included.
      IF lv_match = abap_true.
        INSERT ls_filter-fieldname INTO TABLE lt_matched.
      ENDIF.
    ENDLOOP.
    result = xsdbool( lines( lt_included ) = lines( lt_matched ) ).
  ENDMETHOD.

  METHOD filter_matches.
    READ TABLE is_row-cells INTO DATA(ls_cell) WITH KEY fieldname = is_filter-fieldname.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    DATA(lv_low) = condense( CONV string( is_filter-low ) ).
    DATA(lv_high) = condense( CONV string( is_filter-high ) ).
* A filter can name the value the way the grid shows it.
    READ TABLE mt_fieldcatalog INTO DATA(ls_fieldcat) WITH KEY fieldname = is_filter-fieldname.
    IF is_filter-option <> 'CP' AND is_filter-option <> 'NP'.
      lv_low = cl_gui_control=>parse_field_value( iv_value    = lv_low
                                                  is_fieldcat = ls_fieldcat ).
      IF lv_high IS NOT INITIAL.
        lv_high = cl_gui_control=>parse_field_value( iv_value    = lv_high
                                                     is_fieldcat = ls_fieldcat ).
      ENDIF.
    ENDIF.
    result = cl_gui_control=>compare_option(
      iv_value         = ls_cell-value
      iv_option        = CONV string( is_filter-option )
      iv_low           = lv_low
      iv_high          = lv_high
      iv_sign          = CONV string( is_filter-sign )
      iv_unknown_as_eq = abap_true ).
  ENDMETHOD.

  METHOD row_before.
    LOOP AT mt_sort INTO DATA(ls_sort).
      READ TABLE is_left-cells INTO DATA(ls_left)
        WITH KEY fieldname = ls_sort-fieldname.
      READ TABLE is_right-cells INTO DATA(ls_right)
        WITH KEY fieldname = ls_sort-fieldname.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      IF ls_left-value = ls_right-value.
        CONTINUE.
      ENDIF.
      DATA(lv_left) = condense( ls_left-value ).
      DATA(lv_right) = condense( ls_right-value ).
      IF ls_left-type_class CP 'gg-type-number*'
          AND cl_gui_control=>is_number( lv_left ) = abap_true
          AND cl_gui_control=>is_number( lv_right ) = abap_true.
        result = xsdbool( CONV decfloat34( lv_left ) < CONV decfloat34( lv_right ) ).
      ELSE.
        result = xsdbool( ls_left-value < ls_right-value ).
      ENDIF.
      IF ls_sort-down = 'X'.
        result = xsdbool( result = abap_false ).
      ENDIF.
      RETURN.
    ENDLOOP.
    result = abap_false.
  ENDMETHOD.

  METHOD apply_criteria.
    DATA lt_sorted TYPE ty_html_rows.
    DATA lv_low TYPE i.
    DATA lv_high TYPE i.
    DATA lv_middle TYPE i.

    IF mt_source_rows IS INITIAL.
      RETURN.
    ENDIF.
    CLEAR: mt_html_rows, mt_filtered_entries.
    LOOP AT mt_source_rows INTO DATA(ls_source).
      IF row_matches( ls_source ) = abap_true.
        APPEND ls_source TO mt_html_rows.
      ELSE.
        APPEND ls_source-index TO mt_filtered_entries.
      ENDIF.
    ENDLOOP.
    IF mt_sort IS INITIAL.
      RETURN.
    ENDIF.
* Each row goes behind the last one that does not follow it, which keeps the
* order of equal rows.
    LOOP AT mt_html_rows INTO DATA(ls_row).
      lv_low = 0.
      lv_high = lines( lt_sorted ).
      WHILE lv_low < lv_high.
        lv_middle = ( lv_low + lv_high ) DIV 2.
        READ TABLE lt_sorted INTO DATA(ls_other) INDEX lv_middle + 1.
        IF row_before( is_left  = ls_row
                       is_right = ls_other ) = abap_true.
          lv_high = lv_middle.
        ELSE.
          lv_low = lv_middle + 1.
        ENDIF.
      ENDWHILE.
      INSERT ls_row INTO lt_sorted INDEX lv_low + 1.
    ENDLOOP.
    mt_html_rows = lt_sorted.
  ENDMETHOD.

  METHOD type_class.
    result = COND string(
      WHEN cl_gui_control=>is_numeric_type( is_fieldcat-inttype ) = abap_true OR is_fieldcat-inttype = 'N' THEN `gg-type-number`
      WHEN is_fieldcat-inttype = 'D' THEN `gg-type-date`
      WHEN is_fieldcat-inttype = 'T' THEN `gg-type-time`
      ELSE `gg-type-text` ).
* The program can align character fields; numbers stay on the right.
    CASE is_fieldcat-just.
      WHEN 'R'.
        result = |{ result } gg-align-right|.
      WHEN 'C'.
        result = |{ result } gg-align-center|.
      WHEN 'L'.
        result = |{ result } gg-align-left|.
    ENDCASE.
  ENDMETHOD.

  METHOD row_fieldcat.
    FIELD-SYMBOLS <value> TYPE any.

    result = is_fieldcat.
    IF is_fieldcat-cfieldname IS NOT INITIAL.
      ASSIGN COMPONENT is_fieldcat-cfieldname OF STRUCTURE is_row TO <value>.
      IF sy-subrc = 0.
        result-currency = <value>.
      ENDIF.
    ENDIF.
    IF is_fieldcat-roundfield IS NOT INITIAL.
      ASSIGN COMPONENT is_fieldcat-roundfield OF STRUCTURE is_row TO <value>.
      IF sy-subrc = 0.
        result-round = <value>.
      ENDIF.
    ENDIF.
    IF is_fieldcat-decmlfield IS NOT INITIAL.
      ASSIGN COMPONENT is_fieldcat-decmlfield OF STRUCTURE is_row TO <value>.
      IF sy-subrc = 0.
        result-decimals_o = condense( |{ <value> }| ).
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD build_cell.
    result = VALUE #(
      fieldname       = is_fieldcat-fieldname
      text            = cl_gui_control=>format_field_value(
                     iv_value    = iv_value
                     is_fieldcat = is_fieldcat )
      value           = iv_value
      currency        = is_fieldcat-currency
      type_class      = type_class( is_fieldcat )
      key             = xsdbool( is_fieldcat-key = 'X' )
      editable        = xsdbool( mv_ready_for_input <> 0 AND ( is_fieldcat-edit = 'X' OR ms_layout-edit = 'X' ) )
      checkbox        = xsdbool( is_fieldcat-checkbox = 'X' )
      icon            = xsdbool( is_fieldcat-icon = 'X' )
      symbol          = xsdbool( is_fieldcat-symbol = 'X' )
      exception_light = xsdbool( ms_layout-excp_fname IS NOT INITIAL
                                AND ms_layout-excp_fname = is_fieldcat-fieldname )
      emphasize       = is_fieldcat-emphasize
      f4              = xsdbool( is_fieldcat-f4availabl = 'X' )
      dropdown        = is_fieldcat-drdn_hndl
      style_button    = xsdbool( is_fieldcat-style = mc_style_button )
      href            = hyperlink( is_fieldcat-href_hndl )
      subtotal        = xsdbool( line_exists( mt_sort[ fieldname = is_fieldcat-fieldname subtot = 'X' ] ) )
      hotspot         = xsdbool( is_fieldcat-hotspot = 'X' ) ).
* SALV can keep the blanks a value begins with; a grid drops them.
    IF line_exists( mt_leading_spaces[ table_line = is_fieldcat-fieldname ] ).
      DATA(lv_text) = result-text.
      SHIFT lv_text LEFT DELETING LEADING ` `.
      result-text = repeat( val = cl_abap_conv_codepage=>create_in( )->convert( CONV xstring( 'C2A0' ) )
                            occ = strlen( result-text ) - strlen( lv_text ) ) && lv_text.
    ENDIF.
  ENDMETHOD.

  METHOD apply_row_display.
    apply_row_colors(
      EXPORTING is_source_row = is_source_row
      CHANGING  cs_row        = cs_row ).
    apply_row_styles(
      EXPORTING is_source_row = is_source_row
      CHANGING  cs_row        = cs_row ).
    apply_salv_cells( CHANGING cs_row = cs_row ).
  ENDMETHOD.

  METHOD apply_salv_cells.
    LOOP AT mt_salv_cells INTO DATA(ls_salv) WHERE row = cs_row-index.
      READ TABLE cs_row-cells ASSIGNING FIELD-SYMBOL(<ls_cell>) WITH KEY fieldname = ls_salv-fieldname.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      IF ls_salv-handle <> 0.
        <ls_cell>-href = hyperlink( ls_salv-handle ).
      ENDIF.
      CASE ls_salv-cell_type.
        WHEN if_salv_c_cell_type=>checkbox.
          <ls_cell>-checkbox = abap_true.
        WHEN if_salv_c_cell_type=>checkbox_hotspot.
          <ls_cell>-checkbox = abap_true.
          <ls_cell>-hotspot = abap_true.
        WHEN if_salv_c_cell_type=>button.
          <ls_cell>-style_button = abap_true.
        WHEN if_salv_c_cell_type=>hotspot.
          <ls_cell>-hotspot = abap_true.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.

  METHOD row_link.
    FIELD-SYMBOLS <handle> TYPE any.

    IF is_fieldcat-web_field IS INITIAL.
      RETURN.
    ENDIF.
    ASSIGN COMPONENT is_fieldcat-web_field OF STRUCTURE is_row TO <handle>.
    IF sy-subrc = 0.
      cs_cell-href = hyperlink( CONV #( <handle> ) ).
    ENDIF.
  ENDMETHOD.

  METHOD hyperlink.
* Only addresses a browser may open become links.
    IF iv_handle = 0.
      RETURN.
    ENDIF.
    READ TABLE mt_hyperlinks INTO DATA(ls_hyperlink) WITH KEY handle = iv_handle.
    IF sy-subrc = 0 AND ( ls_hyperlink-href CP 'http://*' OR ls_hyperlink-href CP 'https://*' OR ls_hyperlink-href CP 'mailto:*' ).
      result = ls_hyperlink-href.
    ENDIF.
  ENDMETHOD.

  METHOD cell_tooltip.
    DATA lv_type TYPE i.

    lv_type = COND #(
      WHEN is_cell-exception_light = abap_true THEN cl_salv_tooltip=>c_type_exception
      WHEN is_cell-icon = abap_true THEN cl_salv_tooltip=>c_type_icon
      WHEN is_cell-symbol = abap_true THEN cl_salv_tooltip=>c_type_symbol ).
    IF lv_type = 0.
      RETURN.
    ENDIF.
    LOOP AT mt_tooltips INTO DATA(ls_tooltip) WHERE type = lv_type.
      IF ls_tooltip-value = is_cell-value.
        result = ls_tooltip-text.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD shown_fields.
* The exception column always comes first, also without a catalog entry.
    IF ms_layout-excp_fname IS NOT INITIAL.
      DATA(ls_exception) = VALUE #( mt_fieldcatalog[ fieldname = ms_layout-excp_fname ] DEFAULT VALUE #( fieldname = ms_layout-excp_fname ) ).
      ls_exception-coltext = 'Exception'.
      CLEAR: ls_exception-no_out, ls_exception-tech, ls_exception-do_sum, ls_exception-outputlen.
      APPEND ls_exception TO result.
    ENDIF.
    LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat) WHERE no_out IS INITIAL AND tech IS INITIAL AND fieldname <> ms_layout-excp_fname.
      APPEND ls_fieldcat TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD merge_cells.
* Sorted columns show a value once: a cell that repeats the one of the row
* shown above is merged with it, as long as the columns sorted before it repeat
* as well.
    IF ms_layout-no_merging = abap_false AND ms_row_above IS NOT INITIAL.
      LOOP AT mt_sort INTO DATA(ls_sort).
        READ TABLE ms_row_above-cells INTO DATA(ls_above) WITH KEY fieldname = ls_sort-fieldname.
        READ TABLE cs_row-cells ASSIGNING FIELD-SYMBOL(<ls_cell>) WITH KEY fieldname = ls_sort-fieldname.
        IF sy-subrc <> 0 OR <ls_cell>-value <> ls_above-value.
          EXIT.
        ENDIF.
        <ls_cell>-merged = xsdbool( <ls_cell>-editable = abap_false
          AND NOT line_exists( mt_fieldcatalog[ fieldname = ls_sort-fieldname no_merging = 'X' ] ) ).
      ENDLOOP.
    ENDIF.
    ms_row_above = cs_row.
  ENDMETHOD.

  METHOD apply_row_colors.
    FIELD-SYMBOLS <value> TYPE any.
    FIELD-SYMBOLS <color_rows> TYPE ANY TABLE.
    FIELD-SYMBOLS <color_row> TYPE any.

    IF ms_layout-info_fname IS NOT INITIAL.
      ASSIGN COMPONENT ms_layout-info_fname OF STRUCTURE is_source_row TO <value>.
      IF sy-subrc = 0.
        cs_row-color_code = <value>.
        cs_row-color_style = color_code_style( cs_row-color_code ).
      ENDIF.
    ENDIF.
    IF ms_layout-ctab_fname IS INITIAL.
      RETURN.
    ENDIF.
    ASSIGN COMPONENT ms_layout-ctab_fname OF STRUCTURE is_source_row TO <color_rows>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    LOOP AT <color_rows> ASSIGNING <color_row>.
      apply_cell_color(
        EXPORTING is_color_row = <color_row>
        CHANGING  ct_cells     = cs_row-cells ).
    ENDLOOP.
  ENDMETHOD.

  METHOD apply_cell_color.
    FIELD-SYMBOLS <fieldname> TYPE any.
    FIELD-SYMBOLS <color> TYPE any.
    FIELD-SYMBOLS <color_value> TYPE any.
    FIELD-SYMBOLS <cell> TYPE ty_html_cell.
    DATA lv_color TYPE i.
    DATA lv_intensity TYPE i.
    DATA lv_inverse TYPE i.

    ASSIGN COMPONENT 'FNAME' OF STRUCTURE is_color_row TO <fieldname>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    ASSIGN COMPONENT 'COLOR' OF STRUCTURE is_color_row TO <color>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    ASSIGN COMPONENT 'COL' OF STRUCTURE <color> TO <color_value>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lv_color = <color_value>.
    ASSIGN COMPONENT 'INT' OF STRUCTURE <color> TO <color_value>.
    IF sy-subrc = 0.
      lv_intensity = <color_value>.
    ENDIF.
    ASSIGN COMPONENT 'INV' OF STRUCTURE <color> TO <color_value>.
    IF sy-subrc = 0.
      lv_inverse = <color_value>.
    ENDIF.
* An entry without a field name colors the whole row.
    LOOP AT ct_cells ASSIGNING <cell>.
      IF <fieldname> IS NOT INITIAL AND <cell>-fieldname <> <fieldname>.
        CONTINUE.
      ENDIF.
      <cell>-color_code = |{ lv_color }{ lv_intensity }{ lv_inverse }|.
      <cell>-color_style = lvc_color_style(
        iv_color     = lv_color
        iv_intensity = lv_intensity
        iv_inverse   = lv_inverse ).
    ENDLOOP.
  ENDMETHOD.

  METHOD apply_row_styles.
    FIELD-SYMBOLS <style_rows> TYPE ANY TABLE.
    FIELD-SYMBOLS <style_row> TYPE any.

    IF ms_layout-stylefname IS INITIAL.
      RETURN.
    ENDIF.
    ASSIGN COMPONENT ms_layout-stylefname OF STRUCTURE is_source_row TO <style_rows>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    LOOP AT <style_rows> ASSIGNING <style_row>.
      apply_cell_style(
        EXPORTING is_style_row = <style_row>
        CHANGING  ct_cells     = cs_row-cells ).
    ENDLOOP.
  ENDMETHOD.

  METHOD apply_cell_style.
    FIELD-SYMBOLS <fieldname> TYPE any.
    FIELD-SYMBOLS <style_value> TYPE any.
    FIELD-SYMBOLS <cell> TYPE ty_html_cell.
    DATA lv_style TYPE x LENGTH 4.

    ASSIGN COMPONENT 'FIELDNAME' OF STRUCTURE is_style_row TO <fieldname>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    READ TABLE ct_cells ASSIGNING <cell> WITH KEY fieldname = <fieldname>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    ASSIGN COMPONENT 'STYLE' OF STRUCTURE is_style_row TO <style_value>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lv_style = <style_value>.
* Styles can be added up.
    IF has_style( iv_style = lv_style
                  iv_part  = mc_style_button ) = abap_true.
      <cell>-style_button = abap_true.
    ENDIF.
    IF has_style( iv_style = lv_style
                  iv_part  = mc_style_disabled ) = abap_true.
      <cell>-style_disabled = abap_true.
    ENDIF.
    IF has_style( iv_style = lv_style
                  iv_part  = mc_style_enabled ) = abap_true.
      <cell>-style_disabled = abap_false.
      <cell>-editable = xsdbool( mv_ready_for_input <> 0 ).
    ENDIF.
    IF has_style( iv_style = lv_style
                  iv_part  = mc_style_hotspot ) = abap_true.
      <cell>-hotspot = abap_true.
    ENDIF.
    IF has_style( iv_style = lv_style
                  iv_part  = mc_style_hotspot_no ) = abap_true.
      <cell>-hotspot = abap_false.
    ENDIF.
    IF has_style( iv_style = lv_style
                  iv_part  = mc_style_f4 ) = abap_true.
      <cell>-f4 = abap_true.
    ENDIF.
    IF has_style( iv_style = lv_style
                  iv_part  = mc_style_f4_no ) = abap_true.
      <cell>-f4 = abap_false.
    ENDIF.
  ENDMETHOD.

  METHOD receive_columns.
    LOOP AT it_values INTO DATA(ls_value) WHERE value IS NOT INITIAL.
      IF ls_value-name = 'order'.
        move_columns( ls_value-value ).
        result = abap_true.
      ELSEIF ls_value-name CP 'width:*' AND ls_value-value CO '0123456789'.
        DATA(ls_width) = VALUE ty_user_width( fieldname = substring_after( val = ls_value-name
                                                                           sub = ':' )
                                              pixels    = ls_value-value ).
        READ TABLE mt_fieldcatalog ASSIGNING FIELD-SYMBOL(<ls_fieldcat>) WITH KEY fieldname = ls_width-fieldname.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        DELETE mt_user_widths WHERE fieldname = ls_width-fieldname.
* A double click on the edge asks for the width the values need.
        <ls_fieldcat>-col_opt = xsdbool( ls_width-pixels = 0 ).
        IF ls_width-pixels > 0.
          <ls_fieldcat>-outputlen = nmax( val1 = 1
                                          val2 = ls_width-pixels DIV 8 ).
          ls_width-outputlen = <ls_fieldcat>-outputlen.
          APPEND ls_width TO mt_user_widths.
        ENDIF.
        result = abap_true.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD move_columns.
* The columns shown take the places of each other; hidden ones stay.
    DATA lt_names TYPE string_table.
    DATA lt_places TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    DATA(lt_old) = mt_fieldcatalog.
    SPLIT iv_order AT ',' INTO TABLE lt_names.
    LOOP AT lt_old INTO DATA(ls_old).
      IF line_exists( lt_names[ table_line = ls_old-fieldname ] ).
        APPEND sy-tabix TO lt_places.
      ENDIF.
    ENDLOOP.
    IF lines( lt_places ) <> lines( lt_names ).
      RETURN.
    ENDIF.
    LOOP AT lt_places INTO DATA(lv_place).
      DATA(lv_name) = lt_names[ sy-tabix ].
      DATA(ls_new) = lt_old[ fieldname = lv_name ].
      ls_new-col_pos = lt_old[ lv_place ]-col_pos.
      MODIFY mt_fieldcatalog FROM ls_new INDEX lv_place.
    ENDLOOP.
  ENDMETHOD.

  METHOD user_width.
    READ TABLE mt_user_widths INTO DATA(ls_width) WITH KEY fieldname = iv_fieldname.
    IF sy-subrc = 0 AND line_exists( mt_fieldcatalog[ fieldname = iv_fieldname outputlen = ls_width-outputlen col_opt = abap_false ] ).
      result = ls_width-pixels.
    ENDIF.
  ENDMETHOD.

  METHOD has_style.
    DATA lv_common TYPE x LENGTH 4.

    lv_common = iv_style BIT-AND iv_part.
    result = xsdbool( lv_common = iv_part ).
  ENDMETHOD.

  METHOD lvc_color_style.
    DATA lv_background TYPE string.
    DATA lv_foreground TYPE string.

    CASE iv_color.
      WHEN 0.
        lv_background = COND string( WHEN iv_intensity = 0 THEN '#edf5fb' ELSE '#d2dce5' ).
        lv_foreground = '#263b4d'.
      WHEN 1.
        lv_background = COND string( WHEN iv_intensity = 0 THEN '#d9e8f5' ELSE '#aac8de' ).
        lv_foreground = '#17415f'.
      WHEN 2.
        lv_background = COND string( WHEN iv_intensity = 0 THEN '#e6ecf1' ELSE '#cbd5de' ).
        lv_foreground = '#33414c'.
      WHEN 3.
        lv_background = COND string( WHEN iv_intensity = 0 THEN '#fff3c4' ELSE '#f2dc86' ).
        lv_foreground = '#634d00'.
      WHEN 4.
        lv_background = COND string( WHEN iv_intensity = 0 THEN '#ddf1f2' ELSE '#a8dadd' ).
        lv_foreground = '#14545a'.
      WHEN 5.
        lv_background = COND string( WHEN iv_intensity = 0 THEN '#e2f3e5' ELSE '#b9e0c1' ).
        lv_foreground = '#1d6136'.
      WHEN 6.
        lv_background = COND string( WHEN iv_intensity = 0 THEN '#fbe1de' ELSE '#f0b9b3' ).
        lv_foreground = '#8d231b'.
      WHEN 7.
        lv_background = COND string( WHEN iv_intensity = 0 THEN '#fbead6' ELSE '#f0d0a7' ).
        lv_foreground = '#73410a'.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    IF iv_inverse <> 0.
      result = |color:{ lv_foreground }|.
    ELSE.
      result = |background-color:{ lv_background };color:{ lv_foreground }|.
    ENDIF.
  ENDMETHOD.

  METHOD color_code_style.
    DATA lv_code TYPE string.

    lv_code = iv_code.
    SHIFT lv_code RIGHT DELETING TRAILING space.
    IF strlen( lv_code ) < 4 OR lv_code+0(1) <> 'C'
        OR lv_code+1(1) CN `01234567`
        OR lv_code+2(1) CN `01`
        OR lv_code+3(1) CN `01`.
      RETURN.
    ENDIF.
    result = lvc_color_style(
      iv_color     = CONV i( lv_code+1(1) )
      iv_intensity = CONV i( lv_code+2(1) )
      iv_inverse   = CONV i( lv_code+3(1) ) ).
  ENDMETHOD.

  METHOD alv_led_html.
    result = COND #(
      WHEN iv_value = '1' THEN alv_icon_html( '@5C@' )
      WHEN iv_value = '2' THEN alv_icon_html( '@5D@' )
      WHEN iv_value = '3' THEN alv_icon_html( '@5B@' )
      ELSE zcl_gg_gui_runtime=>escape_html( iv_value ) ).
  ENDMETHOD.

  METHOD alv_icon_html.
    DATA(ls_icon) = zcl_gg_host_icons=>resolve( iv_code ).
    IF ls_icon-symbol IS INITIAL OR iv_code NP '@*'.
      result = |<span class="gg-alv-icon" role="img" aria-label="ALV icon">{ zcl_gg_gui_runtime=>escape_html( iv_code ) }</span>|.
      RETURN.
    ENDIF.
    DATA(lv_label) = COND string( WHEN ls_icon-label IS INITIAL THEN iv_code ELSE ls_icon-label ).
    result = |<span class="gg-alv-icon" role="img" aria-label="{ zcl_gg_gui_runtime=>escape_html( lv_label ) }" style="display:inline-flex;align-items:center;font-size:16px">|
             && |{ zcl_gg_host_icons=>icon( iv_name = iv_code ) }</span>|.
  ENDMETHOD.

  METHOD alv_light_html.
    DATA lv_code TYPE string.
    DATA lv_label TYPE string.

    CASE iv_value.
      WHEN '1'.
        lv_code = '@0A@'.
        lv_label = 'Red traffic light'.
      WHEN '2'.
        lv_code = '@09@'.
        lv_label = 'Yellow traffic light'.
      WHEN '3'.
        lv_code = '@08@'.
        lv_label = 'Green traffic light'.
      WHEN OTHERS.
        result = zcl_gg_gui_runtime=>escape_html( iv_value ).
        RETURN.
    ENDCASE.
    result = |<span class="gg-alv-light" role="img" aria-label="{ lv_label }" data-light="{ iv_value }" style="display:inline-flex;align-items:center;font-size:16px">{ zcl_gg_host_icons=>icon( iv_name = lv_code ) }|
             && |</span>|.
  ENDMETHOD.

  METHOD alv_symbol_html.
    CASE iv_value.
      WHEN '+'.
        result = '<span class="gg-alv-symbol gg-alv-symbol-positive" role="img" aria-label="Positive symbol">&#x25C6;</span>'.
      WHEN '-'.
        result = '<span class="gg-alv-symbol gg-alv-symbol-negative" role="img" aria-label="Negative symbol">&#x25AF;</span>'.
      WHEN OTHERS.
        result = |<span class="gg-alv-symbol" role="img" aria-label="{ zcl_gg_gui_runtime=>escape_html( iv_value ) }">{ zcl_gg_gui_runtime=>escape_html( iv_value ) }</span>|.
    ENDCASE.
  ENDMETHOD.

  METHOD set_table_for_first_display.
    CLEAR mt_fieldcatalog.
    IF is_layout IS SUPPLIED.
      ms_layout = is_layout.
    ENDIF.
    IF it_fieldcatalog IS SUPPLIED.
      mt_fieldcatalog = it_fieldcatalog.
      SORT mt_fieldcatalog STABLE BY col_pos.
    ENDIF.
    IF it_sort IS SUPPLIED.
      mt_sort = it_sort.
      SORT mt_sort BY spos.
    ENDIF.
    IF it_filter IS SUPPLIED.
      mt_filter = it_filter.
    ENDIF.
    IF it_toolbar_excluding IS SUPPLIED.
      mt_toolbar_excluding = it_toolbar_excluding.
    ENDIF.
    IF it_special_groups IS SUPPLIED.
      mt_special_groups = it_special_groups.
    ENDIF.
    IF it_hyperlink IS SUPPLIED.
      mt_hyperlinks = it_hyperlink.
    ENDIF.
    IF it_except_qinfo IS SUPPLIED.
      mt_tooltips = it_except_qinfo.
    ENDIF.
    GET REFERENCE OF it_outtab INTO mt_outtab.
* A grid with a variant key starts with the layout the program names, or with
* the default layout of the key.
    ms_variant = is_variant.
    mv_variant_save = i_save.
    mv_variant_default = i_default.
    IF ms_variant-report IS NOT INITIAL.
      DATA(ls_initial) = COND zcl_gg_alv_layouts=>ty_layout(
        WHEN ms_variant-variant IS NOT INITIAL THEN zcl_gg_alv_layouts=>read_layout( ms_variant )
        WHEN i_default = abap_true THEN zcl_gg_alv_layouts=>read_default_layout( ms_variant ) ).
      IF ls_initial-variant IS NOT INITIAL.
        apply_layout( ls_initial ).
      ENDIF.
    ENDIF.
    mt_toolbar_base = mt_toolbar.
    build_toolbar( abap_false ).
    build_rows( ).
    cl_gui_control=>set_html(
      control = me
      html    = render_model( ) ).
  ENDMETHOD.

  METHOD build_rows.
    FIELD-SYMBOLS <outtab> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row> TYPE any.
    FIELD-SYMBOLS <component> TYPE any.
    DATA ls_row TYPE ty_html_row.
    DATA ls_cell TYPE ty_html_cell.
    DATA ls_fieldcat TYPE lvc_s_fcat.
    DATA lv_has_component TYPE abap_bool.

* The grid shows the program's output table; set_table_for_first_display and
* refresh_table_display read it again.
    CLEAR: mt_html_rows, mt_source_rows.
    IF mt_outtab IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mt_outtab->* TO <outtab>.
* A catalog entry without an internal type takes the type of the output
* table's field.
    READ TABLE <outtab> ASSIGNING <row> INDEX 1.
    IF sy-subrc = 0.
      LOOP AT mt_fieldcatalog ASSIGNING FIELD-SYMBOL(<ls_typed>) WHERE inttype IS INITIAL.
        ASSIGN COMPONENT <ls_typed>-fieldname OF STRUCTURE <row> TO <component>.
        IF sy-subrc = 0.
          DESCRIBE FIELD <component> TYPE <ls_typed>-inttype.
        ENDIF.
      ENDLOOP.
    ENDIF.
    DATA(lt_shown) = shown_fields( ).
    LOOP AT <outtab> ASSIGNING <row>.
      ls_row = VALUE #( index = sy-tabix ).
      IF mt_fieldcatalog IS INITIAL.
        APPEND VALUE #( fieldname = `VALUE`
                        text      = |{ <row> }| ) TO ls_row-cells.
      ELSE.
        lv_has_component = abap_false.
        LOOP AT lt_shown INTO ls_fieldcat.
          IF ls_fieldcat-no_out IS INITIAL AND ls_fieldcat-tech IS INITIAL.
            ASSIGN COMPONENT ls_fieldcat-fieldname OF STRUCTURE <row> TO <component>.
            IF sy-subrc = 0.
              ls_fieldcat = row_fieldcat( is_fieldcat = ls_fieldcat
                                          is_row      = <row> ).
              ls_cell = build_cell( is_fieldcat = ls_fieldcat
                                    iv_value    = |{ <component> }| ).
              ls_cell-dropdown = dropdown_handle( is_fieldcat = ls_fieldcat
                                                  is_row      = <row> ).
              ls_cell-text = alias_text( ls_cell ).
              ls_cell-tooltip = cell_tooltip( ls_cell ).
              row_link( EXPORTING is_fieldcat = ls_fieldcat
                                  is_row      = <row>
                        CHANGING  cs_cell     = ls_cell ).
              APPEND ls_cell TO ls_row-cells.
              lv_has_component = abap_true.
            ENDIF.
          ENDIF.
        ENDLOOP.
        IF lv_has_component = abap_false.
* No component of the row matched the catalogue, so the row is rendered as a
* single cell described by the first field.
          READ TABLE mt_fieldcatalog INTO ls_fieldcat INDEX 1.
          IF sy-subrc = 0.
            ls_cell = build_cell( is_fieldcat = ls_fieldcat
                                  iv_value    = |{ <row> }| ).
            APPEND ls_cell TO ls_row-cells.
          ENDIF.
        ENDIF.
      ENDIF.
* A changed cell shows the user's value until the program takes it over.
      LOOP AT mt_frontend_cells INTO DATA(ls_frontend_cell) WHERE row_id = ls_row-index.
        READ TABLE ls_row-cells ASSIGNING FIELD-SYMBOL(<ls_pending>)
          WITH KEY fieldname = ls_frontend_cell-fieldname.
        IF sy-subrc = 0.
          ls_fieldcat = row_fieldcat( is_fieldcat = mt_fieldcatalog[ fieldname = ls_frontend_cell-fieldname ]
                                      is_row      = <row> ).
          <ls_pending>-value = ls_frontend_cell-value.
          <ls_pending>-text = cl_gui_control=>format_field_value( iv_value    = CONV string( ls_frontend_cell-value )
                                                                  is_fieldcat = ls_fieldcat ).
        ENDIF.
      ENDLOOP.
      LOOP AT mt_changed_styles INTO DATA(ls_style) WHERE row_id = ls_row-index.
        apply_cell_style(
          EXPORTING is_style_row = ls_style
          CHANGING  ct_cells     = ls_row-cells ).
      ENDLOOP.
* A cell the program changed in the grid alone.
      LOOP AT mt_delta_cells INTO DATA(ls_delta_cell) WHERE row_id = ls_row-index.
        READ TABLE ls_row-cells ASSIGNING <ls_pending> WITH KEY fieldname = ls_delta_cell-fieldname.
        IF sy-subrc = 0.
          ls_fieldcat = row_fieldcat( is_fieldcat = mt_fieldcatalog[ fieldname = ls_delta_cell-fieldname ]
                                      is_row      = <row> ).
          <ls_pending>-value = ls_delta_cell-value.
          <ls_pending>-text = cl_gui_control=>format_field_value( iv_value    = CONV string( ls_delta_cell-value )
                                                                  is_fieldcat = ls_fieldcat ).
        ENDIF.
      ENDLOOP.
      apply_row_display(
        EXPORTING is_source_row = <row>
        CHANGING  cs_row        = ls_row ).
      APPEND ls_row TO mt_html_rows.
    ENDLOOP.
    mt_source_rows = mt_html_rows.
    apply_criteria( ).
  ENDMETHOD.

  METHOD render_cell.
    DATA(lv_cell_state_class) = cl_gui_control=>state_class(
      iv_subtotal = is_cell-subtotal
      iv_hotspot  = is_cell-hotspot
      iv_readonly = xsdbool( is_cell-editable = abap_false ) ).
    DATA(lv_bad) = xsdbool( line_exists( mt_protocol[ row_id = is_row-index fieldname = is_cell-fieldname msgty = 'E' ] ) ).
    IF lv_bad = abap_true.
      lv_cell_state_class = lv_cell_state_class && ' gg-state-error'.
    ENDIF.
    IF line_exists( mt_selected_columns[ fieldname = is_cell-fieldname ] )
        OR line_exists( mt_selected_cells[ row_id-index = is_row-index col_id-fieldname = is_cell-fieldname ] ).
      lv_cell_state_class = lv_cell_state_class && ' gg-state-selected'.
    ENDIF.
    IF ms_current_row-index = is_row-index AND ms_current_col-fieldname = is_cell-fieldname.
      lv_cell_state_class = lv_cell_state_class && ' gg-state-current'.
    ENDIF.
    DATA(lv_cell_color_style) = is_cell-color_style.
    DATA(lv_cell_color_code) = is_cell-color_code.
    IF lv_cell_color_style IS INITIAL AND is_cell-emphasize IS NOT INITIAL.
      lv_cell_color_style = color_code_style( is_cell-emphasize ).
      lv_cell_color_code = is_cell-emphasize.
    ENDIF.
    IF lv_cell_color_style IS INITIAL.
      lv_cell_color_style = is_row-color_style.
      lv_cell_color_code = is_row-color_code.
    ENDIF.
    DATA(lv_disabled_class) = COND string(
      WHEN is_cell-style_disabled = abap_true THEN ` gg-state-disabled` ELSE `` ).
    DATA(lv_lvc_style) = COND string(
      WHEN is_cell-style_button = abap_true THEN `button`
      WHEN is_cell-style_disabled = abap_true THEN `disabled`
      ELSE `standard` ).
    DATA(lv_cell_content) = render_cell_content(
      iv_row_index = is_row-index
      is_cell      = is_cell ).
    IF control_id IS NOT INITIAL.
      DATA(lv_double_click) = | data-gg-dblclick-event="{ frontend_event_value(
        event  = 'DOUBLE_CLICK'
        params = VALUE #( ( |{ is_row-index }| ) ( CONV string( is_cell-fieldname ) ) ) ) }"|.
    ENDIF.
    DATA(lv_context) = COND string( WHEN control_id IS NOT INITIAL THEN
      | data-gg-context-event="{ frontend_event_value( event  = 'CONTEXT'
                                                       params = VALUE #( ( |{ is_row-index }| ) ( CONV string( is_cell-fieldname ) ) ) ) }"| ).
    IF is_cell-f4 = abap_true AND control_id IS NOT INITIAL.
      DATA(lv_f4_attributes) = submit_attributes(
        iv_event  = 'F4'
        iv_param1 = |{ is_row-index }|
        iv_param2 = CONV string( is_cell-fieldname ) ).
      lv_cell_content = lv_cell_content && |<button type="submit" class="gg-help-button" aria-label="Value help { zcl_gg_gui_runtime=>escape_html( CONV string( is_cell-fieldname ) ) }" { lv_f4_attributes }>...</button>|.
    ENDIF.
    DATA(lv_user_width) = user_width( is_cell-fieldname ).
    DATA(lv_max_width) = COND string( WHEN lv_user_width > 0 THEN |max-width:{ lv_user_width }px;| ).
    DATA(lv_select_text) = COND string( WHEN mv_select_text = abap_true AND lv_cell_state_class CS 'gg-state-current' THEN ` data-gg-select-text` ).
    result = |<td{ lv_double_click }{ lv_context }{ lv_select_text }{ COND string( WHEN lv_bad = abap_true THEN ` aria-invalid="true"` ) } class="gg-grid-cell { lv_cell_state_class } |
             && |{ is_cell-type_class }{ COND string( WHEN is_cell-key = abap_true THEN ` gg-grid-key` ) }{ COND string( WHEN is_cell-merged = abap_true THEN ` gg-alv-merged` ) }{ lv_disabled_class }" |
             && |{ COND string( WHEN is_cell-tooltip IS NOT INITIAL THEN |title="{ zcl_gg_gui_runtime=>escape_html( is_cell-tooltip ) }" | ) }|
             && |data-subtotal="{ COND string( WHEN is_cell-subtotal = abap_true THEN 'true' ELSE 'false' ) }" data-emphasize="{ zcl_gg_gui_runtime=>escape_html( is_cell-emphasize ) }" |
             && |data-lvc-color="{ zcl_gg_gui_runtime=>escape_html( lv_cell_color_code ) }" data-lvc-style="{ lv_lvc_style }" style="{ lv_max_width }{ lv_cell_color_style }|
             && |"{ COND string( WHEN is_cell-f4 = abap_true THEN ` data-f4="true"` ELSE `` ) } data-fieldname="{ zcl_gg_gui_runtime=>escape_html( CONV string( is_cell-fieldname ) ) }">{ lv_cell_content }</td>|.
  ENDMETHOD.

  METHOD dropdown_entries.
* Entries with an alias show a text for the internal value of the field.
    LOOP AT mt_drop_down_alias INTO DATA(ls_alias) WHERE handle = iv_handle.
      APPEND VALUE #( name  = ls_alias-int_value
                      value = ls_alias-value ) TO result.
    ENDLOOP.
    IF result IS NOT INITIAL.
      RETURN.
    ENDIF.
    LOOP AT mt_drop_down INTO DATA(ls_drop) WHERE handle = iv_handle.
      APPEND VALUE #( name  = ls_drop-value
                      value = ls_drop-value ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD dropdown_handle.
* The rows can choose their own list through a field with its handle.
    FIELD-SYMBOLS <handle> TYPE any.

    result = is_fieldcat-drdn_hndl.
    IF is_fieldcat-drdn_field IS INITIAL.
      RETURN.
    ENDIF.
    ASSIGN COMPONENT is_fieldcat-drdn_field OF STRUCTURE is_row TO <handle>.
    IF sy-subrc = 0.
      result = <handle>.
    ENDIF.
  ENDMETHOD.

  METHOD alias_text.
    READ TABLE mt_drop_down_alias INTO DATA(ls_alias) WITH KEY handle    = is_cell-dropdown
                                                               int_value = is_cell-value.
    result = COND #( WHEN sy-subrc = 0 AND is_cell-dropdown > 0 THEN ls_alias-value ELSE is_cell-text ).
  ENDMETHOD.

  METHOD render_dropdown.
    DATA(lv_disabled) = COND string( WHEN is_cell-style_disabled = abap_true THEN ` disabled aria-disabled="true"` ).
    LOOP AT dropdown_entries( is_cell-dropdown ) INTO DATA(ls_entry).
      result = result
               && |<option value="{ zcl_gg_gui_runtime=>escape_html( ls_entry-name ) }"{ COND string( WHEN ls_entry-name = is_cell-value THEN ` selected` ) }>|
               && |{ zcl_gg_gui_runtime=>escape_html( ls_entry-value ) }</option>|.
    ENDLOOP.
    result = |<select name="{ iv_name }" aria-label="{ zcl_gg_gui_runtime=>escape_html( CONV string( is_cell-fieldname ) ) } row { iv_row_index }"{ lv_disabled }>{ result }</select>|.
  ENDMETHOD.

  METHOD render_cell_content.
    DATA(lv_name) = cell_name( iv_row_index = iv_row_index
                               iv_fieldname = is_cell-fieldname ).
    DATA(lv_row_text) = |{ iv_row_index }|.
    DATA(lv_fieldname) = CONV string( is_cell-fieldname ).
    IF is_cell-dropdown > 0 AND is_cell-editable = abap_true.
      result = render_dropdown( iv_name      = lv_name
                                iv_row_index = iv_row_index
                                is_cell      = is_cell ).
    ELSEIF is_cell-href IS NOT INITIAL AND is_cell-editable = abap_false.
      result = |<a class="gg-alv-link" href="{ zcl_gg_gui_runtime=>escape_html( is_cell-href ) }" target="_blank" rel="noopener noreferrer">{ zcl_gg_gui_runtime=>escape_html( is_cell-text ) }</a>|.
    ELSEIF is_cell-checkbox = abap_true AND is_cell-hotspot = abap_true AND control_id IS NOT INITIAL.
* A click on the box raises the hotspot event; the program changes the value.
      DATA(lv_box) = submit_attributes( iv_event  = 'HOTSPOT'
                                        iv_param1 = lv_row_text
                                        iv_param2 = lv_fieldname ).
      DATA(lv_checked) = xsdbool( is_cell-text = 'X' OR is_cell-text = '1' ).
      result = |<button type="submit" class="gg-alv-hotspot gg-alv-box" role="checkbox" aria-checked="{ COND string( WHEN lv_checked = abap_true THEN `true` ELSE `false` ) }" |
               && |aria-label="{ zcl_gg_gui_runtime=>escape_html( lv_fieldname ) } row { iv_row_index }" { lv_box }>{ COND string( WHEN lv_checked = abap_true THEN `&#10003;` ) }</button>|.
    ELSEIF is_cell-checkbox = abap_true.
      DATA(lv_locked) = xsdbool( is_cell-editable = abap_false OR is_cell-style_disabled = abap_true ).
* An empty box posts nothing by itself, so a hidden field stands in for it.
      IF control_id IS NOT INITIAL AND lv_locked = abap_false.
        result = |<input type="hidden" name="{ lv_name }" value="">|.
      ENDIF.
      result = |{ result }<input type="checkbox" value="X" name="{ lv_name }" aria-label="{ zcl_gg_gui_runtime=>escape_html( CONV string( is_cell-fieldname ) ) } row { iv_row_index }|
               && |"{ COND string( WHEN is_cell-text = 'X' OR is_cell-text = '1' THEN ` checked` ELSE `` ) }{ COND string( WHEN lv_locked = abap_true THEN ` disabled aria-disabled="true"` ELSE `` ) }>|.
    ELSEIF is_cell-editable = abap_true.
      result = |<input type="text" size="1" name="{ lv_name }" value="{ zcl_gg_gui_runtime=>escape_html( is_cell-text ) }"|
               && | aria-label="{ zcl_gg_gui_runtime=>escape_html( CONV string( is_cell-fieldname ) ) } row { iv_row_index }|
               && |"{ COND string( WHEN is_cell-style_disabled = abap_true THEN ` disabled aria-disabled="true"` ELSE `` ) }>|.
    ELSEIF is_cell-style_button = abap_true.
      DATA(lv_button_type) = COND string( WHEN control_id IS INITIAL THEN 'type="button"' ).
      IF control_id IS NOT INITIAL.
        lv_button_type = |type="submit" { submit_attributes( iv_event  = 'BUTTON_CLICK'
                                                             iv_param1 = lv_row_text
                                                             iv_param2 = lv_fieldname ) }|.
      ENDIF.
      result = |<button { lv_button_type } class="gg-alv-style-button" aria-label="{ zcl_gg_gui_runtime=>escape_html( CONV string( is_cell-fieldname ) ) } row { iv_row_index }" style="background:#fff2a8;border:1px |
               && |solid #bca848;padding:2px 10px;color:#25384a;border-radius:2px">{ zcl_gg_gui_runtime=>escape_html( is_cell-text ) }</button>|.
    ELSEIF is_cell-hotspot = abap_true AND control_id IS NOT INITIAL.
      DATA(lv_hotspot) = submit_attributes( iv_event  = 'HOTSPOT'
                                            iv_param1 = lv_row_text
                                            iv_param2 = lv_fieldname ).
      result = |<button type="submit" class="gg-alv-hotspot" { lv_hotspot }>{ zcl_gg_gui_runtime=>escape_html( is_cell-text ) }</button>|.
    ELSEIF is_cell-hotspot = abap_true.
      result = |<button type="submit" name="gg_action" value="COMMAND:ALV-HOTSPOT-{ iv_row_index }-{ zcl_gg_gui_runtime=>escape_html( CONV string( is_cell-fieldname ) ) }">|
               && |{ zcl_gg_gui_runtime=>escape_html( is_cell-text ) }</button>|.
    ELSEIF is_cell-exception_light = abap_true.
      result = alv_light_html( is_cell-text ).
      IF ms_layout-excp_led = abap_true.
        result = alv_led_html( is_cell-text ).
      ENDIF.
    ELSEIF is_cell-icon = abap_true.
      result = alv_icon_html( is_cell-text ).
    ELSEIF is_cell-symbol = abap_true.
      result = alv_symbol_html( is_cell-text ).
    ELSE.
      result = zcl_gg_gui_runtime=>escape_html( is_cell-text ).
    ENDIF.
  ENDMETHOD.

  METHOD render_aggregate_row.
    DATA lv_line TYPE i.
    DATA lv_value TYPE string.
    DATA lv_unit TYPE string.
    DATA lv_button TYPE string.
    DATA lv_marks TYPE string.
    DATA lv_attributes TYPE string.

    DATA(lv_is_subtotal) = xsdbool( iv_level > 0 ).
    DATA(lt_fields) = shown_fields( ).
* A total over several currencies or units has a line for each of them.
    DATA(lv_lines) = 1.
    IF ms_layout-no_utsplit IS INITIAL.
      LOOP AT lt_fields INTO DATA(ls_summed) WHERE do_sum IS NOT INITIAL.
        lv_lines = nmax( val1 = lv_lines
                         val2 = lines( units( it_rows  = it_rows
                                              iv_field = unit_field( ls_summed ) ) ) ).
      ENDLOOP.
    ENDIF.
* The marks at a total tell its level: one for the innermost subtotal.
    IF ms_layout-no_totarr IS INITIAL.
      lv_marks = repeat( val = `&#9642;`
                         occ = lines( subtotal_levels( ) ) - iv_level + 1 ).
      lv_marks = | data-gg-marks="{ lv_marks }"|.
    ENDIF.
    DATA(lv_state_class) = cl_gui_control=>state_class( iv_total    = xsdbool( lv_is_subtotal = abap_false )
                                                        iv_subtotal = lv_is_subtotal ).
    IF lv_is_subtotal = abap_true.
      lv_attributes = |class="gg-grid-subtotal gg-state-subtotal" data-subtotal-level="{ iv_level }" data-subtotal-field="{ zcl_gg_gui_runtime=>escape_html( CONV string( is_level-fieldname ) ) }" |
                   && |data-subtotal-value="{ zcl_gg_gui_runtime=>escape_html( is_group-text ) }"|.
    ELSE.
      lv_attributes = `class="gg-grid-total gg-state-total"`.
    ENDIF.
    IF lv_is_subtotal = abap_true AND ms_layout-no_totexp IS INITIAL AND control_id IS NOT INITIAL.
      DATA(lv_label) = COND string( WHEN is_group-collapsed = abap_true THEN `Expand` ELSE `Collapse` ).
      lv_button = |<button type="submit" class="gg-alv-group" aria-expanded="{ COND string( WHEN is_group-collapsed = abap_true THEN `false` ELSE `true` ) }" |
               && |aria-label="{ lv_label } { zcl_gg_gui_runtime=>escape_html( is_group-text ) }" { submit_attributes( iv_event  = 'SUBTOTAL'
                                                                                                                       iv_param1 = is_group-path ) }></button>|.
    ENDIF.
    DO lv_lines TIMES.
      lv_line = sy-index.
      result = |{ result }<tr { lv_attributes }>|.
      IF row_marks( ) = abap_true.
        result = |{ result }<th scope="row"><span class="gg-sr-only">{ COND string( WHEN lv_is_subtotal = abap_true THEN `Subtotal` ELSE `Total` ) }</span></th>|.
      ENDIF.
      LOOP AT lt_fields INTO DATA(ls_fieldcat).
        CLEAR: lv_value, lv_unit.
        IF lv_is_subtotal = abap_true AND ls_fieldcat-fieldname = is_level-fieldname.
          IF lv_line = 1.
            lv_value = subtotal_text_of( is_group = is_group
                                         is_level = is_level
                                         iv_level = iv_level ).
          ENDIF.
        ELSEIF ls_fieldcat-fieldname = ms_layout-countfname.
* The count column shows how many entries went into the total.
          lv_value = COND #( WHEN lv_line = 1 THEN |{ lines( it_rows ) }| ).
        ELSEIF ls_fieldcat-do_sum IS NOT INITIAL.
          DATA(lt_units) = units( it_rows  = it_rows
                                  iv_field = unit_field( ls_fieldcat ) ).
          IF lv_lines > 1.
            lv_unit = VALUE #( lt_units[ lv_line ] OPTIONAL ).
          ENDIF.
          IF lv_line = 1 OR lv_unit IS NOT INITIAL.
            aggregate( EXPORTING it_rows     = it_rows
                                 is_fieldcat = ls_fieldcat
                                 iv_unit     = lv_unit
                       IMPORTING ev_total    = DATA(lv_total)
                                 ev_sample   = DATA(lv_sample) ).
            DATA(lv_decimals) = COND i( WHEN ls_fieldcat-qfieldname IS NOT INITIAL THEN 0
                                        WHEN ls_fieldcat-decimals_o IS NOT INITIAL THEN ls_fieldcat-decimals_o
                                        ELSE -1 ).
            DATA(lv_currency) = COND string( WHEN ls_fieldcat-cfieldname IS INITIAL THEN ls_fieldcat-currency
                                             ELSE VALUE #( lt_units[ lv_line ] OPTIONAL ) ).
            IF lv_currency IS NOT INITIAL AND ls_fieldcat-inttype = 'P'.
* An amount has the decimals of its currency.
              ls_fieldcat-currency = lv_currency.
              CLEAR ls_fieldcat-no_zero.
              lv_value = cl_gui_control=>format_field_value( iv_value    = cl_gui_control=>format_total_value( iv_value  = lv_total
                                                                                                               iv_sample = lv_sample )
                                                             is_fieldcat = ls_fieldcat ).
            ELSE.
              lv_value = cl_gui_control=>group_number( cl_gui_control=>format_total_value( iv_value    = lv_total
                                                                                           iv_decimals = lv_decimals
                                                                                           iv_sample   = lv_sample ) ).
            ENDIF.
          ENDIF.
        ELSE.
* The column of the currency or unit names the one of the line.
          LOOP AT lt_fields TRANSPORTING NO FIELDS
              WHERE do_sum IS NOT INITIAL AND ( cfieldname = ls_fieldcat-fieldname OR qfieldname = ls_fieldcat-fieldname ).
            lt_units = units( it_rows  = it_rows
                              iv_field = ls_fieldcat-fieldname ).
            IF lines( lt_units ) = 1 OR lv_lines > 1.
              lv_value = VALUE #( lt_units[ lv_line ] OPTIONAL ).
            ENDIF.
            EXIT.
          ENDLOOP.
        ENDIF.
        result = |{ result }<td class="gg-grid-cell { lv_state_class } { type_class( ls_fieldcat ) } gg-grid-total-cell" |
              && |data-subtotal="{ COND string( WHEN lv_is_subtotal = abap_true THEN `true` ELSE `false` ) }"|
              && |{ COND string( WHEN ls_fieldcat-do_sum IS NOT INITIAL AND lv_value IS NOT INITIAL THEN lv_marks ) }|
              && | data-fieldname="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_fieldcat-fieldname ) ) }">|
              && |{ COND string( WHEN lv_is_subtotal = abap_true AND lv_line = 1 AND ls_fieldcat-fieldname = is_level-fieldname THEN lv_button ) }|
              && |{ zcl_gg_gui_runtime=>escape_html( lv_value ) }</td>|.
      ENDLOOP.
      result = |{ result }</tr>|.
    ENDDO.
  ENDMETHOD.

  METHOD is_function_offered.
    result = xsdbool( NOT line_exists( mt_toolbar_excluding[ table_line = iv_function ] )
      AND NOT ( iv_function = mc_fc_print AND line_exists( mt_toolbar_excluding[ table_line = mc_fc_print_back ] ) )
      AND NOT ( iv_function = mc_fc_load_variant AND ms_variant-report IS INITIAL )
      AND NOT ( ( iv_function = mc_fc_save_variant OR iv_function = mc_fc_maintain_variant )
        AND ( ms_variant-report IS INITIAL OR mv_variant_save IS INITIAL ) ) ).
  ENDMETHOD.

  METHOD standard_menu.
    DATA lt_items TYPE ttb_button.

    CASE iv_function.
      WHEN mc_mb_filter.
        lt_items = VALUE #(
          ( function = mc_fc_filter text = 'Set Filter...' )
          ( function = mc_fc_delete_filter text = 'Delete Filter' disabled = xsdbool( mt_filter IS INITIAL ) ) ).
      WHEN mc_mb_sum.
        lt_items = VALUE #(
          ( function = mc_fc_sum text = 'Total' )
          ( function = mc_fc_average text = 'Mean Value' )
          ( function = mc_fc_minimum text = 'Minimum' )
          ( function = mc_fc_maximum text = 'Maximum' ) ).
      WHEN mc_mb_subtot.
        lt_items = VALUE #(
          ( function = mc_fc_subtot text = 'Subtotals' )
          ( function = mc_fc_auf text = 'Drilldown Total Level' disabled = xsdbool( subtotal_levels( ) IS INITIAL ) ) ).
      WHEN mc_mb_export.
        lt_items = VALUE #(
          ( function = mc_fc_call_xxl text = 'Spreadsheet' )
          ( function = mc_fc_pc_file text = 'Local File' )
          ( function = mc_fc_html text = 'HTML download' ) ).
      WHEN mc_mb_view.
* The list output shows the rows as an ABAP list; the grid view returns.
        lt_items = VALUE #(
          ( function = mc_fc_print_prev text = 'List Output' disabled = mv_list_output )
          ( function = mc_fc_view_grid text = 'Grid' disabled = xsdbool( mv_list_output = abap_false ) ) ).
      WHEN mc_mb_variant.
        lt_items = VALUE #(
          ( function = mc_fc_current_variant text = 'Change Layout...' )
          ( function = mc_fc_load_variant text = 'Choose Layout...' )
          ( function = mc_fc_save_variant text = 'Save Layout...' )
          ( function = mc_fc_maintain_variant text = 'Manage Layouts...' ) ).
    ENDCASE.
    LOOP AT lt_items INTO DATA(ls_item).
      IF is_function_offered( ls_item-function ) = abap_true.
        IF line_exists( mt_disabled_functions[ table_line = ls_item-function ] ).
          ls_item-disabled = abap_true.
        ENDIF.
        APPEND ls_item TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD is_popup.
* A SALV popup shows its list in a dialog box, with the functions at its foot.
    result = xsdbool( parent IS BOUND ).
  ENDMETHOD.

  METHOD is_function_disabled.
    IF line_exists( mt_disabled_functions[ table_line = iv_function ] ).
      result = abap_true.
      RETURN.
    ENDIF.
    result = SWITCH #( iv_function
      WHEN mc_fc_delete_filter THEN xsdbool( mt_filter IS INITIAL )
      WHEN mc_fc_subtot THEN xsdbool( has_totals( ) = abap_false )
      WHEN mc_fc_auf THEN xsdbool( has_totals( ) = abap_false OR subtotal_levels( ) IS INITIAL )
      WHEN mc_fc_find_more THEN xsdbool( search_dialog( )->has_term( ) = abap_false ) ).
  ENDMETHOD.

  METHOD add_screen_function.
    IF iv_function <> mc_fc_separator AND is_function_offered( iv_function ) = abap_false.
      RETURN.
    ENDIF.
    SPLIT iv_place AT '/' INTO DATA(lv_menu) DATA(lv_submenu).
    APPEND VALUE #( menu    = lv_menu
                    submenu = lv_submenu
                    text    = iv_text
                    key     = iv_key ) TO ct_functions ASSIGNING FIELD-SYMBOL(<function>).
    IF iv_function = mc_fc_separator.
      RETURN.
    ENDIF.
    <function>-ucomm = iv_function.
    <function>-disabled = is_function_disabled( iv_function ).
    <function>-event = |{ control_id }\|FUNCTION\|{ iv_function }|.
    IF is_browser_function( iv_function ) = abap_true.
      <function>-command = iv_function.
    ENDIF.
  ENDMETHOD.

  METHOD is_program_function.
    result = xsdbool( line_exists( mt_toolbar[ function = iv_function ] )
      OR line_exists( mt_toolbar_left[ function = iv_function ] )
      OR line_exists( mt_menu_fcodes[ table_line = iv_function ] )
      OR line_exists( mt_status_fcodes[ table_line = iv_function ] ) ).
  ENDMETHOD.

  METHOD has_own_status.
    result = xsdbool( own_status( ) IS NOT INITIAL ).
  ENDMETHOD.

  METHOD screen_status.
* The status of the program, usually a copy of the ALV status with functions
* added. The functions of the ALV run in the grid, the ones the list does not
* have are left out, and the rest goes to the program.
    DATA lv_function TYPE ui_func.
    DATA lr_status TYPE REF TO zif_gg_session_types_v1=>ty_gui_status.

    IF has_own_status( ) = abap_false.
      RETURN.
    ENDIF.
    DATA(ls_status) = own_status( ).
    CLEAR mt_status_fcodes.
    DATA(lt_active) = ls_status-active_ucomm.
    LOOP AT lt_active INTO DATA(lv_ucomm).
      IF lv_ucomm = c_leave_back OR lv_ucomm = c_leave_exit OR lv_ucomm = c_leave_cancel.
        CONTINUE.
      ENDIF.
      lv_function = list_function( lv_ucomm ).
      IF lv_function IS INITIAL AND is_foreign_function( lv_ucomm ) = abap_false.
        lv_function = lv_ucomm.
        APPEND lv_function TO mt_status_fcodes.
      ELSEIF lv_function IS INITIAL
          OR line_exists( mt_toolbar_excluding[ table_line = mc_fc_excl_all ] )
          OR is_function_offered( lv_function ) = abap_false.
        DELETE ls_status-active_ucomm WHERE table_line = lv_ucomm.
        INSERT lv_ucomm INTO TABLE ls_status-excluded_ucomm.
        CONTINUE.
      ENDIF.
      IF is_function_disabled( lv_function ) = abap_true.
        DELETE ls_status-active_ucomm WHERE table_line = lv_ucomm.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( ucomm = lv_ucomm
                      event = |{ control_id }\|FUNCTION\|{ lv_function }| ) TO ls_status-controls ASSIGNING FIELD-SYMBOL(<control>).
      IF is_browser_function( lv_function ) = abap_true.
        <control>-command = lv_function.
      ENDIF.
    ENDLOOP.
    CREATE DATA lr_status.
    lr_status->* = with_leave_functions( ls_status ).
    result = lr_status.
  ENDMETHOD.

  METHOD with_leave_functions.
* Back, Exit and Cancel of the ALV status leave the list.
    DATA lt_active TYPE zif_gg_session_types_v1=>ty_ucomms.

    result = is_status.
    LOOP AT result-active_ucomm INTO DATA(lv_ucomm).
      INSERT leave_function( lv_ucomm ) INTO TABLE lt_active.
    ENDLOOP.
    result-active_ucomm = lt_active.
    LOOP AT result-pf_actions ASSIGNING FIELD-SYMBOL(<action>).
      <action>-ucomm = leave_function( <action>-ucomm ).
    ENDLOOP.
    LOOP AT result-icon_bar ASSIGNING FIELD-SYMBOL(<button>).
      <button>-ucomm = leave_function( <button>-ucomm ).
    ENDLOOP.
    LOOP AT result-menus ASSIGNING FIELD-SYMBOL(<menu>).
      LOOP AT <menu>-items ASSIGNING FIELD-SYMBOL(<item>).
        <item>-ucomm = leave_function( <item>-ucomm ).
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD leave_function.
    result = SWITCH #( iv_ucomm
      WHEN c_leave_back THEN zif_gg_session_types_v1=>command_back
      WHEN c_leave_exit THEN zif_gg_session_types_v1=>command_exit
      WHEN c_leave_cancel THEN zif_gg_session_types_v1=>command_cancel
      ELSE iv_ucomm ).
  ENDMETHOD.

  METHOD is_foreign_function.
* Functions of the ALV status this list does not have.
    CASE iv_ucomm.
      WHEN 'P++' OR 'P--' OR 'P+' OR 'P-' OR '&CRB' OR '&CRL' OR '&CRR' OR '&CRE' OR '&IC1' OR '&LFO' OR '&NFO'
          OR '&CFI' OR '&CDF' OR '&AQW' OR '&ML' OR '&XML' OR '&XINT' OR '&GRAPH' OR '&ABC' OR '&LIS'
          OR '&KOM' OR '&KRB' OR '&ELP' OR '&OMP' OR '&XPA' OR '&VEXCEL' OR '&VLOTUS' OR '&VCRYSTAL' OR '&URL'.
        result = abap_true.
      WHEN OTHERS.
        result = abap_false.
    ENDCASE.
  ENDMETHOD.

  METHOD is_browser_function.
* The browser writes these files itself.
    result = xsdbool( iv_function = mc_fc_print OR iv_function = mc_fc_pc_file
      OR iv_function = mc_fc_call_xxl OR iv_function = mc_fc_html OR iv_function = mc_fc_send ).
  ENDMETHOD.

  METHOD screen_functions.
* The menus of the ALV status on the full screen, with the keys they have there.
    DATA lt_places TYPE ty_screen_functions.

    IF mv_fullscreen = abap_false OR line_exists( mt_toolbar_excluding[ table_line = mc_fc_excl_all ] ).
      RETURN.
    ENDIF.
    lt_places = VALUE #(
      ( menu = `List` text = COND #( WHEN mv_list_output = abap_true THEN `Grid` ELSE `Print Preview` )
        ucomm = COND #( WHEN mv_list_output = abap_true THEN mc_fc_view_grid ELSE mc_fc_print_prev ) key = `Control+Shift+F10` )
      ( menu = `List` text = `Print` ucomm = mc_fc_print key = `Control+P` )
      ( menu = `List` ucomm = mc_fc_separator )
      ( menu = `List/Export` text = `Spreadsheet...` ucomm = mc_fc_call_xxl key = `Shift+F9` )
      ( menu = `List/Export` text = `Local File...` ucomm = mc_fc_pc_file key = `Control+Shift+F9` )
      ( menu = `List/Export` text = `HTML Download` ucomm = mc_fc_html )
      ( menu = `List/Send` text = `Mail Recipient` ucomm = mc_fc_send )
      ( menu = `Edit` text = `Select All` ucomm = mc_fc_select_all key = `F5` )
      ( menu = `Edit` text = `Deselect All` ucomm = mc_fc_deselect_all key = `F6` )
      ( menu = `Edit` ucomm = mc_fc_separator )
      ( menu = `Edit` text = `Set Filter` ucomm = mc_fc_filter key = `Control+F5` )
      ( menu = `Edit` text = `Delete Filter` ucomm = mc_fc_delete_filter )
      ( menu = `Edit` ucomm = mc_fc_separator )
      ( menu = `Edit` text = `Sort in Ascending Order` ucomm = mc_fc_sort_asc key = `Control+F4` )
      ( menu = `Edit` text = `Sort in Descending Order` ucomm = mc_fc_sort_dsc key = `Control+Shift+F4` )
      ( menu = `Edit` ucomm = mc_fc_separator )
      ( menu = `Edit/Calculate` text = `Total` ucomm = mc_fc_sum key = `Control+F6` )
      ( menu = `Edit/Calculate` text = `Mean Value` ucomm = mc_fc_average )
      ( menu = `Edit/Calculate` text = `Minimum` ucomm = mc_fc_minimum )
      ( menu = `Edit/Calculate` text = `Maximum` ucomm = mc_fc_maximum )
      ( menu = `Edit` text = `Subtotals...` ucomm = mc_fc_subtot )
      ( menu = `Edit` ucomm = mc_fc_separator )
      ( menu = `Edit` text = `Find` ucomm = mc_fc_find key = `Control+F` )
      ( menu = `Edit` text = `Find Next` ucomm = mc_fc_find_more key = `Control+G` )
      ( menu = `Settings/Layout` text = `Change...` ucomm = mc_fc_current_variant key = `Control+F8` )
      ( menu = `Settings/Layout` text = `Choose...` ucomm = mc_fc_load_variant key = `Control+F9` )
      ( menu = `Settings/Layout` text = `Save...` ucomm = mc_fc_save_variant key = `Control+F12` )
      ( menu = `Settings/Layout` text = `Manage...` ucomm = mc_fc_maintain_variant )
      ( menu = `Settings` text = `Define Totals Drilldown...` ucomm = mc_fc_auf )
      ( menu = `Settings` text = `Information` ucomm = mc_fc_info ) ).
    LOOP AT lt_places INTO DATA(ls_place).
      add_screen_function( EXPORTING iv_function  = CONV #( ls_place-ucomm )
                                     iv_place     = ls_place-menu
                                     iv_text      = ls_place-text
                                     iv_key       = ls_place-key
                           CHANGING  ct_functions = result ).
    ENDLOOP.
  ENDMETHOD.

  METHOD fullscreen_buttons.
* The application toolbar of the full screen; what else there is stands in the
* menus.
    DATA lt_buttons TYPE ttb_button.

    lt_buttons = VALUE #(
      ( function = mc_fc_detail quickinfo = 'Details' icon = 'list-search' )
      ( butn_type = cntb_btype_sep )
      ( function = mc_fc_select_all quickinfo = 'Select all' icon = 'select_all' )
      ( function = mc_fc_deselect_all quickinfo = 'Deselect all' icon = 'deselect_all' )
      ( butn_type = cntb_btype_sep )
      ( function = mc_fc_sort_asc quickinfo = 'Sort in ascending order' icon = 'sort_up' )
      ( function = mc_fc_sort_dsc quickinfo = 'Sort in descending order' icon = 'sort_down' )
      ( function = mc_fc_filter quickinfo = 'Set Filter' icon = 'filter' )
      ( function = mc_fc_sum quickinfo = 'Total' icon = 'sum' )
      ( function = mc_fc_subtot quickinfo = 'Subtotals' icon = 'intermediate_sum' )
      ( butn_type = cntb_btype_sep )
      ( function = mc_fc_print_prev quickinfo = 'Print Preview' icon = 'file-search' )
      ( function = mc_fc_view_grid quickinfo = 'Grid' icon = 'table' )
      ( function = mc_fc_call_xxl quickinfo = 'Spreadsheet' icon = 'file-spreadsheet' )
      ( function = mc_fc_pc_file quickinfo = 'Local File' icon = 'file-export' )
      ( function = mc_fc_send quickinfo = 'Mail Recipient' icon = 'mail' )
      ( butn_type = cntb_btype_sep )
      ( function = mc_fc_current_variant quickinfo = 'Change Layout' icon = 'table' )
      ( function = mc_fc_load_variant quickinfo = 'Choose Layout' icon = 'folder-open' )
      ( function = mc_fc_save_variant quickinfo = 'Save Layout' icon = 'device-floppy' )
      ( butn_type = cntb_btype_sep )
      ( function = mc_fc_info quickinfo = 'Information' icon = 'info-circle' ) ).
    LOOP AT lt_buttons INTO DATA(ls_button).
* Of the two views only the other one is a button, and subtotals need totals.
      IF ( ls_button-function = mc_fc_subtot AND has_totals( ) = abap_false )
          OR ( ls_button-function = mc_fc_print_prev AND mv_list_output = abap_true )
          OR ( ls_button-function = mc_fc_view_grid AND mv_list_output = abap_false )
          OR ( ls_button-butn_type <> cntb_btype_sep AND is_function_offered( ls_button-function ) = abap_false ).
        CONTINUE.
      ENDIF.
      ls_button-disabled = is_function_disabled( ls_button-function ).
      APPEND ls_button TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD standard_buttons.
    result = VALUE #( ( function = mc_fc_detail quickinfo = 'Details' icon = 'detail' ) ( butn_type = cntb_btype_sep ) ).
* An editable grid adds the row functions in front of the display functions.
    IF is_editable( ) = abap_true.
      result = VALUE #( BASE result
        ( function = mc_fc_check quickinfo = 'Check entries' icon = 'circle-check' )
        ( function = mc_fc_refresh quickinfo = 'Refresh' icon = 'refresh' )
        ( butn_type = cntb_btype_sep )
        ( function = mc_fc_loc_append_row quickinfo = 'Append row' icon = 'plus' )
        ( function = mc_fc_loc_insert_row quickinfo = 'Insert row' icon = 'insert_row' )
        ( function = mc_fc_loc_delete_row quickinfo = 'Delete row' icon = 'trash' )
        ( function = mc_fc_loc_copy_row quickinfo = 'Duplicate row' icon = 'copy' )
        ( butn_type = cntb_btype_sep ) ).
    ENDIF.
    IF mv_fullscreen = abap_true AND ms_layout-no_rowmark = abap_false.
      result = VALUE #( BASE result
        ( function = mc_fc_select_all quickinfo = 'Select all' icon = 'select_all' )
        ( function = mc_fc_deselect_all quickinfo = 'Deselect all' icon = 'deselect_all' )
        ( butn_type = cntb_btype_sep ) ).
    ENDIF.
    result = VALUE #( BASE result
      ( function = mc_fc_sort_asc quickinfo = 'Sort in ascending order' icon = 'sort_up' )
      ( function = mc_fc_sort_dsc quickinfo = 'Sort in descending order' icon = 'sort_down' )
      ( function = mc_fc_find quickinfo = 'Find' icon = 'binoculars' )
      ( function = mc_fc_find_more quickinfo = 'Find next' icon = 'search-plus' disabled = xsdbool( search_dialog( )->has_term( ) = abap_false ) )
      ( function = mc_mb_filter quickinfo = 'Filter' icon = 'filter' butn_type = 2 )
      ( butn_type = cntb_btype_sep )
      ( function = mc_mb_sum quickinfo = 'Total' icon = 'sum' butn_type = 2 )
      ( function = mc_mb_subtot quickinfo = 'Subtotals' icon = 'intermediate_sum' butn_type = 2 disabled = xsdbool( has_totals( ) = abap_false ) )
      ( butn_type = cntb_btype_sep )
      ( function = mc_fc_print quickinfo = 'Print' icon = 'printer' )
      ( function = mc_mb_view quickinfo = 'Views' icon = 'file-search' butn_type = 2 )
      ( function = mc_mb_export quickinfo = 'Export' icon = 'file-arrow-down' butn_type = 2 )
      ( butn_type = cntb_btype_sep )
      ( function = mc_mb_variant quickinfo = 'Layout' icon = 'table' butn_type = 2 ) ).
  ENDMETHOD.

  METHOD has_totals.
    LOOP AT mt_fieldcatalog TRANSPORTING NO FIELDS WHERE do_sum IS NOT INITIAL.
      result = abap_true.
      EXIT.
    ENDLOOP.
  ENDMETHOD.

  METHOD is_editable.
    result = xsdbool( mv_ready_for_input <> 0 AND mv_list_output = abap_false
      AND ( ms_layout-edit = abap_true OR line_exists( mt_fieldcatalog[ edit = 'X' ] ) ) ).
  ENDMETHOD.

  METHOD render_menu_button.
    DATA(lv_menu) = COND string( WHEN mv_menu_button = is_button-function THEN mv_menu_html ).
    DATA(lv_submit) = submit_attributes( iv_event  = 'MENU'
                                         iv_param1 = CONV string( is_button-function ) ).
    result = |<span class="gg-toolbar-dropdown"><button class="{ iv_class }" type="submit" { lv_submit }|
          && | title="{ zcl_gg_gui_runtime=>escape_html( CONV string( is_button-quickinfo ) ) }" aria-label="{ zcl_gg_gui_runtime=>escape_html( iv_label ) }" aria-haspopup="menu" |
          && |aria-expanded="{ COND string( WHEN lv_menu IS INITIAL THEN 'false' ELSE 'true' ) }"{ COND string( WHEN is_button-disabled IS NOT INITIAL THEN ` disabled aria-disabled="true"` ) }>|
          && |{ iv_content }<span class="gg-toolbar-arrow" aria-hidden="true">&#9662;</span></button>{ lv_menu }</span>|.
  ENDMETHOD.

  METHOD menu_as_buttons.
    LOOP AT it_menu INTO DATA(ls_item).
* Of the two views only the other one is a button.
      IF is_button-function = mc_mb_view AND ls_item-disabled = abap_true
          AND NOT line_exists( mt_disabled_functions[ table_line = ls_item-function ] ).
        CONTINUE.
      ENDIF.
      IF is_button-disabled = abap_true.
        ls_item-disabled = abap_true.
      ENDIF.
      ls_item-quickinfo = replace( val  = CONV string( ls_item-text )
                                   sub  = '...'
                                   with = '' ).
      ls_item-icon = is_button-icon.
      CLEAR ls_item-text.
      APPEND ls_item TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD render_application_buttons.
    LOOP AT it_buttons INTO DATA(ls_button).
      IF ls_button-butn_type = cntb_btype_sep.
        result = result && `<span class="gg-toolbar-separator" role="separator" aria-orientation="vertical"></span>`.
        CONTINUE.
      ENDIF.
      DATA(lv_label) = COND string( WHEN ls_button-text IS INITIAL
                                    THEN ls_button-quickinfo
                                    ELSE ls_button-text ).
      DATA(lv_icon) = COND string( WHEN ls_button-icon IS NOT INITIAL
                                   THEN zcl_gg_host_icons=>icon( iv_name     = CONV string( ls_button-icon )
                                                                 iv_fallback = `` ) ).
* A button without a text shows its icon, or its tooltip when it has none.
      DATA(lv_content) = lv_icon && zcl_gg_gui_runtime=>escape_html( COND string(
        WHEN lv_icon IS INITIAL THEN lv_label
        ELSE ls_button-text ) ).
      IF ls_button-butn_type = 1 OR ls_button-butn_type = 2.
        result = result && render_menu_button( is_button  = ls_button
                                               iv_class   = `gg-alv-menu-button`
                                               iv_label   = lv_label
                                               iv_content = lv_content ).
        CONTINUE.
      ENDIF.
      DATA(lv_attributes) = COND string( WHEN ls_button-disabled IS NOT INITIAL THEN ` disabled aria-disabled="true"` ).
      result = result
               && |<button type="submit" { function_attributes( CONV #( ls_button-function ) ) } title="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_button-quickinfo ) ) }"|
               && | aria-label="{ zcl_gg_gui_runtime=>escape_html( lv_label ) }"{ lv_attributes }>{ lv_content }</button>|.
    ENDLOOP.
  ENDMETHOD.

  METHOD render_toolbar.
    DATA lt_buttons TYPE ttb_button.
    DATA lt_menu TYPE ttb_button.
    DATA lv_buttons TYPE string.
    DATA lv_separator TYPE string.
    DATA lv_attributes TYPE string.

    IF ms_layout-no_toolbar = abap_true.
      RETURN.
    ENDIF.
    IF mv_fullscreen = abap_true AND is_popup( ) = abap_false.
* A status of the program's own has its own buttons.
      IF has_own_status( ) = abap_true.
        RETURN.
      ENDIF.
      IF NOT line_exists( mt_toolbar_excluding[ table_line = mc_fc_excl_all ] ).
        lt_buttons = fullscreen_buttons( ).
      ENDIF.
    ELSEIF NOT line_exists( mt_toolbar_excluding[ table_line = mc_fc_excl_all ] ).
      LOOP AT standard_buttons( ) INTO DATA(ls_standard).
        IF ls_standard-butn_type = 2.
          lt_menu = standard_menu( ls_standard-function ).
          IF is_function_offered( ls_standard-function ) = abap_false OR lt_menu IS INITIAL.
            CONTINUE.
          ENDIF.
* A fullscreen list shows its functions next to each other, without menus;
* so does a menu that is left with one function.
          IF control_id IS INITIAL OR mv_fullscreen = abap_true OR lines( lt_menu ) = 1.
            APPEND LINES OF menu_as_buttons( is_button = ls_standard
                                             it_menu   = lt_menu ) TO lt_buttons.
            CONTINUE.
          ENDIF.
        ELSEIF ls_standard-butn_type <> cntb_btype_sep AND is_function_offered( ls_standard-function ) = abap_false.
          CONTINUE.
        ENDIF.
        IF line_exists( mt_disabled_functions[ table_line = ls_standard-function ] )
            OR ( ls_standard-function = mc_fc_print AND line_exists( mt_disabled_functions[ table_line = mc_fc_print_back ] ) ).
          ls_standard-disabled = abap_true.
        ENDIF.
        APPEND ls_standard TO lt_buttons.
      ENDLOOP.
    ENDIF.
    lv_separator = `<span class="gg-toolbar-separator" role="separator" aria-orientation="vertical"></span>`.
    DATA(lv_pending) = abap_false.
    LOOP AT lt_buttons INTO DATA(ls_shown).
      IF ls_shown-butn_type = cntb_btype_sep.
        lv_pending = xsdbool( lv_buttons IS NOT INITIAL ).
        CONTINUE.
      ENDIF.
      IF lv_pending = abap_true.
        lv_buttons = lv_buttons && lv_separator.
        lv_pending = abap_false.
      ENDIF.
      DATA(lv_icon) = zcl_gg_host_icons=>icon( iv_name = CONV string( ls_shown-icon ) ).
      IF ls_shown-butn_type = 2.
        lv_buttons = lv_buttons && render_menu_button( is_button  = ls_shown
                                                       iv_class   = `gg-alv-tool-button gg-alv-menu-button`
                                                       iv_label   = CONV string( ls_shown-quickinfo )
                                                       iv_content = lv_icon ).
        CONTINUE.
      ENDIF.
      lv_attributes = COND string( WHEN ls_shown-disabled IS NOT INITIAL THEN ` disabled aria-disabled="true"` ).
      lv_buttons = lv_buttons
                   && |<button class="gg-alv-tool-button" type="submit" { function_attributes( CONV #( ls_shown-function ) ) } title="{ ls_shown-quickinfo }" |
                   && |aria-label="{ ls_shown-quickinfo }"{ lv_attributes }>{ lv_icon }</button>|.
    ENDLOOP.
* The program's functions follow the standard ones; a SALV output can also put
* them in front.
    lv_buttons = render_application_buttons( mt_toolbar_left ) && lv_buttons && render_application_buttons( mt_toolbar ).
    IF lv_buttons IS NOT INITIAL.
      result = |<div class="gg-alv-toolbar" role="toolbar" aria-label="ALV toolbar" data-toolbar-scope="control">{ lv_buttons }</div>|.
    ENDIF.
  ENDMETHOD.

  METHOD render_row.
    DATA(ls_row) = is_row.
    merge_cells( CHANGING cs_row = ls_row ).
    DATA(lv_selected) = xsdbool( line_exists( mt_selected_rows[ index = is_row-index ] ) ).
    DATA(lv_row_state_class) = cl_gui_control=>state_class( iv_selected = lv_selected ).
    DATA(lv_row_color_attr) = COND string(
      WHEN is_row-color_style IS INITIAL THEN ``
      ELSE | style="{ is_row-color_style }" data-lvc-color="{ zcl_gg_gui_runtime=>escape_html( is_row-color_code ) }"| ).
    DATA(lv_row_drop) = cl_gui_control=>drop_attributes( handle     = ms_layout-s_dragdrop-row_ddid
                                                         control_id = control_id
                                                         row        = CONV string( is_row-index ) ).
    DATA(lv_row_drag) = cl_gui_control=>drag_attributes( handle = ms_layout-s_dragdrop-row_ddid
      control_id                                                = control_id
                                                         key    = |{ is_row-index }| ).
    IF lv_row_drag IS NOT INITIAL.
      REPLACE FIRST OCCURRENCE OF ' tabindex="0"' IN lv_row_drop WITH ''.
    ENDIF.
    result = |<tr class="gg-grid-row { lv_row_state_class }" data-row-index="{ is_row-index }" data-lvc-color="{ zcl_gg_gui_runtime=>escape_html( is_row-color_code ) }" |
             && |aria-selected="{ COND string( WHEN lv_selected = abap_true THEN `true` ELSE `false` ) }"{ COND string( WHEN lv_selected = abap_true THEN ` selected` ELSE `` ) }{ lv_row_color_attr }{ lv_row_drag }|
             && |{ COND string( WHEN row_click( ) IS NOT INITIAL THEN | data-gg-row-click="{ row_click( ) }"| ) }|
             && |{ lv_row_drop }>|.
    DATA(lv_row_name) = COND string( WHEN control_id IS INITIAL THEN |gg-alv-row-{ is_row-index }| ELSE frontend_field_name( |row:{ is_row-index }| ) ).
    DATA(lv_row_input) = |<input type="hidden" data-gg-row-mark name="{ lv_row_name }" value="{ is_row-index }|
                      && |"{ COND string( WHEN lv_selected = abap_true THEN `` ELSE ` disabled` ) }>|.
    IF row_marks( ) = abap_true.
      result = result
               && |<td class="gg-alv-mark { cl_gui_control=>state_class( iv_selected = lv_selected ) }"><button type="button" class="gg-alv-row-selector" data-gg-row-select |
               && |aria-label="Select row { is_row-index }" aria-pressed="{ COND string( WHEN lv_selected = abap_true THEN `true` ELSE `false` ) }" aria-keyshortcuts="Space">&#9656;|
               && |</button>{ lv_row_input }</td>|.
    ELSEIF mv_no_selection = abap_false.
* Without a column of marks the inputs that carry them follow the table.
      mv_row_inputs = mv_row_inputs && lv_row_input.
    ENDIF.
    LOOP AT ls_row-cells INTO DATA(ls_cell).
      result = result && render_cell(
        is_row  = is_row
        is_cell = ls_cell ).
    ENDLOOP.
    result = result && |</tr>|.
  ENDMETHOD.

  METHOD render_groups.
    DATA(lt_levels) = subtotal_levels( ).
    IF iv_level > lines( lt_levels ).
      LOOP AT it_rows INTO DATA(ls_row).
        result = result && render_row( ls_row ).
      ENDLOOP.
      RETURN.
    ENDIF.
    DATA(ls_level) = lt_levels[ iv_level ].
    LOOP AT split_groups( it_rows  = it_rows
                          is_level = ls_level
                          iv_path  = iv_path ) INTO DATA(ls_group).
      DATA(lv_rows) = COND string( WHEN ls_group-collapsed = abap_false
                                   THEN render_groups( it_rows  = ls_group-rows
                                                       iv_level = iv_level + 1
                                                       iv_path  = ls_group-path ) ).
      DATA(lv_subtotal) = render_aggregate_row( it_rows  = ls_group-rows
                                                is_level = ls_level
                                                is_group = ls_group
                                                iv_level = iv_level ).
      result = COND #( WHEN ms_layout-totals_bef = abap_true THEN result && lv_subtotal && lv_rows
                       ELSE result && lv_rows && lv_subtotal ).
    ENDLOOP.
  ENDMETHOD.

  METHOD heading_marks.
    READ TABLE mt_sort INTO DATA(ls_sort) WITH KEY fieldname = is_fieldcat-fieldname.
    IF sy-subrc = 0.
      result = | aria-sort="{ COND string( WHEN ls_sort-down IS NOT INITIAL THEN `descending` ELSE `ascending` ) }"|.
    ENDIF.
    IF is_fieldcat-do_sum IS NOT INITIAL.
      result = |{ result } data-gg-total="{ SWITCH string( is_fieldcat-do_sum WHEN 'A' THEN `minimum`
                                                                              WHEN 'B' THEN `maximum`
                                                                              WHEN 'C' THEN `average`
                                                                              ELSE `sum` ) }"|.
    ENDIF.
  ENDMETHOD.

  METHOD subtotal_levels.
* Subtotals need a column with totals; a hidden column forms no group.
    IF has_totals( ) = abap_false.
      RETURN.
    ENDIF.
    DATA(lt_fields) = shown_fields( ).
    LOOP AT mt_sort INTO DATA(ls_sort) WHERE subtot IS NOT INITIAL.
      IF line_exists( lt_fields[ fieldname = ls_sort-fieldname ] ).
        APPEND ls_sort TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD split_groups.
    DATA lv_value TYPE string.
    DATA lv_path TYPE string.
    DATA ls_group TYPE ty_group.

* A group ends where the value of its column or of a column sorted before it
* changes.
    LOOP AT it_rows INTO DATA(ls_row).
      lv_path = iv_path.
      LOOP AT mt_sort INTO DATA(ls_sort).
        lv_value = VALUE #( ls_row-cells[ fieldname = ls_sort-fieldname ]-value OPTIONAL ).
        lv_path = |{ lv_path }/{ ls_sort-fieldname }={ condense( lv_value ) }|.
        IF ls_sort-fieldname = is_level-fieldname.
          EXIT.
        ENDIF.
      ENDLOOP.
      IF lv_path <> ls_group-path.
        IF ls_group-rows IS NOT INITIAL.
          APPEND ls_group TO result.
        ENDIF.
        ls_group = VALUE #( path = lv_path
                            text = VALUE #( ls_row-cells[ fieldname = is_level-fieldname ]-text OPTIONAL ) ).
* A compressed criterion starts with closed groups.
        DATA(lv_toggled) = xsdbool( line_exists( mt_toggled_groups[ table_line = lv_path ] ) ).
        DATA(lv_compressed) = xsdbool( is_level-comp IS NOT INITIAL ).
        ls_group-collapsed = xsdbool( lv_toggled <> lv_compressed ).
      ENDIF.
      APPEND ls_row TO ls_group-rows.
    ENDLOOP.
    IF ls_group-rows IS NOT INITIAL.
      APPEND ls_group TO result.
    ENDIF.
  ENDMETHOD.

  METHOD render_drilldown.
    DATA(lt_levels) = subtotal_levels( ).
    result = `<table><thead><tr><th scope="col">Level</th><th scope="col">Subtotals criterion</th></tr></thead><tbody>`.
    DO lines( lt_levels ) + 1 TIMES.
      DATA(lv_level) = sy-index - 1.
      DATA(lv_text) = `Non-total lines`.
      IF lv_level > 0.
        lv_text = heading( mt_fieldcatalog[ fieldname = lt_levels[ lines( lt_levels ) - lv_level + 1 ]-fieldname ] ).
      ENDIF.
      result = |{ result }<tr><td><label><input type="radio" name="{ frontend_field_name( 'layout_level' ) }" value="{ lv_level }"|
            && |{ COND string( WHEN lv_level = 0 THEN ` checked` ) } aria-label="{ zcl_gg_gui_runtime=>escape_html( lv_text ) }"> { lv_level }</label></td>|
            && |<td>{ zcl_gg_gui_runtime=>escape_html( lv_text ) }</td></tr>|.
    ENDDO.
    result = result && `</tbody></table>`.
  ENDMETHOD.

  METHOD drill_down.
* The groups of the chosen criterion are closed, all others open.
    DATA(lt_levels) = subtotal_levels( ).
    DATA(ls_chosen) = VALUE #( lt_levels[ lines( lt_levels ) - iv_level + 1 ] OPTIONAL ).
    LOOP AT mt_sort ASSIGNING FIELD-SYMBOL(<ls_sort>).
      <ls_sort>-comp = xsdbool( ls_chosen-fieldname IS NOT INITIAL AND <ls_sort>-fieldname = ls_chosen-fieldname ).
    ENDLOOP.
    CLEAR mt_toggled_groups.
  ENDMETHOD.

  METHOD toggle_group.
    IF line_exists( mt_toggled_groups[ table_line = iv_path ] ).
      DELETE mt_toggled_groups WHERE table_line = iv_path.
    ELSE.
      APPEND iv_path TO mt_toggled_groups.
    ENDIF.
    redraw( ).
  ENDMETHOD.

  METHOD collect_groups.
    FIELD-SYMBOLS <outtab> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <collected> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <component> TYPE any.

* A line holds the group's values and the totals; the other fields are initial.
    ASSIGN mt_outtab->* TO <outtab>.
    CREATE DATA result LIKE <outtab>.
    ASSIGN result->* TO <collected>.
    DATA(lt_levels) = subtotal_levels( ).
    LOOP AT it_groups INTO DATA(ls_group).
      APPEND INITIAL LINE TO <collected> ASSIGNING <line>.
      LOOP AT lt_levels INTO DATA(ls_level) TO iv_level.
        ASSIGN COMPONENT ls_level-fieldname OF STRUCTURE <line> TO <component>.
        IF sy-subrc = 0.
          <component> = VALUE string( ls_group-rows[ 1 ]-cells[ fieldname = ls_level-fieldname ]-value OPTIONAL ).
        ENDIF.
      ENDLOOP.
      LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat) WHERE do_sum IS NOT INITIAL.
        ASSIGN COMPONENT ls_fieldcat-fieldname OF STRUCTURE <line> TO <component>.
        IF sy-subrc = 0.
          aggregate( EXPORTING it_rows     = ls_group-rows
                               is_fieldcat = ls_fieldcat
                     IMPORTING ev_total    = DATA(lv_total) ).
          <component> = lv_total.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD aggregate.
    DATA lv_total TYPE decfloat34.
    DATA lv_number TYPE decfloat34.
    DATA lv_count TYPE i.

    CLEAR ev_sample.
    DATA(lv_unit_field) = unit_field( is_fieldcat ).
    LOOP AT it_rows INTO DATA(ls_row).
      IF iv_unit IS NOT INITIAL AND VALUE string( ls_row-cells[ fieldname = lv_unit_field ]-text OPTIONAL ) <> iv_unit.
        CONTINUE.
      ENDIF.
      DATA(lv_value) = condense( VALUE string( ls_row-cells[ fieldname = is_fieldcat-fieldname ]-value OPTIONAL ) ).
      IF lv_value IS INITIAL.
        CONTINUE.
      ENDIF.
      IF ev_sample IS INITIAL.
        ev_sample = lv_value.
      ENDIF.
      TRY.
          lv_number = lv_value.
        CATCH cx_root.
          CONTINUE.
      ENDTRY.
      lv_count = lv_count + 1.
      CASE is_fieldcat-do_sum.
        WHEN 'A'.
          IF lv_count = 1 OR lv_number < lv_total.
            lv_total = lv_number.
          ENDIF.
        WHEN 'B'.
          IF lv_count = 1 OR lv_number > lv_total.
            lv_total = lv_number.
          ENDIF.
        WHEN OTHERS.
          lv_total = lv_total + lv_number.
      ENDCASE.
    ENDLOOP.
    IF is_fieldcat-do_sum = 'C' AND lv_count > 0.
      lv_total = lv_total / lv_count.
    ENDIF.
    ev_total = lv_total.
  ENDMETHOD.

  METHOD unit_field.
    result = COND #( WHEN is_fieldcat-cfieldname IS NOT INITIAL THEN is_fieldcat-cfieldname
                     ELSE is_fieldcat-qfieldname ).
  ENDMETHOD.

  METHOD units.
    IF iv_field IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT it_rows INTO DATA(ls_row).
      DATA(lv_unit) = VALUE string( ls_row-cells[ fieldname = iv_field ]-text OPTIONAL ).
      IF lv_unit IS NOT INITIAL AND NOT line_exists( result[ table_line = lv_unit ] ).
        APPEND lv_unit TO result.
      ENDIF.
    ENDLOOP.
    SORT result BY table_line.
  ENDMETHOD.

  METHOD subtotal_text_of.
    DATA lr_text TYPE REF TO lvc_value.
    DATA lr_line TYPE REF TO data.
    FIELD-SYMBOLS <collected> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line> TYPE any.

    DATA(lr_collected) = collect_groups( it_groups = VALUE #( ( is_group ) )
                                         iv_level  = iv_level ).
    ASSIGN lr_collected->* TO <collected>.
    READ TABLE <collected> ASSIGNING <line> INDEX 1.
    GET REFERENCE OF <line> INTO lr_line.
    CREATE DATA lr_text.
    lr_text->* = is_group-text.
    DATA(lo_event_data) = NEW cl_alv_event_data( ).
    lo_event_data->m_data = lr_text.
    READ TABLE mt_fieldcatalog INTO DATA(ls_fieldcat) WITH KEY fieldname = is_level-fieldname.
    RAISE EVENT subtotal_text
      EXPORTING
        es_subtottxt_info = VALUE lvc_s_stxt( criteria  = is_level-fieldname
                                              keyword   = heading( ls_fieldcat )
                                              crit_text = is_group-text )
        ep_subtot_line    = lr_line
        e_event_data      = lo_event_data.
    result = lr_text->*.
  ENDMETHOD.

  METHOD write_cell.
    FIELD-SYMBOLS <outtab> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row> TYPE any.

    IF mt_outtab IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mt_outtab->* TO <outtab>.
    READ TABLE <outtab> ASSIGNING <row> INDEX is_cell-row_id.
    IF sy-subrc = 0.
      move_value( EXPORTING iv_value     = CONV #( is_cell-value )
                            iv_fieldname = is_cell-fieldname
                  CHANGING  cs_row       = <row> ).
    ENDIF.
  ENDMETHOD.

  METHOD move_value.
* What the type of the field cannot hold leaves the field as it is.
    ASSIGN COMPONENT iv_fieldname OF STRUCTURE cs_row TO FIELD-SYMBOL(<component>).
    IF sy-subrc = 0.
      TRY.
          <component> = iv_value.
        CATCH cx_sy_conversion_error.
          RETURN.
      ENDTRY.
    ENDIF.
  ENDMETHOD.

  METHOD read_value.
    FIELD-SYMBOLS <outtab> TYPE STANDARD TABLE.

    IF mt_outtab IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mt_outtab->* TO <outtab>.
    READ TABLE <outtab> ASSIGNING FIELD-SYMBOL(<row>) INDEX iv_row.
    IF sy-subrc = 0.
      ASSIGN COMPONENT iv_fieldname OF STRUCTURE <row> TO FIELD-SYMBOL(<component>).
      IF sy-subrc = 0.
        cv_value = <component>.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD list_function.
    result = SWITCH #( iv_ucomm
      WHEN '&OUP' THEN mc_fc_sort_asc
      WHEN '&ODN' THEN mc_fc_sort_dsc
      WHEN '&ILT' THEN mc_fc_filter
      WHEN '&ILD' THEN mc_fc_delete_filter
      WHEN '&UMC' THEN mc_fc_sum
      WHEN '&SUM' THEN mc_fc_subtot
      WHEN '&OL0' THEN mc_fc_current_variant
      WHEN '&OAD' THEN mc_fc_load_variant
      WHEN '&AVE' THEN mc_fc_save_variant
      WHEN '&ERW' THEN mc_fc_maintain_variant
      WHEN '&ETA' THEN mc_fc_detail
      WHEN '%SC' THEN mc_fc_find
      WHEN '%SC+' THEN mc_fc_find_more
      WHEN '&RNT' THEN mc_fc_print
      WHEN '&XXL' THEN mc_fc_call_xxl
      WHEN '%PC' THEN mc_fc_pc_file
      WHEN '%SL' THEN mc_fc_send
      WHEN '&INFO' THEN mc_fc_info
      WHEN '&VGRID' THEN mc_fc_view_grid
      WHEN '&ALL' THEN mc_fc_select_all
      WHEN '&SAL' THEN mc_fc_deselect_all
      WHEN '&RNT_PREV' THEN mc_fc_print_prev ).
  ENDMETHOD.

  METHOD table_class.
    DATA(lv_classes) = COND string( WHEN ms_layout-no_headers = abap_true THEN ` gg-alv-no-headers` )
                    && COND string( WHEN ms_layout-no_hgridln = abap_true THEN ` gg-alv-no-hlines` )
                    && COND string( WHEN ms_layout-no_vgridln = abap_true THEN ` gg-alv-no-vlines` )
                    && COND string( WHEN mv_fit_columns = abap_true THEN ` gg-alv-fit` ).
    IF lv_classes IS NOT INITIAL.
      result = | class="{ condense( lv_classes ) }"|.
    ENDIF.
  ENDMETHOD.

  METHOD render_model.
    DATA lv_has_total TYPE abap_bool.
    DATA lv_toolbar TYPE string.
    DATA lv_row_marks TYPE abap_bool.
    DATA lv_title TYPE lvc_title.

    lv_has_total = has_totals( ).
    lv_toolbar = render_toolbar( ).
* A menu shows at its button; without one it opens below the toolbar.
    DATA(lv_popup) = COND string( WHEN mv_menu_html IS NOT INITIAL AND NOT contains( val = lv_toolbar
                                                                                     sub = mv_menu_html )
                                  THEN mv_menu_html ).
    lv_row_marks = row_marks( ).
* The grid itself is a drop target with a grid or control handle; a drop on it
* names no row.
    DATA(lv_grid_drop) = cl_gui_control=>drop_attributes(
      handle     = COND #( WHEN ms_layout-s_dragdrop-grid_ddid IS NOT INITIAL
                           THEN ms_layout-s_dragdrop-grid_ddid
                           ELSE ms_layout-s_dragdrop-cntr_ddid )
      control_id = control_id
      row        = `0` ).
* A title set with set_gridtitle wins over the layout title.
    lv_title = COND #( WHEN mv_gridtitle IS INITIAL THEN ms_layout-grid_title ELSE mv_gridtitle ).
    DATA(lv_title_class) = COND string( WHEN ms_layout-smalltitle = abap_true THEN ` class="gg-alv-small-title"` ).
    result = |<section class="gg-alv{ COND string( WHEN mv_list_output = abap_true THEN ` gg-alv-list-output` ) }{ COND string( WHEN mv_3d_border > 0 THEN ` gg-alv-3d-border` ) }"|
             && | aria-label="ALV grid"{ event_attributes( ) }>|
             && |{ COND string( WHEN control_id IS NOT INITIAL THEN |<input type="hidden" name="{ frontend_field_name( 'present' ) }" value="X">|
             && |<input type="hidden" data-gg-current-cell name="{ frontend_field_name( 'current' ) }" value="{ ms_current_row-index }:{ ms_current_col-fieldname }">|
             && |<input type="hidden" data-gg-grid-scroll{ COND string( WHEN mv_reveal = abap_true THEN ` data-reveal="X"` ) }|
             && | name="{ frontend_field_name( 'scroll' ) }" value="{ CONV i( ms_scroll_row-index ) }:{ ms_scroll_col-fieldname }">| ) }|
             && |{ COND string( WHEN mv_toolbar_visible = abap_true THEN lv_toolbar ELSE `` ) }|
             && |{ COND string( WHEN lv_title IS NOT INITIAL THEN |<header{ lv_title_class }><h2>{ zcl_gg_gui_runtime=>escape_html( CONV string( lv_title ) ) }</h2></header>| ) }|
             && |{ render_layout_dialog( ) }{ render_details( ) }{ render_information( ) }|
             && |{ lv_popup }{ mv_top_html }<div class="gg-alv-grid-area"{ lv_grid_drop }><table{ table_class( ) } data-sortable="true" |
             && |data-zebra="{ COND string( WHEN ms_layout-zebra = abap_true THEN `true` ELSE `false` ) }" data-field-count="{ lines( mt_fieldcatalog ) }" data-ready-for-input="{ mv_ready_for_input }" |
             && |data-filtered-rows="{ lines( mt_filtered_entries ) }" data-variant="{ zcl_gg_gui_runtime=>escape_html( CONV string( ms_variant-variant ) ) }|
             && |"{ COND string( WHEN lv_title IS NOT INITIAL THEN | aria-label="{ zcl_gg_gui_runtime=>escape_html( CONV string( lv_title ) ) }"| ) }><thead><tr>|
             && |{ COND string( WHEN lv_row_marks = abap_true THEN `<th scope="col" class="gg-alv-selector"><button type="button" data-gg-select-all aria-label="Select all rows">&#9776;</button></th>` ) }|.
    DATA(lv_frozen) = last_frozen_column( ).
    LOOP AT shown_fields( ) INTO DATA(ls_fieldcat).
      IF ls_fieldcat-fieldname IS NOT INITIAL.
        DATA(lv_heading) = heading( ls_fieldcat ).
        DATA(lv_column_selected) = xsdbool( line_exists( mt_selected_columns[ fieldname = ls_fieldcat-fieldname ] ) ).
        DATA(lv_column_input) = COND string( WHEN control_id IS NOT INITIAL
          THEN |<input type="hidden" name="{ frontend_field_name( |column:{ ls_fieldcat-fieldname }| ) }" value="{ ls_fieldcat-fieldname }"{ COND string( WHEN lv_column_selected = abap_false THEN ` disabled` ) }>| ).
* A column takes its output length unless the layout optimizes the widths.
        DATA(lv_width) = COND string( WHEN ls_fieldcat-outputlen > 0 AND ms_layout-cwidth_opt IS INITIAL AND ls_fieldcat-col_opt IS INITIAL
                                      THEN | style="min-width:{ ls_fieldcat-outputlen }ch"| ).
        DATA(lv_user_width) = user_width( ls_fieldcat-fieldname ).
        IF lv_user_width > 0.
          lv_width = | style="width:{ lv_user_width }px;min-width:{ lv_user_width }px;max-width:{ lv_user_width }px"|.
        ENDIF.
        result = result
                 && |<th{ lv_width }{ heading_marks( ls_fieldcat ) } aria-selected="{ COND string( WHEN lv_column_selected = abap_true THEN `true` ELSE `false` ) }"|
                 && |{ COND string( WHEN control_id IS NOT INITIAL THEN | data-gg-column-select data-gg-context-event="{ frontend_event_value(
                   event  = 'CONTEXT'
                   params = VALUE #( ( `0` ) ( CONV string( ls_fieldcat-fieldname ) ) ) ) }"| ) }{ COND string( WHEN ls_fieldcat-fieldname = lv_frozen THEN ` data-gg-frozen` ) }|
                 && | class="gg-grid-column { type_class( ls_fieldcat ) }{ COND string( WHEN ls_fieldcat-key = 'X' THEN ` gg-grid-key` ) } |
                 && |{ cl_gui_control=>state_class( ) }"{ COND string( WHEN ls_fieldcat-tooltip IS NOT INITIAL THEN | title="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_fieldcat-tooltip ) ) }"| ) } scope="col" |
                 && |data-fieldname="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_fieldcat-fieldname ) ) }" data-inttype="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_fieldcat-inttype ) ) }" |
                 && |data-sortable="true">{ lv_column_input }{ zcl_gg_gui_runtime=>escape_html( lv_heading ) }</th>|.
      ENDIF.
    ENDLOOP.
    result = result && |</tr></thead><tbody>|.
    DATA(lv_total) = COND string( WHEN lv_has_total = abap_true AND ms_layout-no_totline IS INITIAL THEN render_aggregate_row( it_rows = mt_html_rows ) ).
    IF ms_layout-totals_bef = abap_true.
      result = result && lv_total.
    ENDIF.
    CLEAR: mv_row_inputs, ms_row_above.
    result = result && render_groups( it_rows  = mt_html_rows
                                      iv_level = 1
                                      iv_path  = `` ) && |</tbody>|.
    IF lv_total IS NOT INITIAL AND ms_layout-totals_bef = abap_false.
      result = |{ result }<tfoot>{ lv_total }</tfoot>|.
    ENDIF.
    result = result && |</table>{ mv_row_inputs }</div>{ mv_end_html }</section>|.
  ENDMETHOD.

  METHOD row_marks.
* The column of row marks belongs to the selection modes A and D, and to a
* grid the user can change.
    result = xsdbool( ms_layout-no_rowmark = abap_false AND mv_list_output = abap_false
      AND ( ms_layout-sel_mode = 'A' OR ms_layout-sel_mode = 'D' OR is_editable( ) = abap_true ) ).
  ENDMETHOD.

  METHOD row_click.
* In the other modes a click on a cell marks its row: one row, or in mode C
* more with the Ctrl key.
    IF mv_no_selection = abap_true OR mv_list_output = abap_true OR ms_layout-sel_mode = 'A' OR ms_layout-sel_mode = 'D' OR is_editable( ) = abap_true.
      RETURN.
    ENDIF.
    result = COND #( WHEN ms_layout-sel_mode = 'C' THEN `multiple` ELSE `single` ).
  ENDMETHOD.

  METHOD get_selected_rows.
    et_index_rows = mt_selected_rows.
    CLEAR et_row_no.
    LOOP AT mt_selected_rows INTO DATA(ls_selected_row).
      APPEND VALUE #( row_id = ls_selected_row-index ) TO et_row_no.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
