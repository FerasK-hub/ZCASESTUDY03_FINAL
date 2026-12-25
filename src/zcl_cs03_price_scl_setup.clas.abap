CLASS zcl_cs03_price_scl_setup DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_price_scl_setup IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    SELECT FROM zcs03_article
      FIELDS COUNT( * )
      WHERE itemid IN ( '69', '100', '101' )
      INTO @DATA(lv_article_count).

    IF lv_article_count <> 3.
      out->write( 'Bitte zuerst die Artikel 69, 100 und 101 im Artikelstamm prüfen.' ).
      RETURN.
    ENDIF.

    DATA lt_scales TYPE STANDARD TABLE OF zcs03_price_scl WITH EMPTY KEY.
    lt_scales = VALUE #(
      ( itemid = '100' currency = 'EUR' min_quantity =  1 unit_price = '10.00' )
      ( itemid = '100' currency = 'EUR' min_quantity = 10 unit_price =  '9.50' )
      ( itemid = '100' currency = 'EUR' min_quantity = 25 unit_price =  '9.25' )
      ( itemid = '101' currency = 'EUR' min_quantity =  1 unit_price = '12.00' )
      ( itemid = '101' currency = 'EUR' min_quantity = 10 unit_price = '11.50' )
      ( itemid = '101' currency = 'EUR' min_quantity = 25 unit_price = '11.10' )
      ( itemid =  '69' currency = 'EUR' min_quantity =  1 unit_price = '49.90' )
      ( itemid =  '69' currency = 'EUR' min_quantity = 10 unit_price = '47.90' )
      ( itemid =  '69' currency = 'EUR' min_quantity = 25 unit_price = '46.50' )
    ).

    TRY.
        INSERT zcs03_price_scl FROM TABLE @lt_scales ACCEPTING DUPLICATE KEYS.
        DATA(lv_inserted) = sy-dbcnt.
        COMMIT WORK.
      CATCH cx_sy_open_sql_db INTO DATA(lx_error).
        ROLLBACK WORK.
        out->write( lx_error->get_text( ) ).
        RETURN.
    ENDTRY.

    SELECT FROM zcs03_price_scl
      FIELDS itemid, currency, min_quantity, unit_price
      WHERE currency = 'EUR'
        AND itemid IN ( '69', '100', '101' )
      ORDER BY itemid, min_quantity
      INTO TABLE @DATA(lt_actual).

    out->write( |Neue Preisstaffeln: { lv_inserted }| ).
    out->write( lt_actual ).
  ENDMETHOD.
ENDCLASS.

