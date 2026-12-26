CLASS zcl_cs03_art_stock DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.

  PRIVATE SECTION.
    CONSTANTS lc_unit TYPE zexam03_acmat-unit_meas VALUE 'ST'.
    CONSTANTS lc_low_limit TYPE i VALUE 10.
    CONSTANTS lc_bremen TYPE zexam03_acmat-factory_warehouse VALUE 'HB01'.
    CONSTANTS lc_hamburg TYPE zexam03_acmat-factory_warehouse VALUE 'HH01'.

    CLASS-METHODS stock_criticality
      IMPORTING iv_stock TYPE int8
      RETURNING VALUE(rv_criticality) TYPE int1.
ENDCLASS.

CLASS zcl_cs03_art_stock IMPLEMENTATION.
  METHOD stock_criticality.
    rv_criticality = COND #(
      WHEN iv_stock <= 0 THEN 1
      WHEN iv_stock <= lc_low_limit THEN 2
      ELSE 3 ).
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    INSERT `ITEMID` INTO TABLE et_requested_orig_elements.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES:
      BEGIN OF ty_article,
        itemid              TYPE zcs03_article-itemid,
        totalstock          TYPE p LENGTH 8 DECIMALS 0,
        stockunit           TYPE zexam03_acmat-unit_meas,
        stockcriticality    TYPE int1,
        bremenstock         TYPE p LENGTH 8 DECIMALS 0,
        bremencriticality   TYPE int1,
        hamburgstock        TYPE p LENGTH 8 DECIMALS 0,
        hamburgcriticality  TYPE int1,
        stockwarehouses     TYPE c LENGTH 150,
        stockbywarehouse    TYPE c LENGTH 255,
      END OF ty_article,
      BEGIN OF ty_total,
        matid               TYPE zexam03_acmat-matid,
        stock               TYPE int8,
        bremen              TYPE int8,
        hamburg             TYPE int8,
        warehouses          TYPE string,
        bywarehouse         TYPE string,
      END OF ty_total.

    DATA lt_articles TYPE STANDARD TABLE OF ty_article WITH EMPTY KEY.
    lt_articles = CORRESPONDING #( it_original_data ).

    DATA lt_materials TYPE RANGE OF zexam03_acmat-matid.
    lt_materials = VALUE #( FOR article IN lt_articles WHERE ( itemid IS NOT INITIAL )
      ( sign = 'I' option = 'EQ' low = CONV zexam03_acmat-matid( article-itemid ) ) ).

    DATA(lv_show_details) = xsdbool(
      line_exists( it_requested_calc_elements[ table_line = 'STOCKBYWAREHOUSE' ] ) ).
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
          DATA(lv_quantity) = CONV int8( ls_location-quant_warehouse ).
          ls_total-stock += lv_quantity.
          CASE ls_location-factory_warehouse.
            WHEN lc_bremen.
              ls_total-bremen += lv_quantity.
            WHEN lc_hamburg.
              ls_total-hamburg += lv_quantity.
          ENDCASE.
          DATA(lv_name) = COND string(
            WHEN ls_location-city IS NOT INITIAL THEN CONV string( ls_location-city )
            ELSE CONV string( ls_location-factory_warehouse ) ).
          ls_total-warehouses = COND #(
            WHEN ls_total-warehouses IS INITIAL THEN lv_name
            ELSE |{ ls_total-warehouses }, { lv_name }| ).

          IF lv_show_details = abap_true.
            DATA(lv_location) = COND string(
              WHEN ls_location-city IS NOT INITIAL
                THEN |{ lv_name } ({ ls_location-factory_warehouse })|
              ELSE lv_name ).
            DATA(lv_summary) = |{ lv_location }: { lv_quantity NUMBER = USER } { lc_unit }|.
            ls_total-bywarehouse = COND string(
              WHEN ls_total-bywarehouse IS INITIAL THEN lv_summary
              ELSE |{ ls_total-bywarehouse } · { lv_summary }| ).
          ENDIF.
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
        <article>-bremenstock = <total>-bremen.
        <article>-hamburgstock = <total>-hamburg.
        <article>-stockwarehouses = <total>-warehouses.
        <article>-stockbywarehouse = <total>-bywarehouse.
      ELSEIF lv_show_details = abap_true.
        <article>-stockbywarehouse = 'Kein Lager zugeordnet'.
      ENDIF.

      <article>-stockcriticality = stock_criticality( CONV int8( <article>-totalstock ) ).
      <article>-bremencriticality = stock_criticality( CONV int8( <article>-bremenstock ) ).
      <article>-hamburgcriticality = stock_criticality( CONV int8( <article>-hamburgstock ) ).
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_articles ).
  ENDMETHOD.
ENDCLASS.

