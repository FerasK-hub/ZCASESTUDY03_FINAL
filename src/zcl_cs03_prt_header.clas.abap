CLASS zcl_cs03_prt_header DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
ENDCLASS.

CLASS zcl_cs03_prt_header IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    INSERT `CUSTOMERID` INTO TABLE et_requested_orig_elements.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES: BEGIN OF ty_header,
             customerid                TYPE zcs03r_prt_customer-customerid,
             portalordercount           TYPE i,
             portalopeninvoicecount     TYPE i,
             portaloverdueinvoicecount  TYPE i,
             portalopencriticality      TYPE int1,
             portaloverduecriticality   TYPE int1,
           END OF ty_header,
           BEGIN OF ty_order_count,
             customerid TYPE zcs03r_prt_order-customerid,
             ordercount TYPE i,
           END OF ty_order_count,
           BEGIN OF ty_invoice_counts,
             customerid   TYPE zcs03i_prt_invoice-customerid,
             opencount    TYPE i,
             overduecount TYPE i,
           END OF ty_invoice_counts.

    DATA lt_headers TYPE STANDARD TABLE OF ty_header WITH EMPTY KEY.
    lt_headers = CORRESPONDING #( it_original_data ).

    DATA lr_order_customers TYPE RANGE OF zcs03r_prt_order-customerid.
    lr_order_customers = VALUE #( FOR ls_header IN lt_headers
      WHERE ( customerid IS NOT INITIAL )
      ( sign = 'I' option = 'EQ'
        low = CONV zcs03r_prt_order-customerid( ls_header-customerid ) ) ).

    DATA lr_invoice_customers TYPE RANGE OF zcs03i_prt_invoice-customerid.
    lr_invoice_customers = VALUE #( FOR ls_header IN lt_headers
      WHERE ( customerid IS NOT INITIAL )
      ( sign = 'I' option = 'EQ'
        low = CONV zcs03i_prt_invoice-customerid( ls_header-customerid ) ) ).

    DATA lt_orders TYPE HASHED TABLE OF ty_order_count WITH UNIQUE KEY customerid.
    DATA lt_invoices TYPE HASHED TABLE OF ty_invoice_counts WITH UNIQUE KEY customerid.

    IF lr_order_customers IS NOT INITIAL.
      SELECT FROM zcs03r_prt_order
        FIELDS Customerid, COUNT( * ) AS OrderCount
        WHERE Customerid IN @lr_order_customers
        GROUP BY Customerid
        INTO TABLE @lt_orders.

      SELECT FROM zcs03i_prt_invoice
        FIELDS Customerid,
               COUNT( * ) AS OpenCount,
               COUNT( CASE WHEN PaymentStatus = 'Überfällig' THEN 1 END ) AS OverdueCount
        WHERE Customerid IN @lr_invoice_customers AND PaymentStatus <> 'Bezahlt'
        GROUP BY Customerid
        INTO TABLE @lt_invoices.
    ENDIF.

    LOOP AT lt_headers ASSIGNING FIELD-SYMBOL(<header>).
      DATA(ls_orders) = VALUE ty_order_count(
        lt_orders[ customerid = CONV zcs03r_prt_order-customerid( <header>-customerid ) ] OPTIONAL ).
      DATA(ls_invoices) = VALUE ty_invoice_counts(
        lt_invoices[ customerid = CONV zcs03i_prt_invoice-customerid( <header>-customerid ) ] OPTIONAL ).

      <header>-portalordercount = ls_orders-ordercount.
      <header>-portalopeninvoicecount = ls_invoices-opencount.
      <header>-portaloverdueinvoicecount = ls_invoices-overduecount.

      <header>-portalopencriticality = COND #(
        WHEN ls_invoices-opencount > 0 THEN 2 ELSE 3 ).
      <header>-portaloverduecriticality = COND #(
        WHEN ls_invoices-overduecount > 0 THEN 1 ELSE 3 ).
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_headers ).
  ENDMETHOD.
ENDCLASS.

