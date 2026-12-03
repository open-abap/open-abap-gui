* cl_salv_table is a friend so a SALV table renders through this grid: it
* supplies its function toolbar and reads the grid markup for fullscreen output.
CLASS cl_gui_alv_grid DEFINITION PUBLIC INHERITING FROM cl_gui_alv_grid_base GLOBAL FRIENDS cl_salv_table.
  PUBLIC SECTION.
    METHODS enable_fullscreen_events.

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
        et_index_columns TYPE any.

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
        it_special_groups    TYPE any OPTIONAL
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
        it_col_table             TYPE any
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
    METHODS dispatch_frontend_event REDEFINITION.
    METHODS is_application_event REDEFINITION.
    DATA mt_outtab TYPE REF TO data.
    DATA mt_toolbar TYPE ttb_button.
    DATA mt_f4 TYPE lvc_t_f4.
    DATA m_cl_variant TYPE REF TO cl_alv_variant.
    DATA mt_hyperlinks TYPE lvc_t_hype.
    DATA m_init_toolbar TYPE c LENGTH 1.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_html_cell,
             fieldname       TYPE lvc_fname,
             text            TYPE string,
             type_class      TYPE string,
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
             total           TYPE abap_bool,
             subtotal        TYPE abap_bool,
             hotspot         TYPE abap_bool,
           END OF ty_html_cell.
    TYPES ty_html_cells TYPE STANDARD TABLE OF ty_html_cell WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_html_row,
             index       TYPE i,
             color_code  TYPE string,
             color_style TYPE string,
             cells       TYPE ty_html_cells,
           END OF ty_html_row.
    TYPES ty_html_rows TYPE STANDARD TABLE OF ty_html_row WITH DEFAULT KEY.
    DATA mt_fieldcatalog TYPE lvc_t_fcat.
    DATA mt_html_rows TYPE ty_html_rows.
    DATA mt_source_rows TYPE ty_html_rows.
    DATA mt_selected_rows TYPE lvc_t_row.
    DATA mt_selected_cells_id TYPE lvc_t_ceno.
    DATA mt_selected_cells TYPE lvc_t_cell.
    DATA mr_selected_columns TYPE REF TO data.
    DATA mt_filtered_entries TYPE lvc_t_fidx.
    DATA mv_find_text TYPE string.
    DATA mv_menu_html TYPE string.
    DATA mt_menu_fcodes TYPE ui_functions.
    DATA mt_sort TYPE lvc_t_sort.
    DATA mt_filter TYPE lvc_t_filt.
    DATA mt_delta_cells TYPE lvc_t_modi.
    DATA mt_drop_down TYPE lvc_t_drop.
    DATA mt_registered_events TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA mv_appl_events TYPE abap_bool.
* Cells the user changed in the browser that are not in the output table yet.
    DATA mt_frontend_cells TYPE lvc_t_modi.
* Errors a data_changed handler logged; the grid shows them as its
* protocol.
    DATA mt_protocol TYPE lvc_t_msg1.
* Application functions a friend (cl_salv_table) supplies; the toolbar event
* adds to them.
    DATA mt_toolbar_base TYPE ttb_button.
    DATA ms_layout TYPE lvc_s_layo.
    DATA ms_print TYPE lvc_s_prnt.
    DATA ms_variant TYPE disvariant.
    DATA mv_variant_save TYPE c LENGTH 1.
    DATA ms_current_row TYPE lvc_s_row.
    DATA ms_current_col TYPE lvc_s_col.
    DATA ms_current_row_no TYPE lvc_s_roid.
    DATA mv_current_row_index TYPE i.
    DATA mv_current_col_index TYPE i.
    DATA mv_current_value TYPE string.
    DATA ms_scroll_row TYPE lvc_s_row.
    DATA ms_scroll_col TYPE lvc_s_col.
    DATA ms_scroll_row_no TYPE lvc_s_roid.
    DATA mv_ready_for_input TYPE i.
    DATA mv_gridtitle TYPE lvc_title.
    DATA mt_toolbar_excluding TYPE ui_functions.

    METHODS render_model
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
        it_rows           TYPE ty_html_rows
        iv_subtotal_field TYPE lvc_fname OPTIONAL
        iv_subtotal_value TYPE string OPTIONAL
      RETURNING
        VALUE(result)     TYPE string.

    "! Turns one output field of one row into the cell the renderer reads. The
    "! field catalogue decides how the value is formatted and which of the cell
    "! flags are set; IV_VALUE is the raw value as it was read from the row.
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
    METHODS render_protocol
      RETURNING
        VALUE(result) TYPE string.

