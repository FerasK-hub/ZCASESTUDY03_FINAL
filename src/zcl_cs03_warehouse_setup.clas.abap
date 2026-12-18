CLASS zcl_cs03_warehouse_setup DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_warehouse_setup IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    SELECT FROM zcs03_article
      FIELDS itemid
      ORDER BY itemid
      INTO TABLE @DATA(lt_articles).

    IF lt_articles IS INITIAL.
      out->write( 'Keine Artikel in ZCS03_ARTICLE vorhanden.' ).
      RETURN.
    ENDIF.

    DATA lt_stock TYPE STANDARD TABLE OF zexam03_acmat WITH EMPTY KEY.
    DATA lv_index TYPE i.

    LOOP AT lt_articles INTO DATA(ls_article).
      lv_index += 1.
      DATA(lv_hb) = 20 + ( lv_index MOD 10 ) * 10.
      DATA(lv_hh) = 10 + ( lv_index MOD 5 ) * 5.

      " Feste Beispiele für spätere Verfügbarkeitsprüfungen.
      IF ls_article-itemid = '140'.
        lv_hb = 100.
        lv_hh = 50.
      ELSEIF ls_article-itemid = '141'.
        lv_hb = 0.
        lv_hh = 10.
      ENDIF.

      APPEND VALUE #( matid = ls_article-itemid
                      factory_warehouse = 'HB01'
                      quant_warehouse = lv_hb
                      unit_meas = 'ST' ) TO lt_stock.

      APPEND VALUE #( matid = ls_article-itemid
                      factory_warehouse = 'HH01'
                      quant_warehouse = lv_hh
                      unit_meas = 'ST' ) TO lt_stock.
    ENDLOOP.

    DATA lv_now TYPE timestampl.
    GET TIME STAMP FIELD lv_now.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    LOOP AT lt_stock ASSIGNING FIELD-SYMBOL(<stock>).
      <stock>-created_by = lv_user.
      <stock>-created_at = lv_now.
      <stock>-local_last_changed_by = lv_user.
      <stock>-local_last_changed_at = lv_now.
      <stock>-last_changed_at = lv_now.
    ENDLOOP.

    TRY.
        INSERT zexam03_acmat FROM TABLE @lt_stock
          ACCEPTING DUPLICATE KEYS.
        DATA(lv_inserted) = sy-dbcnt.
        COMMIT WORK.
      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        ROLLBACK WORK.
        out->write( lx_sql->get_text( ) ).
        RETURN.
    ENDTRY.

    out->write( |Artikel: { lines( lt_articles ) }| ).
    out->write( |Vorgesehene Lagerbestände: { lines( lt_stock ) }| ).
    out->write( |Neue Lagerbestände: { lv_inserted }| ).

    SELECT FROM zexam03_acmat
      FIELDS matid, factory_warehouse, quant_warehouse, unit_meas
      WHERE factory_warehouse IN ( 'HB01', 'HH01' )
      ORDER BY matid, factory_warehouse
      INTO TABLE @DATA(lt_actual).
    out->write( lt_actual ).
  ENDMETHOD.
ENDCLASS.

