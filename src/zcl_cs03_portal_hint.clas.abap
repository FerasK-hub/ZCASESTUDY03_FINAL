CLASS zcl_cs03_portal_hint DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
ENDCLASS.

CLASS zcl_cs03_portal_hint IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    CLEAR et_requested_orig_elements.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES: BEGIN OF ty_hint,
             portalpasswordhint TYPE c LENGTH 80,
           END OF ty_hint.
    DATA lt_hints TYPE STANDARD TABLE OF ty_hint WITH EMPTY KEY.
    CONSTANTS lc_hint TYPE c LENGTH 80
      VALUE 'Das Passwort über „Portal-Passwort setzen“ anlegen.'.

    DO lines( it_original_data ) TIMES.
      APPEND VALUE #( portalpasswordhint = lc_hint ) TO lt_hints.
    ENDDO.

    ct_calculated_data = CORRESPONDING #( lt_hints ).
  ENDMETHOD.
ENDCLASS.

