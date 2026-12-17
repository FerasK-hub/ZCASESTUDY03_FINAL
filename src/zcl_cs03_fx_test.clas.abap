CLASS zcl_cs03_fx_test DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_fx_test IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(ls_result) = zcl_cs03_currency=>convert(
      iv_amount = '100.00'
      iv_source = 'EUR'
      iv_target = 'USD'
      iv_date   = '20251209' ).

    out->write( ls_result ).
    IF ls_result-ok = abap_false.
      MESSAGE ID 'ZCS03_IMPLOG' TYPE 'I'
        NUMBER ls_result-error_number WITH 'EUR' 'USD'
        INTO DATA(lv_error).
      out->write( lv_error ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

