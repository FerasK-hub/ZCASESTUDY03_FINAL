CLASS zcl_cs03_statistics_test DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

ENDCLASS.

CLASS zcl_cs03_statistics_test IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    CONSTANTS lc_output_currency TYPE zcs03_custorders-currency VALUE 'GBP'.
    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    " Einen nutzbaren Testfall aus vorhandenen Bestellungen waehlen.
    SELECT FROM zcs03_custorders
      FIELDS customerid, orderid, order_date, currency
      WHERE order_date >= '00010101'
        AND order_date <= @lv_today
        AND currency <> ' '
        AND status <> 'BS'
      ORDER BY order_date DESCENDING, customerid, orderid
      INTO TABLE @DATA(lt_example)
      UP TO 1 ROWS.

    IF lt_example IS INITIAL.
      out->write( 'Kein Testfall gefunden: Bitte eine nicht stornierte Bestellung mit Datum bis heute und Währung speichern.' ).
      RETURN.
    ENDIF.

    DATA(ls_example) = lt_example[ 1 ].
    DATA(lv_year) = CONV i( ls_example-order_date(4) ).

    " Die Referenz verwendet den Vertrag, nicht den konkreten Klassentyp.
    DATA lo_statistics TYPE REF TO zif_statistics03.
    TRY.
        lo_statistics = zcl_cs03_statistics_factory=>get_instance( ).
      CATCH zcx_cs03_statistics INTO DATA(lx_statistics).
        out->write( lx_statistics->get_text( ) ).
        RETURN.
    ENDTRY.

    TRY.
        DATA(lv_average) = lo_statistics->averageSales(
          iv_customerid = ls_example-customerid
          iv_year       = lv_year
          iv_currency   = lc_output_currency
          iv_key_date   = lv_today ).

        DATA(lv_maximum) = lo_statistics->maxSales(
          iv_customerid = ls_example-customerid
          iv_currency   = lc_output_currency
          iv_key_date   = lv_today ).

        DATA(lv_daily_average) = lo_statistics->daySales(
          iv_year       = lv_year
          iv_currency   = lc_output_currency
          iv_key_date   = lv_today ).
      CATCH zcx_cs03_statistics INTO DATA(lx_conversion).
        out->write( lx_conversion->get_text( ) ).
        RETURN.
    ENDTRY.

    out->write( 'STATISTIK-TEST MIT VORHANDENEN DATEN' ).
    out->write( |Kunde: { ls_example-customerid }| ).
    out->write( |Geschäftsjahr: { lv_year }| ).
    out->write( |Ausgabewährung: { lc_output_currency }| ).
    out->write( |Stichtag: { lv_today DATE = USER }| ).
    out->write( |AverageSales: { lv_average DECIMALS = 2 } { lc_output_currency }| ).
    out->write( |MaxSales: { lv_maximum DECIMALS = 2 } { lc_output_currency }| ).
    out->write( |DaySales: { lv_daily_average DECIMALS = 2 } { lc_output_currency }| ).

    out->write( 'Status BS ist in allen drei Auswertungen ausgeschlossen.' ).
    out->write( 'AverageSales: Kunde und ganzes Geschäftsjahr.' ).
    out->write( 'MaxSales: Kunde über alle Jahre.' ).
    out->write( 'DaySales: alle Kunden bis zum Stichtag; bei vergangenen Jahren bis zum Jahresende.' ).

    SELECT FROM zcs03_custorders
      FIELDS orderid, order_date, order_total, currency, status
      WHERE customerid = @ls_example-customerid
      ORDER BY order_date, orderid
      INTO TABLE @DATA(lt_customer_orders).

    out->write( data = lt_customer_orders
                name = 'Bestellungen des Testkunden zum Vergleichen' ).
    out->write( 'Nur Lesezugriffe auf die gespeicherten Bestellungen.' ).

  ENDMETHOD.

ENDCLASS.

