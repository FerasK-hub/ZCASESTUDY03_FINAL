CLASS zcl_cs03_wh_display DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
  PRIVATE SECTION.
    CONSTANTS low_limit TYPE i VALUE 10.
ENDCLASS.

CLASS zcl_cs03_wh_display IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    IF line_exists( it_requested_calc_elements[ table_line = 'STOCKCRITICALITY' ] ).
      INSERT `QUANTWAREHOUSE` INTO TABLE et_requested_orig_elements.
    ELSE.
      INSERT `FACTORYWAREHOUSE` INTO TABLE et_requested_orig_elements.
    ENDIF.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES:
      BEGIN OF ty_position,
        quantwarehouse   TYPE zexam03_acmat-quant_warehouse,
        stockcriticality TYPE int1,
      END OF ty_position,
      BEGIN OF ty_header,
        factorywarehouse TYPE zcs03_warehouse-factory_warehouse,
        articlecount     TYPE i,
        totalpieces      TYPE int8,
        lowcount         TYPE i,
        emptycount       TYPE i,
      END OF ty_header.

    IF line_exists( it_requested_calc_elements[ table_line = 'STOCKCRITICALITY' ] ).
      DATA lt_positions TYPE STANDARD TABLE OF ty_position WITH EMPTY KEY.
      lt_positions = CORRESPONDING #( it_original_data ).
      LOOP AT lt_positions ASSIGNING FIELD-SYMBOL(<position>).
        <position>-stockcriticality = COND #(
          WHEN <position>-quantwarehouse <= 0 THEN 1
          WHEN <position>-quantwarehouse <= low_limit THEN 2
          ELSE 3 ).
      ENDLOOP.
      ct_calculated_data = CORRESPONDING #( lt_positions ).
      RETURN.
    ENDIF.

    " Die Kopfkennzahlen beziehen sich auf die gespeicherten Artikelbestände.
    DATA lt_headers TYPE STANDARD TABLE OF ty_header WITH EMPTY KEY.
    lt_headers = CORRESPONDING #( it_original_data ).
    IF lt_headers IS INITIAL.
      CLEAR ct_calculated_data.
      RETURN.
    ENDIF.

    DATA warehouses TYPE RANGE OF zcs03_warehouse-factory_warehouse.
    warehouses = VALUE #( FOR header IN lt_headers
      ( sign = 'I' option = 'EQ' low = header-factorywarehouse ) ).

    SELECT FROM zexam03_acmat
      FIELDS factory_warehouse,
             COUNT( * ) AS articlecount,
             SUM( CAST( quant_warehouse AS INT8 ) ) AS totalpieces,
             SUM( CASE WHEN quant_warehouse > 0 AND quant_warehouse <= @low_limit
                       THEN 1 ELSE 0 END ) AS lowcount,
             SUM( CASE WHEN quant_warehouse <= 0 THEN 1 ELSE 0 END ) AS emptycount
      WHERE factory_warehouse IN @warehouses AND unit_meas = 'ST'
      GROUP BY factory_warehouse
      INTO TABLE @DATA(lt_counts).

    LOOP AT lt_headers ASSIGNING FIELD-SYMBOL(<header>).
      READ TABLE lt_counts INTO DATA(ls_counts)
        WITH KEY factory_warehouse = <header>-factorywarehouse.
      IF sy-subrc = 0.
        <header>-articlecount = ls_counts-articlecount.
        <header>-totalpieces = ls_counts-totalpieces.
        <header>-lowcount = ls_counts-lowcount.
        <header>-emptycount = ls_counts-emptycount.
      ENDIF.
    ENDLOOP.
    ct_calculated_data = CORRESPONDING #( lt_headers ).
  ENDMETHOD.
ENDCLASS.

