CLASS zcl_cs03_item_price DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_price,
        found TYPE abap_bool,
        price TYPE zcs03_orderitems-price,
      END OF ty_price.

    CLASS-METHODS determine
      IMPORTING is_item TYPE zcs03_orderitems
      RETURNING VALUE(rs_price) TYPE ty_price.
ENDCLASS.

CLASS zcl_cs03_item_price IMPLEMENTATION.
  METHOD determine.
    " Bei unveränderten Preismerkmalen gilt der zuletzt gespeicherte Preis.
    IF is_item-customerid IS NOT INITIAL AND is_item-orderid IS NOT INITIAL
       AND is_item-orderitem IS NOT INITIAL.
      SELECT SINGLE FROM zcs03_orderitems
        FIELDS price
        WHERE customerid = @is_item-customerid
          AND orderid = @is_item-orderid
          AND orderitem = @is_item-orderitem
          AND itemid = @is_item-itemid
          AND quantity = @is_item-quantity
          AND unit = @is_item-unit
          AND currency = @is_item-currency
        INTO @rs_price-price.
      IF sy-subrc = 0.
        rs_price-found = abap_true.
        RETURN.
      ENDIF.
    ENDIF.

    IF is_item-itemid IS INITIAL OR is_item-currency IS INITIAL
       OR is_item-unit <> 'ST' OR is_item-quantity < 0
       OR frac( is_item-quantity ) <> 0.
      RETURN.
    ENDIF.

    " Den Grundpreis bereits bei der Artikelauswahl im leeren Entwurf zeigen.
    DATA(lv_quantity) = COND decfloat34( WHEN is_item-quantity = 0 THEN 1
                                        ELSE is_item-quantity ).

    SELECT FROM zcs03_price_scl
      FIELDS unit_price
      WHERE itemid = @is_item-itemid
        AND currency = @is_item-currency
        AND min_quantity BETWEEN 1 AND @lv_quantity
      ORDER BY min_quantity DESCENDING
      INTO TABLE @DATA(lt_scale)
      UP TO 1 ROWS.

    IF lt_scale IS INITIAL OR lt_scale[ 1 ]-unit_price < 0.
      RETURN.
    ENDIF.

    TRY.
        rs_price-price = EXACT #( lt_scale[ 1 ]-unit_price ).
        rs_price-found = abap_true.
      CATCH cx_sy_conversion_error.
        CLEAR rs_price.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.

