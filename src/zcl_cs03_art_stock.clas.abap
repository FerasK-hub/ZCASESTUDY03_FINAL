CLASS zcl_cs03_art_stock DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.

  PRIVATE SECTION.
    CONSTANTS lc_unit TYPE zexam03_acmat-unit_meas VALUE 'ST'.
    CONSTANTS lc_low_limit TYPE i VALUE 10.
ENDCLASS.

CLASS zcl_cs03_art_stock IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    INSERT `ITEMID` INTO TABLE et_requested_orig_elements.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES:
      BEGIN OF ty_article,
        itemid           TYPE zcs03_article-itemid,
        totalstock       TYPE p LENGTH 8 DECIMALS 0,
        stockunit        TYPE zexam03_acmat-unit_meas,
        stockcriticality TYPE int1,
        stockwarehouses  TYPE c LENGTH 150,
      END OF ty_article,
      BEGIN OF ty_total,
        matid      TYPE zexam03_acmat-matid,
        stock      TYPE int8,
        warehouses TYPE string,
      END OF ty_total.

    DATA lt_articles TYPE STANDARD TABLE OF ty_article WITH EMPTY KEY.
    lt_articles = CORRESPONDING #( it_original_data ).

    DATA lt_materials TYPE RANGE OF zexam03_acmat-matid.
    lt_materials = VALUE #( FOR article IN lt_articles WHERE ( itemid IS NOT INITIAL )
      ( sign = 'I' option = 'EQ' low = CONV zexam03_acmat-matid( article-itemid ) ) ).

    DATA lt_totals TYPE HASHED TABLE OF ty_total WITH UNIQUE KEY matid.
    IF lt_materials IS NOT INITIAL.
      SELECT FROM zexam03_acmat AS stock
        LEFT OUTER JOIN zcs03_warehouse AS warehouse
          ON stock~factory_warehouse = warehouse~factory_warehouse
        FIELDS stock~matid, stock~factory_warehouse, stock~quant_warehouse, warehouse~city
        WHERE stock~matid IN @lt_materials AND stock~unit_meas = @lc_unit
        ORDER BY stock~matid, stock~factory_warehouse
        INTO TABLE @DATA(lt_stock).

      LOOP AT lt_stock INTO DATA(ls_stock)
           GROUP BY ( matid = ls_stock-matid ) INTO DATA(ls_group).
        DATA(ls_total) = VALUE ty_total( matid = ls_group-matid ).
        LOOP AT GROUP ls_group INTO DATA(ls_location).
          ls_total-stock += CONV int8( ls_location-quant_warehouse ).
          DATA(lv_name) = COND string(
            WHEN ls_location-city IS NOT INITIAL THEN CONV string( ls_location-city )
            ELSE CONV string( ls_location-factory_warehouse ) ).
          ls_total-warehouses = COND #(
            WHEN ls_total-warehouses IS INITIAL THEN lv_name
            ELSE |{ ls_total-warehouses }, { lv_name }| ).
        ENDLOOP.
        INSERT ls_total INTO TABLE lt_totals.
      ENDLOOP.
    ENDIF.

    LOOP AT lt_articles ASSIGNING FIELD-SYMBOL(<article>).
      <article>-stockunit = lc_unit.
      DATA(lv_matid) = CONV zexam03_acmat-matid( <article>-itemid ).
      READ TABLE lt_totals ASSIGNING FIELD-SYMBOL(<total>) WITH TABLE KEY matid = lv_matid.
      IF sy-subrc = 0.
        <article>-totalstock = <total>-stock.
        <article>-stockwarehouses = <total>-warehouses.
      ENDIF.

      <article>-stockcriticality = COND #(
        WHEN <article>-totalstock <= 0 THEN 1
        WHEN <article>-totalstock <= lc_low_limit THEN 2
        ELSE 3 ).
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_articles ).
  ENDMETHOD.
ENDCLASS.

