INTERFACE if_salv_c_function_tree PUBLIC.

  CONSTANTS expand TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_expand.
  CONSTANTS collapse TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_collapse.
  CONSTANTS find TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_find.
  CONSTANTS agg_average TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_calculate_avg.
  CONSTANTS agg_totals TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_calculate_sum.
  CONSTANTS agg_max TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_calculate_max.
  CONSTANTS agg_min TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_calculate_min.
  CONSTANTS print_view TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_print_back.
  CONSTANTS print_all TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_print_back_all.
  CONSTANTS print_view_preview TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_print_prev.
  CONSTANTS print_all_preview TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_print_prev_all.
  CONSTANTS layout_change TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_current_variant.
  CONSTANTS layout_load TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_load_variant.
  CONSTANTS layout_save TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_save_variant.
  CONSTANTS layout_maintain TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_maintain_variant.
  CONSTANTS agg TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_calculate.
  CONSTANTS optimize TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_col_optimize.
  CONSTANTS invisible TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_col_invisible.
  CONSTANTS help TYPE salv_de_function VALUE cl_alv_tree_base=>mc_fc_help.

ENDINTERFACE.