* The layout functions: Change layout (&COL0), Choose layout (&LOAD) and Save
* layout (&SAVE) open a dialog of the grid; its buttons post LAYOUT events.
    DATA mv_layout_dialog TYPE string.
    DATA mv_layout_error TYPE string.
    DATA mt_layout_input TYPE zcl_gg_gui_runtime=>ty_fields.

    METHODS render_layout_dialog
      RETURNING
        VALUE(result) TYPE string.

    METHODS layout_action
      IMPORTING
        iv_action TYPE string
        iv_name   TYPE string OPTIONAL.

    METHODS apply_layout
      IMPORTING
        is_layout TYPE cl_alv_variant=>ty_layout.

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

  METHOD enable_fullscreen_events.
    IF control_id IS INITIAL.
      zcl_gg_gui_runtime=>initialize(
        control = me
        kind    = 'SALV_FULLSCREEN' ).
    ENDIF.
  ENDMETHOD.

  METHOD set_selected_cells_id.
    mt_selected_cells_id = it_cells.
    refresh_table_display( ).
  ENDMETHOD.

  METHOD get_selected_cells_id.
    et_cells = mt_selected_cells_id.
  ENDMETHOD.

  METHOD save_variant.
    e_exit = abap_false.
    cl_gui_control=>set_payload(
      control = me
      payload = |ALV variant is report-local; interactive save must be handled by the host| ).
  ENDMETHOD.

  METHOD set_variant.
    ms_variant = is_variant.
    IF i_save IS SUPPLIED.
      mv_variant_save = i_save.
    ENDIF.
    refresh_table_display( ).
  ENDMETHOD.

  METHOD cell_display.
    e_ext_value = i_int_value.
    IF cs_fieldcat-inttype IS INITIAL.
      cs_fieldcat-inttype = 'C'.
    ENDIF.
  ENDMETHOD.

  METHOD set_user_command.
    raise_event(
      i_ucomm        = i_ucomm
      i_user_command = abap_true ).
  ENDMETHOD.

  METHOD set_delta_cells.
    mt_delta_cells = it_delta_cells.
    refresh_table_display( ).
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
    RETURN.
  ENDMETHOD.

  METHOD set_selected_cells.
    mt_selected_cells = it_cells.
    refresh_table_display( ).
  ENDMETHOD.

  METHOD get_selected_columns.
    FIELD-SYMBOLS <lt_index_columns> TYPE ANY TABLE.

    IF mr_selected_columns IS BOUND.
      ASSIGN mr_selected_columns->* TO <lt_index_columns>.
      IF sy-subrc = 0.
        et_index_columns = <lt_index_columns>.
      ELSE.
        CLEAR et_index_columns.
      ENDIF.
    ELSE.
      CLEAR et_index_columns.
    ENDIF.
  ENDMETHOD.

  METHOD select_text_in_curr_cell.
    cl_gui_control=>set_payload(
      control = me
      payload = |Current cell text selected; row={ ms_current_row-index } column={ ms_current_col-fieldname }| ).
  ENDMETHOD.

  METHOD set_selected_columns.
    IF is_keep_other_selections = abap_false.
      CLEAR mr_selected_columns.
    ENDIF.
    GET REFERENCE OF it_col_table INTO mr_selected_columns.
    refresh_table_display( ).
  ENDMETHOD.

  METHOD set_sort_criteria.
    mt_sort = it_sort.
    SORT mt_sort BY spos.
    apply_criteria( ).
    refresh_table_display( ).
  ENDMETHOD.

  METHOD get_filtered_entries.
    et_filtered_entries = mt_filtered_entries.
  ENDMETHOD.

  METHOD set_filter_criteria.
    mt_filter = it_filter.
    apply_criteria( ).
    refresh_table_display( ).
  ENDMETHOD.

  METHOD set_function_code.
    IF has_lvc_format = abap_true AND c_ucomm IS INITIAL.
      c_ucomm = '&REFRESH'.
    ENDIF.
  ENDMETHOD.

  METHOD is_ready_for_input.
    ready_for_input = mv_ready_for_input.
    IF ready_for_input IS INITIAL.
      ready_for_input = COND #( WHEN mv_enabled = abap_true THEN 1 ELSE 0 ).
    ENDIF.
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
    cl_gui_control=>set_payload(
      control = me
      payload = |ALV dropdown entries={ lines( mt_drop_down ) }| ).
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
    IF to_upper( i_event_name ) = 'TOP_OF_PAGE'.
      RAISE EVENT top_of_page
        EXPORTING
          e_dyndoc_id = i_dyndoc_id
          table_index = i_table_index.
    ENDIF.
  ENDMETHOD.

  METHOD register_f4_for_fields.
    mt_f4 = it_f4.
  ENDMETHOD.

  METHOD get_subtotals.
    CLEAR: ep_collect00, ep_collect01, ep_collect02, ep_collect03,
      ep_collect04, ep_collect05, ep_collect06, ep_collect07,
      ep_collect08, ep_collect09, et_grouplevels.
  ENDMETHOD.

  METHOD set_frontend_fieldcatalog.
    mt_fieldcatalog = it_fieldcatalog.
    refresh_table_display( ).
  ENDMETHOD.

  METHOD set_scroll_info_via_id.
    IF is_row_info IS SUPPLIED.
      ms_scroll_row = is_row_info.
    ENDIF.
    ms_scroll_col = is_col_info.
    IF is_row_no IS SUPPLIED.
      ms_scroll_row_no = is_row_no.
    ENDIF.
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
    refresh_table_display( ).
  ENDMETHOD.

  METHOD get_current_cell.
    e_row = mv_current_row_index.
    e_value = mv_current_value.
    e_col = mv_current_col_index.
    es_row_id = ms_current_row.
    es_col_id = ms_current_col.
    es_row_no = ms_current_row_no.
  ENDMETHOD.

  METHOD get_frontend_fieldcatalog.
    et_fieldcatalog = mt_fieldcatalog.
  ENDMETHOD.

  METHOD get_frontend_layout.
    es_layout = ms_layout.
  ENDMETHOD.

  METHOD check_changed_data.
    DATA lo_protocol TYPE REF TO cl_alv_changed_data_protocol.
    FIELD-SYMBOLS <outtab> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row> TYPE any.
    FIELD-SYMBOLS <component> TYPE any.

* The cells the user changed reach the program through data_changed. When a
* handler logs an error the output table keeps its values and the grid shows
* the log; otherwise the changed cells are written to the output table.
    e_valid = abap_true.
    IF mt_frontend_cells IS INITIAL.
      RETURN.
    ENDIF.
    lo_protocol = NEW #( i_calling_alv = me ).
    lo_protocol->mt_mod_cells = mt_frontend_cells.
    lo_protocol->mt_good_cells = mt_frontend_cells.
    RAISE EVENT data_changed
      EXPORTING
        er_data_changed = lo_protocol.
    mt_protocol = lo_protocol->mt_protocol.
    IF mt_protocol IS NOT INITIAL.
      e_valid = abap_false.
      refresh_table_display( ).
      RETURN.
    ENDIF.
    IF mt_outtab IS BOUND.
      ASSIGN mt_outtab->* TO <outtab>.
      LOOP AT lo_protocol->mt_mod_cells INTO DATA(ls_cell).
        READ TABLE <outtab> ASSIGNING <row> INDEX ls_cell-row_id.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        ASSIGN COMPONENT ls_cell-fieldname OF STRUCTURE <row> TO <component>.
        IF sy-subrc = 0.
          <component> = ls_cell-value.
        ENDIF.
      ENDLOOP.
    ENDIF.
    CLEAR mt_frontend_cells.
    RAISE EVENT data_changed_finished
      EXPORTING
        e_modified    = abap_true
        et_good_cells = lo_protocol->mt_good_cells.
    IF c_refresh = abap_true.
      refresh_table_display( ).
    ENDIF.
  ENDMETHOD.

  METHOD set_gridtitle.
    mv_gridtitle = i_gridtitle.
    refresh_table_display( ).
  ENDMETHOD.

  METHOD constructor.
    super->constructor( ).
    mv_toolbar_visible = abap_true.
    mv_appl_events = xsdbool( i_appl_events = abap_true ).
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
    refresh_table_display( ).
  ENDMETHOD.

  METHOD set_toolbar_interactive.
    build_toolbar( abap_true ).
    refresh_table_display( ).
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

  METHOD is_application_event.
