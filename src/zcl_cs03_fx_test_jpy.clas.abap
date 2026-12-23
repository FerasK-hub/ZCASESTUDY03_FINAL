CLASS zcl_cs03_fx_test_jpy DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_fx_test_jpy IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    CONSTANTS lc_date TYPE d VALUE '20251209'.

    DATA(ls_same) = zcl_cs03_currency=>convert(
      iv_amount = '1.23' iv_source = 'JPY' iv_target = 'JPY' iv_date = lc_date ).
    DATA(lv_yen) = zcl_cs03_currency=>to_external_amount(
      iv_amount = CONV decfloat34( ls_same-amount ) iv_currency = 'JPY' ).
    IF ls_same-ok = abap_true AND lv_yen = 123.
      out->write( 'JPY-Skalierung: OK (SAP 1.23 = 123 JPY)' ).
    ELSE.
      out->write( 'JPY-Skalierung: Fehler' ).
      RETURN.
    ENDIF.

    DATA(ls_eur_jpy) = zcl_cs03_currency=>convert(
      iv_amount = 100 iv_source = 'EUR' iv_target = 'JPY' iv_date = lc_date ).
    IF ls_eur_jpy-ok <> abap_true.
      out->write( |EUR -> JPY: Fehler { ls_eur_jpy-error_number }| ).
      RETURN.
    ENDIF.
    lv_yen = zcl_cs03_currency=>to_external_amount(
      iv_amount = CONV decfloat34( ls_eur_jpy-amount ) iv_currency = 'JPY' ).
    DATA(lv_expected) = round( val = 100 * ls_eur_jpy-rate dec = 0
      mode = cl_abap_math=>round_half_up ).
    out->write( |100 EUR = { lv_yen DECIMALS = 0 NUMBER = USER } JPY| ).
    out->write( |Kurs { ls_eur_jpy-rate }, Datum { ls_eur_jpy-rate_date DATE = ISO }| ).
    IF lv_yen = lv_expected.
      out->write( 'EUR -> JPY: OK' ).
    ELSE.
      out->write( 'EUR -> JPY: Fehler bei der Skalierung' ).
      RETURN.
    ENDIF.

    DATA(ls_jpy_eur) = zcl_cs03_currency=>convert(
      iv_amount = CONV zcs03_customers-sales_volume( ls_eur_jpy-amount )
      iv_source = 'JPY' iv_target = 'EUR' iv_date = lc_date ).
    IF ls_jpy_eur-ok = abap_true.
      DATA(lv_expected_eur) = round( val = lv_yen * ls_jpy_eur-rate dec = 2
        mode = cl_abap_math=>round_half_up ).
      out->write( |Rueckrechnung: { ls_jpy_eur-amount DECIMALS = 2 NUMBER = USER } EUR| ).
      IF ls_jpy_eur-amount = lv_expected_eur.
        out->write( 'JPY -> EUR: OK' ).
      ELSE.
        out->write( 'JPY -> EUR: Fehler bei der Skalierung' ).
      ENDIF.
    ELSE.
      out->write( |JPY -> EUR: Fehler { ls_jpy_eur-error_number }| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

