CLASS zcl_statistics03 DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_statistics03.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_rate,
             source_currency TYPE zcs03_custorders-currency,
             target_currency TYPE zcs03_custorders-currency,
             key_date        TYPE d,
             rate            TYPE decfloat34,
           END OF ty_rate.
    DATA mt_rates TYPE HASHED TABLE OF ty_rate
      WITH UNIQUE KEY source_currency target_currency key_date.

    METHODS get_rate
      IMPORTING iv_source TYPE zcs03_custorders-currency
                iv_target TYPE zcs03_custorders-currency
                iv_key_date TYPE d
      RETURNING VALUE(rv_rate) TYPE decfloat34
      RAISING zcx_cs03_statistics.

    CLASS-METHODS get_year_start
      IMPORTING iv_year TYPE i
      RETURNING VALUE(rv_date) TYPE d.

ENDCLASS.

CLASS zcl_statistics03 IMPLEMENTATION.

  METHOD get_rate.
    DATA(lv_rate_date) = COND d(
      WHEN iv_key_date IS INITIAL THEN cl_abap_context_info=>get_system_date( )
      ELSE iv_key_date ).

    READ TABLE mt_rates INTO DATA(ls_rate)
      WITH TABLE KEY source_currency = iv_source
                     target_currency = iv_target
                     key_date = lv_rate_date.
    IF sy-subrc = 0.
      rv_rate = ls_rate-rate.
      RETURN.
    ENDIF.

    DATA(ls_conversion) = zcl_cs03_currency=>convert(
      iv_amount = 1
      iv_source = iv_source
      iv_target = iv_target
      iv_date   = lv_rate_date ).

    IF ls_conversion-ok <> abap_true OR ls_conversion-rate <= 0.
      RAISE EXCEPTION TYPE zcx_cs03_statistics
        EXPORTING
          iv_text = |Kurs { iv_source }/{ iv_target }, { lv_rate_date DATE = ISO }: Fehler { ls_conversion-error_number }|.
    ENDIF.

    rv_rate = ls_conversion-rate.
    INSERT VALUE #( source_currency = iv_source
                    target_currency = iv_target
                    key_date = lv_rate_date
                    rate = rv_rate ) INTO TABLE mt_rates.
  ENDMETHOD.

  METHOD get_year_start.

    CHECK iv_year >= 1 AND iv_year <= 9999.

    rv_date = CONV d(
      |{ iv_year WIDTH = 4 ALIGN = RIGHT PAD = '0' }0101| ).

  ENDMETHOD.

  METHOD zif_statistics03~averageSales.

    DATA(lv_date_from) = get_year_start( iv_year ).
    CHECK lv_date_from IS NOT INITIAL.

    DATA(lv_date_to) = lv_date_from.
    lv_date_to+4(4) = '1231'.

    SELECT FROM zcs03_custorders
      FIELDS currency,
             sum( order_total ) AS total_sales,
             count( * ) AS order_count
      WHERE customerid = @iv_customerid
        AND status <> 'BS'
        AND order_date BETWEEN @lv_date_from AND @lv_date_to
      GROUP BY currency
      INTO TABLE @DATA(lt_totals).

    DATA lv_total TYPE decfloat34.
    DATA lv_count TYPE int8.
    LOOP AT lt_totals INTO DATA(ls_totals).
      lv_total += zcl_cs03_currency=>to_external_amount(
        iv_amount = CONV decfloat34( ls_totals-total_sales )
        iv_currency = ls_totals-currency ) *
        get_rate( iv_source = ls_totals-currency
                  iv_target = iv_currency
                  iv_key_date = iv_key_date ).
      lv_count += ls_totals-order_count.
    ENDLOOP.
    IF lv_count > 0.
      rv_average = lv_total / CONV decfloat34( lv_count ).
    ENDIF.

  ENDMETHOD.

  METHOD zif_statistics03~maxSales.

    SELECT FROM zcs03_custorders
      FIELDS currency, max( order_total ) AS maximum
      WHERE customerid = @iv_customerid
        AND status <> 'BS'
      GROUP BY currency
      INTO TABLE @DATA(lt_maxima).

    DATA(lv_first) = abap_true.
    LOOP AT lt_maxima INTO DATA(ls_maximum).
      DATA(lv_amount) = zcl_cs03_currency=>to_external_amount(
        iv_amount = CONV decfloat34( ls_maximum-maximum )
        iv_currency = ls_maximum-currency ) *
        get_rate( iv_source = ls_maximum-currency
                  iv_target = iv_currency
                  iv_key_date = iv_key_date ).
      IF lv_first = abap_true OR lv_amount > rv_maximum.
        rv_maximum = lv_amount.
        lv_first = abap_false.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD zif_statistics03~daySales.

    DATA(lv_date_from) = get_year_start( iv_year ).
    CHECK lv_date_from IS NOT INITIAL.

    DATA(lv_year_end) = lv_date_from.
    lv_year_end+4(4) = '1231'.

    DATA(lv_date_to) = iv_key_date.
    IF lv_date_to IS INITIAL.
      lv_date_to = cl_abap_context_info=>get_system_date( ).
    ENDIF.

    " Bei abgeschlossenen Jahren maximal bis zum Jahresende rechnen.
    IF lv_date_to > lv_year_end.
      lv_date_to = lv_year_end.
    ENDIF.

    " Fuer ein zukuenftiges Geschaeftsjahr gibt es noch keine Tage.
    CHECK lv_date_to >= lv_date_from.

    " T191 verwendet 297 Tage bis einschliesslich 24.10.2023.
    DATA(lv_days) = lv_date_to - lv_date_from + 1.

    " Bewusst ohne Kundenfilter: T191 verlangt den Gesamtumsatz.
    SELECT FROM zcs03_custorders
      FIELDS currency, sum( order_total ) AS total_sales
      WHERE status <> 'BS'
        AND order_date BETWEEN @lv_date_from AND @lv_date_to
      GROUP BY currency
      INTO TABLE @DATA(lt_daily_totals).

    DATA lv_total_sales TYPE decfloat34.
    LOOP AT lt_daily_totals INTO DATA(ls_daily).
      lv_total_sales += zcl_cs03_currency=>to_external_amount(
        iv_amount = CONV decfloat34( ls_daily-total_sales )
        iv_currency = ls_daily-currency ) *
        get_rate( iv_source = ls_daily-currency
                  iv_target = iv_currency
                  iv_key_date = iv_key_date ).
    ENDLOOP.
    rv_daily_average = lv_total_sales / CONV decfloat34( lv_days ).

  ENDMETHOD.

ENDCLASS.

