CLASS zcl_cs03_customiz_setup DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_customiz_setup IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(lv_pattern) =
      '^[A-Za-z0-9!#$%&''*+/=?^_`{|}~-]+' &&
      '(?:\.[A-Za-z0-9!#$%&''*+/=?^_`{|}~-]+)*@' &&
      '[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?' &&
      '(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?)+$'.

    DATA lt_config TYPE STANDARD TABLE OF zcs03_customiz WITH EMPTY KEY.
    lt_config = VALUE #(
      ( datakey = 'DEFAULT_COUNTRY'
        config_value = 'DE' active = abap_true
        description = 'Standardland' )
      ( datakey = 'DEFAULT_LANGUAGE'
        config_value = 'D' active = abap_true
        description = 'Standard-Kommunikationssprache (SAP-Sprachschlüssel)' )
      ( datakey = 'EMAILCHECK'
        config_value = lv_pattern active = abap_true
        description = 'Regulärer Ausdruck für E-Mail-Prüfung' )
      ( datakey = 'DEFAULT_CURRENCY'
        config_value = 'EUR' active = abap_true
        description = 'Standard-Ausgangswährung' )
      ( datakey = 'DEFAULT_CURRENCY_TARGET'
        config_value = 'EUR' active = abap_true
        description = 'Standard-Zielwährung' )
      ( datakey = 'DEFAULT_ORDER_STATUS'
        config_value = 'BN' active = abap_true
        description = 'Anfangsstatus neuer Bestellungen' )
    ).

    DATA lv_now TYPE timestampl.
    GET TIME STAMP FIELD lv_now.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    LOOP AT lt_config ASSIGNING FIELD-SYMBOL(<config>).
      <config>-created_by = lv_user.
      <config>-created_at = lv_now.
      <config>-local_last_changed_by = lv_user.
      <config>-local_last_changed_at = lv_now.
      <config>-last_changed_at = lv_now.
    ENDLOOP.

    TRY.
        INSERT zcs03_customiz FROM TABLE @lt_config
          ACCEPTING DUPLICATE KEYS.
        DATA(lv_inserted) = sy-dbcnt.
        COMMIT WORK.
        out->write( |Neue Einstellungen: { lv_inserted }| ).

        SELECT FROM zcs03_customiz
          FIELDS datakey, config_value, active, description
          ORDER BY datakey
          INTO TABLE @DATA(lt_actual).
        out->write( lt_actual ).
      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        ROLLBACK WORK.
        out->write( lx_sql->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.

