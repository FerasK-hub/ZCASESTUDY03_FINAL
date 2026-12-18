CLASS zcl_cs03_order_count DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
ENDCLASS.

CLASS zcl_cs03_order_count IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    IF iv_entity = 'ZC_CS03R_CUSTOMERS'
       AND line_exists( it_requested_calc_elements[ table_line = 'ORDERCOUNT' ] ).
      INSERT `CUSTOMERID` INTO TABLE et_requested_orig_elements.
    ENDIF.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES:
      BEGIN OF ty_customer,
        customerid TYPE zcs03_customers-customerid,
        ordercount TYPE i,
      END OF ty_customer.

    DATA lt_customers TYPE STANDARD TABLE OF ty_customer WITH EMPTY KEY.
    lt_customers = CORRESPONDING #( it_original_data ).

    DATA lr_customerids TYPE RANGE OF zcs03_customers-customerid.
    lr_customerids = VALUE #( FOR ls_customer IN lt_customers
      WHERE ( customerid IS NOT INITIAL )
      ( sign = 'I' option = 'EQ' low = ls_customer-customerid ) ).

    IF lr_customerids IS NOT INITIAL.
      SELECT FROM zcs03_custorders
        FIELDS customerid, COUNT( * ) AS ordercount
        WHERE customerid IN @lr_customerids
        GROUP BY customerid
        INTO TABLE @DATA(lt_counts).

      LOOP AT lt_customers ASSIGNING FIELD-SYMBOL(<customer>).
        CLEAR <customer>-ordercount.
        READ TABLE lt_counts INTO DATA(ls_count)
          WITH KEY customerid = <customer>-customerid.
        IF sy-subrc = 0.
          <customer>-ordercount = ls_count-ordercount.
        ENDIF.
      ENDLOOP.
    ENDIF.

    ct_calculated_data = CORRESPONDING #( lt_customers ).
  ENDMETHOD.
ENDCLASS.