* The layout dialog is the grid's own; the program sees none of it.
    result = xsdbool( mv_appl_events = abap_true AND event <> 'LAYOUT' ).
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
    CLEAR: mt_frontend_cells, mt_layout_input.
    LOOP AT values INTO DATA(ls_value).
      IF ls_value-name CP 'layout_*'.
        APPEND ls_value TO mt_layout_input.
        CONTINUE.
      ENDIF.
      SPLIT ls_value-name AT ':' INTO TABLE lt_parts.
      IF lines( lt_parts ) < 2.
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
        IF sy-subrc = 0 AND ls_cell-text <> ls_value-value.
          APPEND VALUE #( row_id    = lv_row
                          tabix     = lv_row
                          fieldname = lv_fieldname
                          value     = ls_value-value ) TO mt_frontend_cells.
        ENDIF.
      ENDIF.
    ENDLOOP.
    IF lt_rows <> mt_selected_rows.
      mt_selected_rows = lt_rows.
      IF line_exists( mt_registered_events[ table_line = mc_evt_delayed_change_select ] ).
        RAISE EVENT delayed_changed_sel_callback.
      ENDIF.
    ENDIF.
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
    IF event <> 'FUNCTION' AND event <> 'LAYOUT' AND event <> 'MENU'.
      lv_row = VALUE string( params[ 1 ] OPTIONAL ).
    ENDIF.
    DATA(ls_row) = VALUE lvc_s_row( index = lv_row ).
    DATA(ls_column) = VALUE lvc_s_col( fieldname = VALUE string( params[ 2 ] OPTIONAL ) ).
    DATA(ls_row_no) = VALUE lvc_s_roid( row_id = lv_row ).
    CASE event.
      WHEN 'FUNCTION'.
        lv_ucomm = VALUE string( params[ 1 ] OPTIONAL ).
        check_changed_data( ).
        IF line_exists( mt_toolbar[ function = lv_ucomm ] ) OR line_exists( mt_menu_fcodes[ table_line = lv_ucomm ] ).
          RAISE EVENT user_command EXPORTING e_ucomm = lv_ucomm.
        ELSE.
          RAISE EVENT before_user_command EXPORTING e_ucomm = lv_ucomm.
          execute_standard_function( lv_ucomm ).
          RAISE EVENT after_user_command EXPORTING e_ucomm = lv_ucomm.
        ENDIF.
      WHEN 'F4'.
        READ TABLE mt_source_rows INTO DATA(ls_f4row) WITH KEY index = lv_row.
        READ TABLE ls_f4row-cells INTO DATA(ls_f4cell) WITH KEY fieldname = ls_column-fieldname.
        RAISE EVENT onf4 EXPORTING e_fieldname = ls_column-fieldname
          e_fieldvalue                         = CONV lvc_value( ls_f4cell-text )
                                   es_row_no   = ls_row_no
          er_event_data                        = NEW cl_alv_event_data( )
                                   e_display   = xsdbool( ls_f4cell-editable = abap_false ).
      WHEN 'MENU' OR 'CONTEXT'.
        DATA(lo_menu) = NEW cl_ctmenu( ).
        IF event = 'MENU'.
          RAISE EVENT menu_button EXPORTING e_object = lo_menu
                                            e_ucomm  = VALUE #( params[ 1 ] OPTIONAL ).
        ELSE.
          ms_current_row = ls_row.
          ms_current_col = ls_column.
          RAISE EVENT context_menu_request EXPORTING e_object = lo_menu.
        ENDIF.
        CLEAR mt_menu_fcodes.
        mv_menu_html = '<ul class="gg-alv-context-menu" role="menu">'.
        LOOP AT zcl_gg_context_menu_state=>get_items( lo_menu ) INTO DATA(ls_menuitem) WHERE hidden = abap_false.
          APPEND ls_menuitem-fcode TO mt_menu_fcodes.
          mv_menu_html = mv_menu_html
                         && |<li><button type="submit" role="menuitem" { function_attributes( ls_menuitem-fcode ) }{ COND string( WHEN ls_menuitem-disabled = abap_true THEN ` disabled` ) }>|
                         && |{ zcl_gg_gui_runtime=>escape_html( ls_menuitem-text ) }</button></li>|.
        ENDLOOP.
        mv_menu_html = mv_menu_html && '</ul>'.
        refresh_table_display( ).
      WHEN 'HOTSPOT'.
        ms_current_row = ls_row.
        ms_current_col = ls_column.
        RAISE EVENT hotspot_click
          EXPORTING
            e_row_id    = ls_row
            e_column_id = ls_column
            es_row_no   = ls_row_no.
      WHEN 'DOUBLE_CLICK'.
        ms_current_row = ls_row.
        ms_current_col = ls_column.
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
      WHEN 'LAYOUT'.
        layout_action( iv_action = VALUE #( params[ 1 ] OPTIONAL )
                       iv_name   = VALUE #( params[ 2 ] OPTIONAL ) ).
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

  METHOD execute_standard_function.
    FIELD-SYMBOLS <outtab> TYPE STANDARD TABLE.

    IF mt_outtab IS BOUND.
      ASSIGN mt_outtab->* TO <outtab>.
    ENDIF.
    CLEAR mv_menu_html.
    DATA(lv_field) = ms_current_col-fieldname.
    IF lv_field IS INITIAL.
      LOOP AT mt_fieldcatalog INTO DATA(ls_first) WHERE tech IS INITIAL AND no_out IS INITIAL.
        lv_field = ls_first-fieldname.
        EXIT.
      ENDLOOP.
    ENDIF.
    CASE iv_fcode.
      WHEN mc_fc_select_all.
        mt_selected_rows = VALUE #( FOR ls_row IN mt_html_rows ( index = ls_row-index ) ).
      WHEN mc_fc_deselect_all.
        CLEAR mt_selected_rows.
      WHEN mc_fc_loc_append_row.
        IF <outtab> IS ASSIGNED.
          APPEND INITIAL LINE TO <outtab>.
        ENDIF.
      WHEN mc_fc_loc_delete_row.
        IF <outtab> IS ASSIGNED.
          SORT mt_selected_rows BY index DESCENDING.
          LOOP AT mt_selected_rows INTO DATA(ls_selected).
            DELETE <outtab> INDEX ls_selected-index.
          ENDLOOP.
          CLEAR mt_selected_rows.
        ENDIF.
      WHEN mc_fc_sort_asc OR mc_fc_sort_dsc.
        mt_sort = VALUE #( ( spos = 1 fieldname = lv_field
          up = xsdbool( iv_fcode = mc_fc_sort_asc ) down = xsdbool( iv_fcode = mc_fc_sort_dsc ) ) ).
      WHEN mc_fc_delete_filter.
        CLEAR mt_filter.
      WHEN mc_fc_sum.
        LOOP AT mt_fieldcatalog ASSIGNING FIELD-SYMBOL(<ls_sum>) WHERE fieldname = lv_field.
          <ls_sum>-do_sum = xsdbool( <ls_sum>-do_sum IS INITIAL ).
        ENDLOOP.
      WHEN mc_fc_subtot.
        mt_sort = VALUE #( ( spos = 1 fieldname = lv_field up = abap_true subtot = abap_true ) ).
      WHEN mc_fc_filter OR mc_fc_find OR mc_fc_current_variant OR mc_fc_load_variant OR mc_fc_save_variant OR mc_fc_maintain_variant.
        mv_layout_dialog = iv_fcode.
        CLEAR mv_layout_error.
    ENDCASE.
    refresh_table_display( ).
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
    IF iv_function = mc_fc_print OR iv_function = mc_fc_pc_file OR iv_function = mc_fc_call_xml_export.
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
    DATA lv_footer TYPE string.

    CASE mv_layout_dialog.
      WHEN mc_fc_filter OR mc_fc_find.
        lv_title = COND #( WHEN mv_layout_dialog = mc_fc_filter THEN 'Filter' ELSE 'Find' ).
        lv_action = COND #( WHEN mv_layout_dialog = mc_fc_filter THEN 'FILTER' ELSE 'FIND' ).
        lv_body = |<label>Column <select name="{ frontend_field_name( 'layout_field' ) }">|.
        LOOP AT mt_fieldcatalog INTO DATA(ls_choice) WHERE tech IS INITIAL AND no_out IS INITIAL.
          lv_body = lv_body && |<option value="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_choice-fieldname ) ) }">{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_choice-fieldname ) ) }</option>|.
        ENDLOOP.
        lv_body = lv_body && |</select></label><label>Text <input name="{ frontend_field_name( 'layout_term' ) }" type="text"></label>|.
        IF mv_layout_dialog = mc_fc_filter.
          lv_body = lv_body
                    && |<label>Comparison <select name="{ frontend_field_name( 'layout_option' ) }"><option>EQ</option><option>NE</option><option>CP</option><option>GE</option><option>LE</option></select></label>|.
        ENDIF.
      WHEN mc_fc_current_variant.
        lv_title = 'Change Layout'.
        lv_action = 'APPLY'.
        LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat) WHERE tech IS INITIAL.
          DATA(lv_heading) = COND string( WHEN ls_fieldcat-coltext IS NOT INITIAL THEN ls_fieldcat-coltext
                                          WHEN ls_fieldcat-scrtext_l IS NOT INITIAL THEN ls_fieldcat-scrtext_l
                                          ELSE ls_fieldcat-fieldname ).
          lv_body = lv_body
                    && |<li><label><input type="checkbox" name="{ frontend_field_name( |layout_col:{ ls_fieldcat-fieldname }| ) }" value="X"{ COND string( WHEN ls_fieldcat-no_out IS INITIAL THEN ` checked` ) }>|
                    && |{ zcl_gg_gui_runtime=>escape_html( lv_heading ) }</label><label>Position <input type="number" min="1" name="{ frontend_field_name( |layout_pos:{ ls_fieldcat-fieldname }| ) }" value="{ sy-tabix }|
                    && |"></label></li>|.
        ENDLOOP.
        lv_body = |<p>Displayed columns</p><ul class="gg-alv-layout-columns">{ lv_body }</ul>|.
      WHEN mc_fc_load_variant OR mc_fc_maintain_variant.
        lv_title = 'Choose Layout'.
        LOOP AT cl_alv_variant=>get_layouts( ms_variant ) INTO DATA(ls_layout).
          DATA(lv_load) = submit_attributes( iv_event  = 'LAYOUT'
                                             iv_param1 = 'LOAD'
                                             iv_param2 = CONV string( ls_layout-variant ) ).
          DATA(lv_manage) = COND string( WHEN mv_layout_dialog = mc_fc_maintain_variant
            THEN |<td><button type="submit" { submit_attributes( iv_event  = 'LAYOUT'
                                                                 iv_param1 = 'DELETE'
                                                                 iv_param2 = CONV string( ls_layout-variant ) ) }>Delete</button></td>| ).
          lv_body = lv_body
                    && |<tr><td><button type="submit" { lv_load }>{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_layout-variant ) ) }</button></td><td>|
                    && |{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_layout-text ) ) }</td><td>{ COND string( WHEN ls_layout-default = abap_true THEN `Default` ) }</td>{ lv_manage }</tr>|.
        ENDLOOP.
        lv_body = COND #( WHEN lv_body IS INITIAL THEN `<p>No layouts saved</p>`
                          ELSE |<table><thead><tr><th scope="col">Layout</th><th scope="col">Description</th><th scope="col">Default</th></tr></thead><tbody>{ lv_body }</tbody></table>| ).
      WHEN mc_fc_save_variant.
        lv_title = 'Save Layout'.
        lv_action = 'SAVE'.
        lv_body = |<label>Layout <input type="text" name="{ frontend_field_name( 'layout_name' ) }" maxlength="12" value="{ zcl_gg_gui_runtime=>escape_html( CONV string( ms_variant-variant ) ) }"></label>|
               && |<label>Description <input type="text" name="{ frontend_field_name( 'layout_text' ) }" maxlength="40" value="{ zcl_gg_gui_runtime=>escape_html( CONV string( ms_variant-text ) ) }"></label>|
               && |<label><input type="checkbox" name="{ frontend_field_name( 'layout_default' ) }" value="X"> Default setting</label>|.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    IF mv_layout_error IS NOT INITIAL.
      lv_body = |<p class="gg-alv-layout-error" role="alert">{ zcl_gg_gui_runtime=>escape_html( mv_layout_error ) }</p>{ lv_body }|.
    ENDIF.
    IF lv_action IS NOT INITIAL.
      DATA(lv_confirm) = submit_attributes( iv_event  = 'LAYOUT'
                                            iv_param1 = lv_action ).
      lv_footer = |<button type="submit" { lv_confirm }>{ COND string( WHEN lv_action = 'SAVE' THEN `Save` ELSE `Apply` ) }</button>|.
    ENDIF.
    DATA(lv_cancel) = submit_attributes( iv_event  = 'LAYOUT'
                                         iv_param1 = 'CANCEL' ).
    result = |<section class="gg-alv-layout-dialog" role="dialog" aria-label="{ lv_title }"><h3>{ lv_title }</h3>{ lv_body }|
          && |<footer>{ lv_footer }<button type="submit" { lv_cancel }>Cancel</button></footer></section>|.
  ENDMETHOD.

  METHOD layout_input.
    READ TABLE mt_layout_input INTO DATA(ls_input) WITH KEY name = iv_name.
    IF sy-subrc = 0.
      rv_value = ls_input-value.
    ENDIF.
  ENDMETHOD.

  METHOD layout_action.
    DATA ls_layout TYPE cl_alv_variant=>ty_layout.

    CASE iv_action.
      WHEN 'FILTER'.
        DATA(lv_filterfield) = CONV lvc_fname( layout_input( 'layout_field' ) ).
        IF line_exists( mt_fieldcatalog[ fieldname = lv_filterfield tech = space ] ).
          DELETE mt_filter WHERE fieldname = lv_filterfield.
          IF layout_input( 'layout_term' ) IS NOT INITIAL.
            APPEND VALUE #( fieldname = lv_filterfield sign = 'I'
              option = layout_input( 'layout_option' ) low = layout_input( 'layout_term' ) ) TO mt_filter.
          ENDIF.
        ENDIF.
      WHEN 'FIND'.
        mv_find_text = layout_input( 'layout_term' ).
      WHEN 'DELETE'.
        IF mv_variant_save IS INITIAL OR iv_name IS INITIAL
            OR ( mv_variant_save = 'U' AND iv_name+0(1) = '/' )
            OR ( mv_variant_save = 'X' AND iv_name+0(1) <> '/' ).
          mv_layout_error = 'This layout cannot be deleted in the save mode'.
          refresh_table_display( ).
          RETURN.
        ENDIF.
        cl_alv_variant=>delete_layout( VALUE #( BASE ms_variant variant = iv_name ) ).
      WHEN 'APPLY'.
        LOOP AT mt_fieldcatalog ASSIGNING FIELD-SYMBOL(<ls_position>) WHERE tech IS INITIAL.
          DATA(lv_pos) = layout_input( |layout_pos:{ <ls_position>-fieldname }| ).
          IF lv_pos IS NOT INITIAL AND lv_pos CO '0123456789'.
            <ls_position>-col_pos = lv_pos.
          ENDIF.
        ENDLOOP.
        SORT mt_fieldcatalog STABLE BY col_pos.
        LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat) WHERE tech IS INITIAL.
          IF layout_input( |layout_col:{ ls_fieldcat-fieldname }| ) IS NOT INITIAL.
            APPEND ls_fieldcat-fieldname TO ls_layout-fields.
          ENDIF.
        ENDLOOP.
        ls_layout-sort = mt_sort.
        apply_layout( ls_layout ).
      WHEN 'SAVE'.
        ls_layout = cl_alv_variant=>layout_of( it_fieldcat = mt_fieldcatalog
                                               it_sort     = mt_sort ).
        ls_layout-variant = to_upper( condense( layout_input( 'layout_name' ) ) ).
        IF ls_layout-variant IS INITIAL.
          mv_layout_error = 'Enter a name for the layout'.
          refresh_table_display( ).
          RETURN.
        ENDIF.
        IF mv_variant_save IS INITIAL OR ( mv_variant_save = 'U' AND ls_layout-variant+0(1) = '/' )
            OR ( mv_variant_save = 'X' AND ls_layout-variant+0(1) <> '/' ).
          mv_layout_error = 'This layout name is not allowed by the save mode'.
          refresh_table_display( ).
          RETURN.
        ENDIF.
        IF ls_layout-variant+0(1) <> '/'.
          ls_layout-username = sy-uname.
        ENDIF.
        ls_layout-report = ms_variant-report.
        ls_layout-handle = ms_variant-handle.
        ls_layout-text = layout_input( 'layout_text' ).
        ls_layout-default = xsdbool( layout_input( 'layout_default' ) IS NOT INITIAL ).
        cl_alv_variant=>save_layout( ls_layout ).
        ms_variant-variant = ls_layout-variant.
        ms_variant-text = ls_layout-text.
      WHEN 'LOAD'.
        ls_layout = cl_alv_variant=>read_layout( VALUE #( BASE ms_variant variant = iv_name ) ).
        IF ls_layout-variant IS NOT INITIAL.
          apply_layout( ls_layout ).
        ENDIF.
    ENDCASE.
    CLEAR: mv_layout_dialog, mv_layout_error.
    refresh_table_display( ).
  ENDMETHOD.

  METHOD apply_layout.
    cl_alv_variant=>apply_layout(
      EXPORTING
        is_layout   = is_layout
      CHANGING
        ct_fieldcat = mt_fieldcatalog
        ct_sort     = mt_sort ).
    IF is_layout-variant IS NOT INITIAL.
      ms_variant-variant = is_layout-variant.
      ms_variant-text = is_layout-text.
    ENDIF.
  ENDMETHOD.

  METHOD render_protocol.
    IF mt_protocol IS INITIAL.
      RETURN.
    ENDIF.
    result = |<ul class="gg-alv-protocol" role="alert" aria-label="Error log">|.
    LOOP AT mt_protocol INTO DATA(ls_message).
      DATA(lv_text) = condense( |{ ls_message-msgv1 } { ls_message-msgv2 } { ls_message-msgv3 } { ls_message-msgv4 }| ).
      IF ls_message-msgid IS NOT INITIAL.
        MESSAGE ID ls_message-msgid TYPE 'S' NUMBER ls_message-msgno
          WITH ls_message-msgv1 ls_message-msgv2 ls_message-msgv3 ls_message-msgv4 INTO lv_text.
      ENDIF.
      result = result && |<li data-row-id="{ ls_message-row_id }" data-fieldname="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_message-fieldname ) ) }">{ zcl_gg_gui_runtime=>escape_html( lv_text ) }</li>|.
    ENDLOOP.
    result = result && '</ul>'.
  ENDMETHOD.

  METHOD set_ready_for_input.
    mv_ready_for_input = i_ready_for_input.
    set_enable( COND #( WHEN i_ready_for_input = 0 THEN space ELSE 'X' ) ).
    refresh_table_display( ).
  ENDMETHOD.

  METHOD set_selected_rows.
    CLEAR mt_selected_rows.
    IF it_row_no IS SUPPLIED.
      mt_selected_rows = it_row_no.
    ELSEIF it_index_rows IS SUPPLIED.
      mt_selected_rows = it_index_rows.
    ENDIF.
    refresh_table_display( ).
  ENDMETHOD.

  METHOD offline.
    e_offline = 0.
  ENDMETHOD.

  METHOD refresh_table_display.
    build_rows( ).
    cl_gui_control=>set_html(
      control = me
      html    = render_model( ) ).
  ENDMETHOD.

  METHOD row_matches.
    result = abap_true.
    LOOP AT mt_filter INTO DATA(ls_filter).
      READ TABLE is_row-cells INTO DATA(ls_cell)
        WITH KEY fieldname = ls_filter-fieldname.
      IF sy-subrc <> 0.
        result = abap_false.
        RETURN.
      ENDIF.
      DATA(lv_low) = CONV string( ls_filter-low ).
      DATA(lv_high) = CONV string( ls_filter-high ).
      SHIFT lv_low RIGHT DELETING TRAILING space.
      SHIFT lv_low LEFT DELETING LEADING space.
      SHIFT lv_high RIGHT DELETING TRAILING space.
      SHIFT lv_high LEFT DELETING LEADING space.
      DATA(lv_match) = cl_gui_control=>compare_option(
        iv_value         = ls_cell-text
        iv_option        = CONV string( ls_filter-option )
        iv_low           = lv_low
        iv_high          = lv_high
        iv_sign          = CONV string( ls_filter-sign )
        iv_unknown_as_eq = abap_true ).
      IF lv_match = abap_false.
        result = abap_false.
        RETURN.
      ENDIF.
    ENDLOOP.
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
      IF ls_left-text = ls_right-text.
        CONTINUE.
      ENDIF.
      IF ls_sort-down = 'X'.
        result = xsdbool( ls_left-text > ls_right-text ).
      ELSE.
        result = xsdbool( ls_left-text < ls_right-text ).
      ENDIF.
      RETURN.
    ENDLOOP.
    result = abap_false.
  ENDMETHOD.

  METHOD apply_criteria.
    DATA lv_index TYPE i.
    DATA lv_count TYPE i.
    DATA ls_left TYPE ty_html_row.
    DATA ls_right TYPE ty_html_row.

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
    lv_count = lines( mt_html_rows ).
    IF lv_count < 2 OR mt_sort IS INITIAL.
      RETURN.
    ENDIF.
    DO lv_count TIMES.
      LOOP AT mt_html_rows INTO ls_left.
        lv_index = sy-tabix.
        IF lv_index >= lv_count.
          CONTINUE.
        ENDIF.
        READ TABLE mt_html_rows INTO ls_right INDEX lv_index + 1.
        DATA(lv_swap) = row_before(
          is_left  = ls_right
          is_right = ls_left ).
        IF lv_swap = abap_true.
          MODIFY mt_html_rows FROM ls_right INDEX lv_index.
          MODIFY mt_html_rows FROM ls_left INDEX lv_index + 1.
        ENDIF.
      ENDLOOP.
    ENDDO.
  ENDMETHOD.

  METHOD build_cell.
    result = VALUE #(
      fieldname       = is_fieldcat-fieldname
      text            = cl_gui_control=>format_external_value(
                     iv_value = iv_value
                     iv_type  = CONV string( is_fieldcat-inttype ) )
      type_class      = COND string(
        WHEN is_fieldcat-inttype = 'I'
          OR is_fieldcat-inttype = 'P'
          OR is_fieldcat-inttype = 'N'
          OR is_fieldcat-inttype = 'F'
          THEN `gg-type-number`
        WHEN is_fieldcat-inttype = 'D' THEN `gg-type-date`
        WHEN is_fieldcat-inttype = 'T' THEN `gg-type-time`
        ELSE `gg-type-text` )
      editable        = xsdbool( is_fieldcat-edit = 'X' )
      checkbox        = xsdbool( is_fieldcat-checkbox = 'X' )
      icon            = xsdbool( is_fieldcat-icon = 'X' )
      symbol          = xsdbool( is_fieldcat-symbol = 'X' )
      exception_light = xsdbool( ms_layout-excp_fname IS NOT INITIAL
                                AND ms_layout-excp_fname = is_fieldcat-fieldname )
      emphasize       = is_fieldcat-emphasize
      f4              = xsdbool( is_fieldcat-f4availabl = 'X' )
      dropdown        = is_fieldcat-drdn_hndl
      total           = xsdbool( is_fieldcat-do_sum = 'X' )
      subtotal        = xsdbool( line_exists( mt_sort[ fieldname = is_fieldcat-fieldname subtot = 'X' ] ) )
      hotspot         = xsdbool( is_fieldcat-hotspot = 'X' ) ).
  ENDMETHOD.

  METHOD apply_row_display.
    apply_row_colors(
      EXPORTING is_source_row = is_source_row
      CHANGING  cs_row        = cs_row ).
    apply_row_styles(
      EXPORTING is_source_row = is_source_row
      CHANGING  cs_row        = cs_row ).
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
    READ TABLE ct_cells ASSIGNING <cell> WITH KEY fieldname = <fieldname>.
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
    <cell>-color_code = |{ lv_color }{ lv_intensity }{ lv_inverse }|.
    <cell>-color_style = lvc_color_style(
      iv_color     = lv_color
      iv_intensity = lv_intensity
      iv_inverse   = lv_inverse ).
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
    CASE lv_style.
      WHEN mc_style_button.
        <cell>-style_button = abap_true.
      WHEN mc_style_disabled.
        <cell>-style_disabled = abap_true.
    ENDCASE.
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
    GET REFERENCE OF it_outtab INTO mt_outtab.
* A grid with a variant key starts with the layout the program names, or with
* the default layout of the key.
    ms_variant = is_variant.
    mv_variant_save = i_save.
    IF ms_variant-report IS NOT INITIAL.
      DATA(ls_initial) = COND cl_alv_variant=>ty_layout(
        WHEN ms_variant-variant IS NOT INITIAL THEN cl_alv_variant=>read_layout( ms_variant )
        WHEN i_default = abap_true THEN cl_alv_variant=>read_default_layout( ms_variant ) ).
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
    LOOP AT <outtab> ASSIGNING <row>.
      ls_row = VALUE #( index = sy-tabix ).
      IF mt_fieldcatalog IS INITIAL.
        APPEND VALUE #( fieldname = `VALUE`
                        text      = |{ <row> }| ) TO ls_row-cells.
      ELSE.
        lv_has_component = abap_false.
        LOOP AT mt_fieldcatalog INTO ls_fieldcat.
          IF ls_fieldcat-no_out IS INITIAL AND ls_fieldcat-tech IS INITIAL.
            ASSIGN COMPONENT ls_fieldcat-fieldname OF STRUCTURE <row> TO <component>.
            IF sy-subrc = 0.
              ls_cell = build_cell( is_fieldcat = ls_fieldcat
                                    iv_value    = |{ <component> }| ).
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
          <ls_pending>-text = ls_frontend_cell-value.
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
      iv_total    = is_cell-total
      iv_subtotal = is_cell-subtotal
      iv_hotspot  = is_cell-hotspot
      iv_readonly = xsdbool( is_cell-editable = abap_false ) ).
    DATA(lv_bad) = xsdbool( line_exists( mt_protocol[ row_id = is_row-index fieldname = is_cell-fieldname msgty = 'E' ] ) ).
    IF lv_bad = abap_true.
      lv_cell_state_class = lv_cell_state_class && ' gg-state-error'.
    ENDIF.
    IF mv_find_text IS NOT INITIAL AND is_cell-text CS mv_find_text.
      lv_cell_state_class = lv_cell_state_class && ' gg-state-found'.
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
    result = |<td{ lv_double_click }{ lv_context }{ COND string( WHEN lv_bad = abap_true THEN ` aria-invalid="true"` ) } class="gg-grid-cell { lv_cell_state_class } { is_cell-type_class }{ lv_disabled_class }" |
             && |data-subtotal="{ COND string( WHEN is_cell-subtotal = abap_true THEN 'true' ELSE 'false' ) }" data-emphasize="{ zcl_gg_gui_runtime=>escape_html( is_cell-emphasize ) }" |
             && |data-lvc-color="{ zcl_gg_gui_runtime=>escape_html( lv_cell_color_code ) }" data-lvc-style="{ lv_lvc_style }" style="{ lv_cell_color_style }|
             && |"{ COND string( WHEN is_cell-f4 = abap_true THEN ` data-f4="true"` ELSE `` ) } data-fieldname="{ zcl_gg_gui_runtime=>escape_html( CONV string( is_cell-fieldname ) ) }">{ lv_cell_content }</td>|.
  ENDMETHOD.

  METHOD render_cell_content.
    DATA(lv_name) = cell_name( iv_row_index = iv_row_index
                               iv_fieldname = is_cell-fieldname ).
    DATA(lv_row_text) = |{ iv_row_index }|.
    DATA(lv_fieldname) = CONV string( is_cell-fieldname ).
    IF is_cell-dropdown > 0.
      result = |<select name="{ lv_name }" aria-label="{ zcl_gg_gui_runtime=>escape_html( CONV string( is_cell-fieldname ) ) } row { iv_row_index }|
               && |"{ COND string( WHEN is_cell-style_disabled = abap_true THEN ` disabled aria-disabled="true"` ELSE `` ) }>|.
      LOOP AT mt_drop_down INTO DATA(ls_drop) WHERE handle = is_cell-dropdown.
        result = result
                 && |<option value="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_drop-value ) ) }"{ COND string( WHEN ls_drop-value = is_cell-text THEN ` selected` ELSE `` ) }>|
                 && |{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_drop-value ) ) }</option>|.
      ENDLOOP.
      result = result && `</select>`.
    ELSEIF is_cell-checkbox = abap_true.
      IF control_id IS NOT INITIAL.
        result = |<input type="hidden" name="{ lv_name }" value="">|.
      ENDIF.
      result = |{ result }<input type="checkbox" value="X" name="{ lv_name }" aria-label="{ zcl_gg_gui_runtime=>escape_html( CONV string( is_cell-fieldname ) ) } row { iv_row_index }|
               && |"{ COND string( WHEN is_cell-text = 'X' OR is_cell-text = '1' THEN ` checked` ELSE `` ) }{ COND string( WHEN is_cell-style_disabled = abap_true THEN ` disabled aria-disabled="true"` ELSE `` ) }>|.
    ELSEIF is_cell-editable = abap_true.
      result = |<input type="text" name="{ lv_name }" value="{ zcl_gg_gui_runtime=>escape_html( is_cell-text ) }" aria-label="{ zcl_gg_gui_runtime=>escape_html( CONV string( is_cell-fieldname ) ) } row { iv_row_index }|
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
    ELSEIF is_cell-icon = abap_true.
      result = alv_icon_html( is_cell-text ).
    ELSEIF is_cell-symbol = abap_true.
      result = alv_symbol_html( is_cell-text ).
    ELSE.
      result = zcl_gg_gui_runtime=>escape_html( is_cell-text ).
    ENDIF.
  ENDMETHOD.

  METHOD render_aggregate_row.
    DATA lv_total TYPE decfloat34.
    DATA lv_total_decimals TYPE i.
    DATA lv_total_sample TYPE string.
    DATA lv_value TYPE string.
    DATA lv_is_subtotal TYPE abap_bool.
    DATA lv_cell_state_class TYPE string.
    DATA lv_data_subtotal TYPE string.

    lv_is_subtotal = xsdbool( iv_subtotal_field IS NOT INITIAL ).
    IF lv_is_subtotal = abap_true.
      result = |<tr class="gg-grid-subtotal gg-state-subtotal" data-subtotal-field="{ zcl_gg_gui_runtime=>escape_html( CONV string( iv_subtotal_field ) ) }" |
               && |data-subtotal-value="{ zcl_gg_gui_runtime=>escape_html( iv_subtotal_value ) }">{ COND string( WHEN ms_layout-no_rowmark = abap_false THEN `<th scope="row">Subtotal</th>` ) }|.
    ELSE.
      result = |<tr class="gg-grid-total gg-state-total">{ COND string( WHEN ms_layout-no_rowmark = abap_false THEN `<th scope="row">Total</th>` ) }|.
    ENDIF.
    LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat).
      IF ls_fieldcat-no_out IS NOT INITIAL OR ls_fieldcat-tech IS NOT INITIAL.
        CONTINUE.
      ENDIF.
      CLEAR lv_value.
      IF lv_is_subtotal = abap_true
          AND ls_fieldcat-fieldname = iv_subtotal_field.
        lv_value = iv_subtotal_value.
      ELSEIF ls_fieldcat-do_sum = 'X'.
        CLEAR: lv_total, lv_total_sample.
        LOOP AT it_rows INTO DATA(ls_row).
          READ TABLE ls_row-cells INTO DATA(ls_cell)
            WITH KEY fieldname = ls_fieldcat-fieldname.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.
          IF lv_total_sample IS INITIAL.
            lv_total_sample = ls_cell-text.
          ENDIF.
          TRY.
              lv_total = lv_total + CONV decfloat34( ls_cell-text ).
            CATCH cx_root.
              CONTINUE.
          ENDTRY.
        ENDLOOP.
        IF ls_fieldcat-qfieldname IS NOT INITIAL.
          lv_total_decimals = 0.
        ELSEIF ls_fieldcat-decimals_o IS NOT INITIAL.
          lv_total_decimals = ls_fieldcat-decimals_o.
        ELSE.
          lv_total_decimals = -1.
        ENDIF.
        lv_value = cl_gui_control=>format_total_value(
          iv_value    = lv_total
          iv_decimals = lv_total_decimals
          iv_sample   = lv_total_sample ).
      ELSE.
        lv_value = '-'.
      ENDIF.
      lv_cell_state_class = cl_gui_control=>state_class(
        iv_total    = xsdbool( lv_is_subtotal = abap_false )
        iv_subtotal = lv_is_subtotal ).
      lv_data_subtotal = COND string(
        WHEN lv_is_subtotal = abap_true THEN 'true'
        ELSE 'false' ).
      result = result
               && |<td class="gg-grid-cell { lv_cell_state_class } gg-grid-total-cell" data-subtotal="{ lv_data_subtotal }" data-fieldname="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_fieldcat-fieldname ) ) }">|
               && |{ zcl_gg_gui_runtime=>escape_html( lv_value ) }</td>|.
    ENDLOOP.
    result = result && '</tr>'.
  ENDMETHOD.

  METHOD render_toolbar.
    DATA lt_standard TYPE ttb_button.
    DATA lv_buttons TYPE string.

    IF ms_layout-no_toolbar = abap_true.
      RETURN.
    ENDIF.
    lt_standard = VALUE #(
      ( function = '&REFRESH' quickinfo = 'Refresh' icon = 'refresh' )
      ( function = '&SORT_ASC' quickinfo = 'Sort ascending' icon = 'arrow-bar-to-up' )
      ( function = '&SORT_DSC' quickinfo = 'Sort descending' icon = 'arrow-bar-to-down' )
      ( function = '&FIND' quickinfo = 'Find' icon = 'search' )
      ( function = '&FILTER' quickinfo = 'Filter' icon = 'search-plus' )
      ( function = '&SUMC' quickinfo = 'Sum' icon = 'database' )
      ( function = '&SUBTOT' quickinfo = 'Subtotals' icon = 'folder' )
      ( function = '&PRINT' quickinfo = 'Print' icon = 'printer' )
      ( function = '&XML' quickinfo = 'XML export' icon = 'file-arrow-down' )
      ( function = '&PC' quickinfo = 'Export to file' icon = 'file-arrow-down' )
      ( function = '&COL0' quickinfo = 'Change layout' icon = 'screen' )
      ( function = '&LOAD' quickinfo = 'Choose layout' icon = 'folder-open' )
      ( function = '&MAINTAIN' quickinfo = 'Manage layouts' icon = 'settings' )
      ( function = '&SAVE' quickinfo = 'Save layout' icon = 'device-floppy' )
      ( function = '&ALL' quickinfo = 'Select all' icon = 'circle-check' )
      ( function = '&LOCAL&APPEND' quickinfo = 'Insert row' icon = 'plus' )
      ( function = '&LOCAL&DELETE_ROW' quickinfo = 'Delete row' icon = 'trash' )
      ( function = '&UNDO' quickinfo = 'Undo' icon = 'arrow-back-up' )
      ( function = '&HELP' quickinfo = 'Help' icon = 'help-circle' ) ).
    IF NOT line_exists( mt_toolbar_excluding[ table_line = mc_fc_excl_all ] ).
      LOOP AT lt_standard INTO DATA(ls_standard).
        IF line_exists( mt_toolbar_excluding[ table_line = ls_standard-function ] )
            OR ( ls_standard-function = mc_fc_load_variant AND ms_variant-report IS INITIAL )
            OR ( ls_standard-function = mc_fc_save_variant
                 AND ( ms_variant-report IS INITIAL OR mv_variant_save IS INITIAL ) ).
          CONTINUE.
        ENDIF.
        lv_buttons = lv_buttons
                     && |<button class="gg-alv-tool-button" type="submit" { function_attributes( CONV #( ls_standard-function ) ) } title="{ ls_standard-quickinfo }" aria-label="{ ls_standard-quickinfo }">|
                     && |{ zcl_gg_host_icons=>icon( iv_name = CONV string( ls_standard-icon ) ) }</button>|.
      ENDLOOP.
    ENDIF.
* Application functions follow the standard ones, to the right of the
* ALV functions.
    LOOP AT mt_toolbar INTO DATA(ls_button).
      IF ls_button-butn_type = cntb_btype_sep.
        lv_buttons = lv_buttons && |<span class="gg-toolbar-separator" role="separator" aria-orientation="vertical"></span>|.
        CONTINUE.
      ENDIF.
      DATA(lv_label) = COND string( WHEN ls_button-text IS INITIAL
                                    THEN ls_button-quickinfo
                                    ELSE ls_button-text ).
      DATA(lv_button_attrs) = COND string( WHEN ls_button-butn_type = 1 OR ls_button-butn_type = 2
        THEN submit_attributes( iv_event  = 'MENU'
                                iv_param1 = CONV string( ls_button-function ) )
        ELSE function_attributes( CONV #( ls_button-function ) ) ).
      lv_buttons = lv_buttons
                   && |<button type="submit" { lv_button_attrs } title="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_button-quickinfo ) ) }" aria-label="{ zcl_gg_gui_runtime=>escape_html( lv_label ) }|
                   && |"{ COND string( WHEN ls_button-disabled IS NOT INITIAL THEN ` disabled aria-disabled="true"` ELSE `` ) }>{ zcl_gg_gui_runtime=>escape_html( lv_label ) }</button>|.
    ENDLOOP.
    IF lv_buttons IS NOT INITIAL.
      result = |<div class="gg-alv-toolbar" role="toolbar" aria-label="ALV toolbar" data-toolbar-scope="control">{ lv_buttons }</div>|.
    ENDIF.
  ENDMETHOD.

  METHOD render_model.
    DATA lv_has_total TYPE abap_bool.
    DATA lv_subtotal_field TYPE lvc_fname.
    DATA lv_subtotal_value TYPE string.
    DATA lt_subtotal_rows TYPE ty_html_rows.
    DATA ls_subtotal_sort TYPE lvc_s_sort.
    DATA lv_toolbar TYPE string.
    DATA lv_row_marks TYPE abap_bool.
    DATA lv_title TYPE lvc_title.

    lv_has_total = xsdbool( line_exists( mt_fieldcatalog[ do_sum = 'X' ] ) ).
    READ TABLE mt_sort INTO ls_subtotal_sort WITH KEY subtot = 'X'.
    IF sy-subrc = 0.
      lv_subtotal_field = ls_subtotal_sort-fieldname.
    ENDIF.
    lv_toolbar = render_toolbar( ).
    lv_row_marks = xsdbool( ms_layout-no_rowmark = abap_false ).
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
    result = |<section class="gg-alv" aria-label="ALV grid"><header><h2>{ zcl_gg_gui_runtime=>escape_html( CONV string( lv_title ) ) }</h2></header>|
             && |{ COND string( WHEN control_id IS NOT INITIAL THEN |<input type="hidden" name="{ frontend_field_name( 'present' ) }" value="X">| ) }{ render_protocol( ) }|
             && |{ COND string( WHEN mv_toolbar_visible = abap_true THEN lv_toolbar ELSE `` ) }{ render_layout_dialog( ) }{ mv_menu_html }<div class="gg-alv-grid-area"{ lv_grid_drop }><table data-sortable="true" |
             && |data-zebra="{ COND string( WHEN ms_layout-zebra = abap_true THEN `true` ELSE `false` ) }" data-field-count="{ lines( mt_fieldcatalog ) }" data-ready-for-input="{ mv_ready_for_input }" |
             && |data-filtered-rows="{ lines( mt_filtered_entries ) }" data-variant="{ zcl_gg_gui_runtime=>escape_html( CONV string( ms_variant-variant ) ) }|
             && |"{ COND string( WHEN lv_title IS NOT INITIAL THEN | aria-label="{ zcl_gg_gui_runtime=>escape_html( CONV string( lv_title ) ) }"| ) }><thead><tr>|
             && |{ COND string( WHEN lv_row_marks = abap_true THEN `<th scope="col" class="gg-alv-selector"><span class="gg-sr-only">Row selection</span></th>` ) }|.
    LOOP AT mt_fieldcatalog INTO DATA(ls_fieldcat).
      IF ls_fieldcat-no_out IS INITIAL AND ls_fieldcat-tech IS INITIAL.
        DATA(lv_heading) = ls_fieldcat-coltext.
        IF lv_heading IS INITIAL.
          lv_heading = ls_fieldcat-scrtext_l.
        ENDIF.
        IF lv_heading IS INITIAL.
          lv_heading = ls_fieldcat-fieldname.
        ENDIF.
        result = result
                 && |<th class="gg-grid-column { cl_gui_control=>state_class( iv_total = xsdbool( ls_fieldcat-do_sum = 'X' ) ) }" scope="col" |
                 && |data-fieldname="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_fieldcat-fieldname ) ) }" data-inttype="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_fieldcat-inttype ) ) }" |
                 && |data-sortable="true">{ zcl_gg_gui_runtime=>escape_html( CONV string( lv_heading ) ) }</th>|.
      ENDIF.
    ENDLOOP.
    result = result && |</tr></thead><tbody>|.
    LOOP AT mt_html_rows INTO DATA(ls_row).
      IF lv_subtotal_field IS NOT INITIAL.
        READ TABLE ls_row-cells INTO DATA(ls_subtotal_cell)
          WITH KEY fieldname = lv_subtotal_field.
        IF sy-subrc = 0.
          IF lt_subtotal_rows IS NOT INITIAL
              AND ls_subtotal_cell-text <> lv_subtotal_value.
            result = result && render_aggregate_row(
              it_rows           = lt_subtotal_rows
              iv_subtotal_field = lv_subtotal_field
              iv_subtotal_value = lv_subtotal_value ).
            CLEAR lt_subtotal_rows.
          ENDIF.
          lv_subtotal_value = ls_subtotal_cell-text.
          APPEND ls_row TO lt_subtotal_rows.
        ENDIF.
      ENDIF.
      DATA(lv_selected) = xsdbool( line_exists( mt_selected_rows[ index = ls_row-index ] ) ).
      DATA(lv_row_state_class) = cl_gui_control=>state_class( iv_selected = lv_selected ).
      DATA(lv_row_color_attr) = COND string(
        WHEN ls_row-color_style IS INITIAL THEN ``
        ELSE | style="{ ls_row-color_style }" data-lvc-color="{ zcl_gg_gui_runtime=>escape_html( ls_row-color_code ) }"| ).
      DATA(lv_row_drop) = cl_gui_control=>drop_attributes( handle     = ms_layout-s_dragdrop-row_ddid
                                                           control_id = control_id
                                                           row        = CONV string( ls_row-index ) ).
      DATA(lv_row_drag) = cl_gui_control=>drag_attributes( handle = ms_layout-s_dragdrop-row_ddid
        control_id                                                = control_id
                                                           key    = |{ ls_row-index }| ).
      IF lv_row_drag IS NOT INITIAL.
        REPLACE FIRST OCCURRENCE OF ' tabindex="0"' IN lv_row_drop WITH ''.
      ENDIF.
      result = result
               && |<tr class="gg-grid-row { lv_row_state_class }" data-row-index="{ ls_row-index }" data-lvc-color="{ zcl_gg_gui_runtime=>escape_html( ls_row-color_code ) }" |
               && |aria-selected="{ COND string( WHEN lv_selected = abap_true THEN `true` ELSE `false` ) }"{ COND string( WHEN lv_selected = abap_true THEN ` selected` ELSE `` ) }{ lv_row_color_attr }{ lv_row_drag }|
               && |{ lv_row_drop }>|.
      IF lv_row_marks = abap_true.
        result = result
                 && |<td class="gg-grid-cell { cl_gui_control=>state_class( iv_selected = lv_selected ) }" style="{ ls_row-color_style }"><button type="button" class="gg-alv-row-selector" data-gg-row-select |
                 && |aria-label="Select row { ls_row-index }" aria-pressed="{ COND string( WHEN lv_selected = abap_true THEN `true` ELSE `false` ) }" style="width:1.5em;padding:0" aria-keyshortcuts="Space">&#9656;|
                 && |</button><input type="hidden" name="{ COND string( WHEN control_id IS INITIAL THEN |gg-alv-row-{ ls_row-index }| ELSE frontend_field_name( |row:{ ls_row-index }| ) ) }" value="{ ls_row-index }|
                 && |"{ COND string( WHEN lv_selected = abap_true THEN `` ELSE ` disabled` ) }></td>|.
      ENDIF.
      LOOP AT ls_row-cells INTO DATA(ls_cell).
        result = result && render_cell(
          is_row  = ls_row
          is_cell = ls_cell ).
      ENDLOOP.
      result = result && |</tr>|.
    ENDLOOP.
    IF lt_subtotal_rows IS NOT INITIAL.
      result = result && render_aggregate_row(
        it_rows           = lt_subtotal_rows
        iv_subtotal_field = lv_subtotal_field
        iv_subtotal_value = lv_subtotal_value ).
    ENDIF.
    result = result && |</tbody>|.
    IF lv_has_total = abap_true.
      result = result && '<tfoot>' && render_aggregate_row( it_rows = mt_html_rows ) && '</tfoot>'.
    ENDIF.
    result = result && |</table></div></section>|.
  ENDMETHOD.

  METHOD get_selected_rows.
    et_index_rows = mt_selected_rows.
    CLEAR et_row_no.
    LOOP AT mt_selected_rows INTO DATA(ls_selected_row).
      APPEND VALUE #( row_id = ls_selected_row-index ) TO et_row_no.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
