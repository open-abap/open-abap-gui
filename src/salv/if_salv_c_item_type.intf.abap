INTERFACE if_salv_c_item_type PUBLIC.

  CONSTANTS default TYPE salv_de_constant VALUE 0.
  CONSTANTS text TYPE salv_de_constant VALUE cl_gui_column_tree=>item_class_text.
  CONSTANTS checkbox TYPE salv_de_constant VALUE cl_gui_column_tree=>item_class_checkbox.
  CONSTANTS button TYPE salv_de_constant VALUE cl_gui_column_tree=>item_class_button.
  CONSTANTS link TYPE salv_de_constant VALUE cl_gui_column_tree=>item_class_link.

ENDINTERFACE.
