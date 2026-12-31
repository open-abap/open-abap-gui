INTERFACE zif_gg_dynpro_types_v1 PUBLIC.

* Versioned vocabulary shared by a dialog program and its dynpro renderer.

  TYPES ty_screen_number TYPE n LENGTH 4.
* ty_name is a dictionary object name. ty_field_name identifies a screen
* element, RPY_DYFATC-NAME, which may be qualified STRUCTURE-COMPONENT.
  TYPES ty_name          TYPE c LENGTH 30.
  TYPES ty_field_name    TYPE c LENGTH 132.
  TYPES ty_program       TYPE c LENGTH 40.
  TYPES ty_module_name   TYPE c LENGTH 30.
  TYPES ty_group         TYPE c LENGTH 4.
  TYPES ty_modif_id      TYPE c LENGTH 3.
  TYPES ty_ucomm         TYPE c LENGTH 70.

  TYPES: BEGIN OF ty_fixed_value,
           key  TYPE string,
           text TYPE string,
         END OF ty_fixed_value.
  TYPES ty_fixed_values TYPE STANDARD TABLE OF ty_fixed_value
    WITH DEFAULT KEY.

  TYPES: BEGIN OF ty_data_type,
           rollname TYPE ty_name,
           typ      TYPE string,
           length   TYPE i,
           decimals TYPE i,
         END OF ty_data_type.

  TYPES: BEGIN OF ty_position,
           row    TYPE i,
           column TYPE i,
           width  TYPE i,
           height TYPE i,
         END OF ty_position.

* modif_id is the field's modification group 1, SCREEN-GROUP1; group2 to
* group4 are its groups 2 to 4, SCREEN-GROUP2 to SCREEN-GROUP4.
  TYPES: BEGIN OF ty_control,
           name     TYPE ty_field_name,
           position TYPE ty_position,
           modif_id TYPE ty_modif_id,
           group2   TYPE ty_modif_id,
           group3   TYPE ty_modif_id,
           group4   TYPE ty_modif_id,
         END OF ty_control.

* ok_code names the screen's OK-code field, the one the host fills with the
* function code before PAI. A screen without one gets GV_OK_CODE.
  TYPES: BEGIN OF ty_screen,
           number      TYPE ty_screen_number,
           title       TYPE string,
           next_screen TYPE ty_screen_number,
           modal       TYPE abap_bool,
           width       TYPE i,
           height      TYPE i,
           ok_code     TYPE ty_field_name,
         END OF ty_screen.

* Definitions consumed by the operation-specific builder methods.
  TYPES: BEGIN OF ty_input_field,
           control      TYPE ty_control,
           data_type    TYPE ty_data_type,
           search_help  TYPE ty_name,
           uppercase    TYPE abap_bool,
           required     TYPE abap_bool,
           value_check  TYPE abap_bool,
           value_help   TYPE abap_bool,
           filter_help  TYPE abap_bool,
           paired_radio TYPE ty_field_name,
           password     TYPE abap_bool,
           context_menu TYPE abap_bool,
         END OF ty_input_field.

  TYPES: BEGIN OF ty_output_field,
           control   TYPE ty_control,
           data_type TYPE ty_data_type,
         END OF ty_output_field.

  TYPES: BEGIN OF ty_text,
           control TYPE ty_control,
           text    TYPE string,
         END OF ty_text.

  TYPES: BEGIN OF ty_pushbutton,
           control      TYPE ty_control,
           text         TYPE string,
           ucomm        TYPE ty_ucomm,
           exit_command TYPE abap_bool,
         END OF ty_pushbutton.

  TYPES: BEGIN OF ty_checkbox,
           control TYPE ty_control,
           text    TYPE string,
           ucomm   TYPE ty_ucomm,
         END OF ty_checkbox.

  TYPES: BEGIN OF ty_radiobutton,
           control TYPE ty_control,
           text    TYPE string,
           group   TYPE ty_group,
           ucomm   TYPE ty_ucomm,
         END OF ty_radiobutton.

  TYPES: BEGIN OF ty_listbox,
           control      TYPE ty_control,
           data_type    TYPE ty_data_type,
           fixed_values TYPE ty_fixed_values,
           ucomm        TYPE ty_ucomm,
         END OF ty_listbox.

  TYPES: BEGIN OF ty_box,
           control TYPE ty_control,
           text    TYPE string,
         END OF ty_box.

  TYPES: BEGIN OF ty_subscreen_area,
           control      TYPE ty_control,
           subscreen    TYPE ty_screen_number,
           screen_field TYPE ty_field_name,
         END OF ty_subscreen_area.

* The Screen Painter resizing attributes. A resizable control grows and shrinks
* with the window in that direction, never below its minimum size, which is in
* pixels like the position.
  TYPES: BEGIN OF ty_resizing,
           vertical   TYPE abap_bool,
           horizontal TYPE abap_bool,
           min_height TYPE i,
           min_width  TYPE i,
         END OF ty_resizing.

  TYPES: BEGIN OF ty_custom_control,
           control  TYPE ty_control,
           resizing TYPE ty_resizing,
         END OF ty_custom_control.

  TYPES: BEGIN OF ty_tabstrip,
           control TYPE ty_control,
           ucomm   TYPE ty_ucomm,
         END OF ty_tabstrip.

  TYPES: BEGIN OF ty_tab,
           control   TYPE ty_control,
           tabstrip  TYPE ty_field_name,
           text      TYPE string,
           subscreen TYPE ty_screen_number,
           ucomm     TYPE ty_ucomm,
         END OF ty_tab.

  TYPES: BEGIN OF ty_table_control,
           control        TYPE ty_control,
           visible_rows   TYPE i,
           selection_mode TYPE string,
           with_hscroll   TYPE abap_bool,
           with_vscroll   TYPE abap_bool,
         END OF ty_table_control.

  TYPES: BEGIN OF ty_table_column,
           table_control TYPE ty_field_name,
           name          TYPE ty_field_name,
           state_name    TYPE ty_field_name,
           title         TYPE string,
           data_type     TYPE ty_data_type,
           width         TYPE i,
           input         TYPE abap_bool,
           required      TYPE abap_bool,
           checkbox      TYPE abap_bool,
           uppercase     TYPE abap_bool,
         END OF ty_table_column.

* Dynpro flow-logic instructions. The builder preserves their order and
* nesting within PBO, PAI, POV and POH processing blocks.
  TYPES: BEGIN OF ty_flow_module,
           name                TYPE ty_module_name,
           on_input            TYPE abap_bool,
           on_request          TYPE abap_bool,
           on_chain_input      TYPE abap_bool,
           on_chain_request    TYPE abap_bool,
           at_exit_command     TYPE abap_bool,
           at_cursor_selection TYPE abap_bool,
         END OF ty_flow_module.

  TYPES: BEGIN OF ty_table_loop,
           table_control TYPE ty_field_name,
         END OF ty_table_loop.

  TYPES: BEGIN OF ty_subscreen_call,
           area         TYPE ty_field_name,
           program      TYPE ty_program,
           screen       TYPE ty_screen_number,
           screen_field TYPE ty_field_name,
         END OF ty_subscreen_call.

* Context supplied for each MODULE invocation. table_control and row are
* initial outside a table-control loop; loop_index corresponds to sy-stepl.
  TYPES: BEGIN OF ty_module_context,
           screen        TYPE ty_screen_number,
           module        TYPE ty_module_name,
           field         TYPE ty_field_name,
           table_control TYPE ty_field_name,
           row           TYPE i,
           loop_index    TYPE i,
           loop_lines    TYPE i,
* sy-loopc: the lines the table control shows, kept after the loop.
           loop_count    TYPE i,
           ucomm         TYPE ty_ucomm,
           cursor_field  TYPE ty_field_name,
           cursor_row    TYPE i,
         END OF ty_module_context.

* Current program data. row is zero for ordinary controls and one-based for
* table-control rows; container identifies the table control when applicable.
* text is what a value help shows for the value, when it shows more.
  TYPES: BEGIN OF ty_value,
           container TYPE ty_field_name,
           name      TYPE ty_field_name,
           row       TYPE i,
           value     TYPE string,
           text      TYPE string,
         END OF ty_value.
  TYPES ty_values TYPE SORTED TABLE OF ty_value
    WITH UNIQUE KEY container name row.

  TYPES: BEGIN OF ty_table_runtime,
           lines        TYPE i,
           top_line     TYPE i,
           current_line TYPE i,
         END OF ty_table_runtime.

  TYPES: BEGIN OF ty_tabstrip_runtime,
           activetab TYPE ty_name,
         END OF ty_tabstrip_runtime.

* Mutable SCREEN-like state, seeded from the definition before every PBO.
* modif_id is SCREEN-GROUP1 and group2 to group4 are SCREEN-GROUP2 to
* SCREEN-GROUP4, the modification groups; group1 is the radio group.
  TYPES: BEGIN OF ty_state,
           container         TYPE ty_field_name,
           name              TYPE ty_field_name,
           row               TYPE i,
           text              TYPE string,
           fixed_values      TYPE ty_fixed_values,
           modif_id          TYPE ty_modif_id,
           group1            TYPE ty_group,
           group2            TYPE ty_modif_id,
           group3            TYPE ty_modif_id,
           group4            TYPE ty_modif_id,
           visible           TYPE abap_bool,
           enabled           TYPE abap_bool,
           input             TYPE abap_bool,
           output            TYPE abap_bool,
           required          TYPE abap_bool,
           recommended       TYPE abap_bool,
           intensified       TYPE abap_bool,
           no_display        TYPE abap_bool,
           password          TYPE abap_bool,
           value_help        TYPE abap_bool,
           subscreen_program TYPE ty_program,
           subscreen         TYPE ty_screen_number,
         END OF ty_state.
  TYPES ty_states TYPE SORTED TABLE OF ty_state
    WITH UNIQUE KEY container name row.

ENDINTERFACE.
