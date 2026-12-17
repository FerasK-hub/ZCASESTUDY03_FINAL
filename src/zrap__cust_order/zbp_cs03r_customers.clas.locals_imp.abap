CLASS lhc_zcs03r_custorders DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS setOrderDefaults FOR DETERMINE ON MODIFY
       keys FOR zcs03r_custorders~setOrderDefaults.

ENDCLASS.

CLASS lhc_zcs03r_custorders IMPLEMENTATION.

  METHOD setOrderDefaults.

    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_custorders
      FIELDS ( OrderDate Status )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_orders).

    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).
    DATA(lv_status) =
      zcl_cs03_customiz=>get_value( 'DEFAULT_ORDER_STATUS' ).

    MODIFY ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_custorders
      UPDATE FIELDS ( OrderDate Status )
      WITH VALUE #( FOR ls_order IN lt_orders
        ( %tky = ls_order-%tky
          OrderDate = COND #( WHEN ls_order-OrderDate IS INITIAL
                              THEN lv_today ELSE ls_order-OrderDate )
          Status = COND #( WHEN ls_order-Status IS INITIAL
                           THEN lv_status ELSE ls_order-Status ) ) ).

  ENDMETHOD.

ENDCLASS.

" Vierte Ausbaustufe: Nummerierung fuer Kunden, Kontakte, Bestellungen und Positionen.


CLASS lcx_cs03_rap_numbering DEFINITION
  INHERITING FROM cx_no_check
  FINAL.

  PUBLIC SECTION.
    DATA error_text TYPE string READ-ONLY.

    METHODS constructor
      IMPORTING
        iv_text  TYPE string
        previous TYPE REF TO cx_root OPTIONAL.

    METHODS get_text REDEFINITION.
ENDCLASS.

CLASS lcx_cs03_rap_numbering IMPLEMENTATION.
  METHOD constructor.
    super->constructor( previous = previous ).
    error_text = iv_text.
  ENDMETHOD.

  METHOD get_text.
    result = error_text.
  ENDMETHOD.
ENDCLASS.


CLASS lhc_zcs03r_customers DEFINITION
  INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      keys REQUEST requested_authorizations
      FOR zcs03r_customers RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      REQUEST requested_authorizations
      FOR zcs03r_customers RESULT result.
    METHODS setpostcodeonsave FOR DETERMINE ON SAVE
       keys FOR zcs03r_customers~setpostcodeonsave.

    METHODS validatepostcode FOR VALIDATE ON SAVE
       keys FOR zcs03r_customers~validatepostcode.
    METHODS validateemail FOR VALIDATE ON SAVE
       keys FOR zcs03r_customers~validateemail.

    TYPES tt_sales_keys TYPE TABLE FOR READ IMPORT zcs03r_customers.

    METHODS calcSalesOnModify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zcs03r_customers~calcSalesOnModify.

    METHODS calcSalesOnSave FOR DETERMINE ON SAVE
      IMPORTING keys FOR zcs03r_customers~calcSalesOnSave.

    METHODS validateConversion FOR VALIDATE ON SAVE
      IMPORTING keys FOR zcs03r_customers~validateConversion.

    METHODS completeSales
      IMPORTING it_keys TYPE tt_sales_keys.


ENDCLASS.

CLASS lhc_zcs03r_customers IMPLEMENTATION.

  METHOD get_instance_authorizations.
    " Vorlaeufige Testfreigabe fuer die Fallstudie, noch keine fachliche
    " Berechtigungspruefung. Die PLZ-Zugriffskontrolle folgt bei T125.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      APPEND INITIAL LINE TO result ASSIGNING FIELD-SYMBOL(<authorization>).
      <authorization>-%tky = <key>-%tky.

      IF requested_authorizations-%update = if_abap_behv=>mk-on.
        <authorization>-%update = if_abap_behv=>auth-allowed.
      ENDIF.

      IF requested_authorizations-%delete = if_abap_behv=>mk-on.
        <authorization>-%delete = if_abap_behv=>auth-allowed.
      ENDIF.

      IF requested_authorizations-%action-Edit = if_abap_behv=>mk-on.
        <authorization>-%action-Edit = if_abap_behv=>auth-allowed.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
    " Vorlaeufige Testfreigabe fuer CREATE im Trainingssystem.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      result-%create = if_abap_behv=>auth-allowed.
    ENDIF.
  ENDMETHOD.

  METHOD setPostcodeOnSave.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_customers
        FIELDS ( Postcode Country City )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_customers).

    DATA lt_updates TYPE TABLE FOR UPDATE zcs03r_customers.

    LOOP AT lt_customers INTO DATA(ls_customer).
      IF ls_customer-Postcode IS INITIAL.
        CONTINUE.
      ENDIF.

      TRY.
          DATA(lt_locations) = zcl_cs03_postcode_query=>get_localities(
            CONV string( ls_customer-Postcode ) ).

          DATA ls_location TYPE zcs03vh_postcode.
          CLEAR ls_location.
          IF lines( lt_locations ) = 1.
            ls_location = lt_locations[ 1 ].
          ELSE.
            " Bei mehreren Orten den tatsaechlich ausgewaehlten Ort erhalten.
            READ TABLE lt_locations INTO ls_location
              WITH KEY City = ls_customer-City.
          ENDIF.

          IF ls_location IS NOT INITIAL
             AND ( ls_customer-City <> ls_location-City
                   OR ls_customer-Country <> ls_location-Country ).
            APPEND VALUE #(
              %tky    = ls_customer-%tky
              City    = ls_location-City
              Country = ls_location-Country
            ) TO lt_updates.
          ENDIF.
        CATCH cx_rap_query_provider.
          " Die zugehoerige Validierung meldet den API-Fehler und verhindert Save.
      ENDTRY.
    ENDLOOP.

    IF lt_updates IS NOT INITIAL.
      MODIFY ENTITIES OF zcs03r_customers IN LOCAL MODE
        ENTITY zcs03r_customers
          UPDATE FIELDS ( City Country )
          WITH lt_updates.
    ENDIF.
  ENDMETHOD.

  METHOD validatePostcode.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_customers
        FIELDS ( Postcode Country City )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_customers).

    LOOP AT lt_customers INTO DATA(ls_customer).
      APPEND VALUE #( %tky = ls_customer-%tky
                      %state_area = 'VALIDATE_POSTCODE' )
        TO reported-zcs03r_customers.

      IF ls_customer-Postcode IS INITIAL.
        CONTINUE.
      ENDIF.

      DATA lv_msgno TYPE symsgno.
      CLEAR lv_msgno.
      TRY.
          DATA(lt_locations) = zcl_cs03_postcode_query=>get_localities(
            CONV string( ls_customer-Postcode ) ).
          IF lt_locations IS INITIAL.
            lv_msgno = '036'.
          ELSEIF NOT line_exists( lt_locations[
               City = ls_customer-City Country = ls_customer-Country ] ).
            lv_msgno = '037'.
          ENDIF.
        CATCH cx_rap_query_provider.
          lv_msgno = '038'.
      ENDTRY.

      IF lv_msgno IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_customer-%tky )
          TO failed-zcs03r_customers.
        APPEND VALUE #(
          %tky = ls_customer-%tky
          %state_area = 'VALIDATE_POSTCODE'
          %element-Postcode = if_abap_behv=>mk-on
          %element-City = if_abap_behv=>mk-on
          %msg = new_message(
            id = 'ZCS03_IMPLOG'
            number = lv_msgno
            severity = if_abap_behv_message=>severity-error
            v1 = ls_customer-Postcode )
        ) TO reported-zcs03r_customers.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD validateEmail.

    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_customers
        FIELDS ( Email )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_customers).

    LOOP AT lt_customers INTO DATA(ls_customer).

      APPEND VALUE #(
        %tky        = ls_customer-%tky
        %state_area = 'VALIDATE_EMAIL'
      ) TO reported-zcs03r_customers.

      IF ls_customer-Email IS INITIAL.
        CONTINUE.
      ENDIF.

      IF zcl_cs03_customiz=>is_valid_email(
           CONV string( ls_customer-Email )
         ) = abap_false.

        APPEND VALUE #(
          %tky = ls_customer-%tky
        ) TO failed-zcs03r_customers.

        APPEND VALUE #(
          %tky           = ls_customer-%tky
          %state_area    = 'VALIDATE_EMAIL'
          %element-Email = if_abap_behv=>mk-on
          %msg           = new_message(
            id       = 'ZCS03_IMPLOG'
            number   = '014'
            severity = if_abap_behv_message=>severity-error
            v1       = CONV #( ls_customer-Email )
          )
        ) TO reported-zcs03r_customers.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD calcSalesOnModify.
    completeSales( CORRESPONDING #( keys ) ).
  ENDMETHOD.

  METHOD calcSalesOnSave.
    completeSales( CORRESPONDING #( keys ) ).
  ENDMETHOD.

  METHOD completeSales.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_customers
        FIELDS ( SalesVolume Currency CurrencyTarget ChangeRateDate SalesVolumeTarget )
        WITH CORRESPONDING #( it_keys )
        RESULT DATA(lt_customers).

    DATA lt_updates TYPE TABLE FOR UPDATE zcs03r_customers.

    LOOP AT lt_customers INTO DATA(ls_customer).
      DATA(ls_conversion) = zcl_cs03_currency=>convert(
        iv_amount = ls_customer-SalesVolume
        iv_source = ls_customer-Currency
        iv_target = ls_customer-CurrencyTarget
        iv_date   = ls_customer-ChangeRateDate ).

      IF ls_customer-SalesVolumeTarget <> ls_conversion-amount
         OR ls_customer-ChangeRateDate <> ls_conversion-rate_date.
        APPEND VALUE #(
          %tky = ls_customer-%tky
          SalesVolumeTarget = ls_conversion-amount
          ChangeRateDate = ls_conversion-rate_date
        ) TO lt_updates.
      ENDIF.
    ENDLOOP.

    IF lt_updates IS NOT INITIAL.
      MODIFY ENTITIES OF zcs03r_customers IN LOCAL MODE
        ENTITY zcs03r_customers
          UPDATE FIELDS ( SalesVolumeTarget ChangeRateDate )
          WITH lt_updates.
    ENDIF.
  ENDMETHOD.

  METHOD validateConversion.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_customers
        FIELDS ( SalesVolume Currency CurrencyTarget ChangeRateDate SalesVolumeTarget )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_customers).

    LOOP AT lt_customers INTO DATA(ls_customer).
      APPEND VALUE #(
        %tky = ls_customer-%tky
        %state_area = 'CONVERT_SALES'
      ) TO reported-zcs03r_customers.

      DATA(ls_conversion) = zcl_cs03_currency=>convert(
        iv_amount = ls_customer-SalesVolume
        iv_source = ls_customer-Currency
        iv_target = ls_customer-CurrencyTarget
        iv_date   = ls_customer-ChangeRateDate ).

      IF ls_conversion-ok = abap_true.
        IF ls_customer-SalesVolumeTarget = ls_conversion-amount
           AND ls_customer-ChangeRateDate = ls_conversion-rate_date.
          CONTINUE.
        ENDIF.
        ls_conversion-error_number = '043'.
      ENDIF.

      APPEND VALUE #( %tky = ls_customer-%tky )
        TO failed-zcs03r_customers.

      APPEND VALUE #(
        %tky = ls_customer-%tky
        %state_area = 'CONVERT_SALES'
        %element-Currency = if_abap_behv=>mk-on
        %element-CurrencyTarget = if_abap_behv=>mk-on
        %element-ChangeRateDate = if_abap_behv=>mk-on
        %msg = new_message(
          id = 'ZCS03_IMPLOG'
          number = ls_conversion-error_number
          severity = if_abap_behv_message=>severity-error
          v1 = CONV #( ls_customer-Currency )
          v2 = CONV #( ls_customer-CurrencyTarget ) )
      ) TO reported-zcs03r_customers.
    ENDLOOP.
  ENDMETHOD.


ENDCLASS.


CLASS lsc_zcs03r_customers DEFINITION
  INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.
    METHODS adjust_numbers REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_zcs03r_customers IMPLEMENTATION.

  METHOD adjust_numbers.
    TRY.
        " Neue Kontakte zu neuen Kunden haben noch keine Customerid.
        " Der RAP-Puffer kennt den Elternbezug bereits ueber die %pid.
        IF mapped-zcs03r_contacts IS NOT INITIAL.
          READ ENTITIES OF zcs03r_customers IN LOCAL MODE
            ENTITY zcs03r_contacts BY \_Customer
              FROM VALUE #(
                FOR contact IN mapped-zcs03r_contacts
                WHERE ( %tmp-Customerid IS INITIAL )
                ( %pid = contact-%pid
                  %key = contact-%tmp ) )
              LINK DATA(lt_contact_customer_links)
              FAILED DATA(ls_parent_read_failed).

          IF ls_parent_read_failed IS NOT INITIAL.
            MESSAGE i019(zcs03_implog) INTO DATA(lv_msg_019).
            RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_019 ).
          ENDIF.
        ENDIF.

        " Neue Bestellungen zu neuen Kunden: vorlaeufigen Elternbezug lesen.
        IF mapped-zcs03r_custorders IS NOT INITIAL.
          READ ENTITIES OF zcs03r_customers IN LOCAL MODE
            ENTITY zcs03r_custorders BY \_Customer
              FROM VALUE #(
                FOR customer_order IN mapped-zcs03r_custorders
                WHERE ( %tmp-Customerid IS INITIAL )
                ( %pid = customer_order-%pid
                  %key = customer_order-%tmp ) )
              LINK DATA(lt_order_customer_links)
              FAILED DATA(ls_order_parent_read_failed).

          IF ls_order_parent_read_failed IS NOT INITIAL.
            MESSAGE i020(zcs03_implog) INTO DATA(lv_msg_020).
            RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_020 ).
          ENDIF.
        ENDIF.

        " Neue Positionen zu neuen Bestellungen: direkten Elternbezug lesen.
        " Entscheidend ist _Order, nicht nur der Bezug zum Kunden.
        IF mapped-zcs03r_orderitems IS NOT INITIAL.
          READ ENTITIES OF zcs03r_customers IN LOCAL MODE
            ENTITY zcs03r_orderitems BY \_Order
              FROM VALUE #(
                FOR order_item IN mapped-zcs03r_orderitems
                WHERE ( %tmp-Customerid IS INITIAL OR %tmp-Orderid IS INITIAL )
                ( %pid = order_item-%pid
                  %key = order_item-%tmp ) )
              LINK DATA(lt_item_order_links)
              FAILED DATA(ls_item_parent_read_failed).

          IF ls_item_parent_read_failed IS NOT INITIAL.
            MESSAGE i021(zcs03_implog) INTO DATA(lv_msg_021).
            RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_021 ).
          ENDIF.
        ENDIF.

        " 1. Neue Kunden erhalten ihre bisherige Nummernkreis-Nummer.
        LOOP AT mapped-zcs03r_customers
             ASSIGNING FIELD-SYMBOL(<customer_mapping>).
          <customer_mapping>-%key-Customerid =
            zcl_cs03_numbering=>next_customer_id( ).
        ENDLOOP.

        " 2. Jeden neuen Kontakt dem endgueltigen Kunden zuordnen.
        LOOP AT mapped-zcs03r_contacts
             ASSIGNING FIELD-SYMBOL(<contact_mapping>).

          IF <contact_mapping>-%tmp-Customerid IS NOT INITIAL.
            " Neuer Kontakt zu einem bereits vorhandenen Kunden.
            <contact_mapping>-%key-Customerid =
              <contact_mapping>-%tmp-Customerid.
          ELSE.
            " Neuer Kunde und neuer Kontakt werden gemeinsam aktiviert.
            READ TABLE lt_contact_customer_links
              ASSIGNING FIELD-SYMBOL(<parent_link>)
              WITH KEY pid COMPONENTS source-%pid = <contact_mapping>-%pid.

            IF sy-subrc <> 0.
              MESSAGE i022(zcs03_implog) INTO DATA(lv_msg_022).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_022 ).
            ENDIF.

            READ TABLE mapped-zcs03r_customers
              ASSIGNING FIELD-SYMBOL(<parent_mapping>)
              WITH KEY pid COMPONENTS %pid = <parent_link>-target-%pid.

            IF sy-subrc <> 0.
              MESSAGE i023(zcs03_implog) INTO DATA(lv_msg_023).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_023 ).
            ENDIF.

            IF <parent_mapping>-%key-Customerid IS INITIAL.
              MESSAGE i024(zcs03_implog) INTO DATA(lv_msg_024).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_024 ).
            ENDIF.

            <contact_mapping>-%key-Customerid =
              <parent_mapping>-%key-Customerid.
          ENDIF.
        ENDLOOP.

        " 3. Kontakt-IDs je Kunde ab der hoechsten vorhandenen ID vergeben.
        " RAP sperrt den Kunden als Lock-Master fuer UI-Aenderungen.
        LOOP AT mapped-zcs03r_contacts INTO DATA(ls_contact_group)
             GROUP BY ls_contact_group-Customerid.

          SELECT SINGLE FROM zcs03_contacts
            FIELDS MAX( contactid )
            WHERE customerid = @ls_contact_group-Customerid
            INTO @DATA(lv_highest_contactid).

          DATA(lv_next_contact_number) = CONV i( lv_highest_contactid ).
          DATA lv_contactid TYPE n LENGTH 6.

          LOOP AT GROUP ls_contact_group
               ASSIGNING FIELD-SYMBOL(<numbered_contact>).
            IF lv_next_contact_number >= 999999.
              MESSAGE i025(zcs03_implog) WITH ls_contact_group-Customerid INTO DATA(lv_msg_025).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_025 ).
            ENDIF.

            lv_next_contact_number += 1.
            lv_contactid = lv_next_contact_number.
            <numbered_contact>-%key-Contactid = lv_contactid.
          ENDLOOP.
        ENDLOOP.

        " 4. Neue Bestellungen dem endgueltigen Kunden zuordnen.
        LOOP AT mapped-zcs03r_custorders
             ASSIGNING FIELD-SYMBOL(<order_mapping>).

          IF <order_mapping>-%tmp-Customerid IS NOT INITIAL.
            <order_mapping>-%key-Customerid =
              <order_mapping>-%tmp-Customerid.
          ELSE.
            READ TABLE lt_order_customer_links
              ASSIGNING FIELD-SYMBOL(<order_parent_link>)
              WITH KEY pid COMPONENTS source-%pid = <order_mapping>-%pid.

            IF sy-subrc <> 0.
              MESSAGE i026(zcs03_implog) INTO DATA(lv_msg_026).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_026 ).
            ENDIF.

            READ TABLE mapped-zcs03r_customers
              ASSIGNING FIELD-SYMBOL(<order_customer_mapping>)
              WITH KEY pid COMPONENTS %pid = <order_parent_link>-target-%pid.

            IF sy-subrc <> 0.
              MESSAGE i027(zcs03_implog) INTO DATA(lv_msg_027).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_027 ).
            ENDIF.

            IF <order_customer_mapping>-%key-Customerid IS INITIAL.
              MESSAGE i028(zcs03_implog) INTO DATA(lv_msg_028).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_028 ).
            ENDIF.

            <order_mapping>-%key-Customerid =
              <order_customer_mapping>-%key-Customerid.
          ENDIF.
        ENDLOOP.

        " 5. Sechsstellige Bestellnummern je Kunde vergeben.
        " Customerid + Orderid bilden zusammen den fachlichen Schluessel.
        LOOP AT mapped-zcs03r_custorders INTO DATA(ls_order_group)
             GROUP BY ls_order_group-Customerid.

          SELECT SINGLE FROM zcs03_custorders
            FIELDS MAX( orderid )
            WHERE customerid = @ls_order_group-Customerid
            INTO @DATA(lv_highest_orderid).

          " Vorhandene Bestellnummern muessen zur numerischen Regel passen.
          IF lv_highest_orderid IS NOT INITIAL
             AND lv_highest_orderid CN '0123456789'.
            MESSAGE i029(zcs03_implog) WITH lv_highest_orderid ls_order_group-Customerid INTO DATA(lv_msg_029).
            RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_029 ).
          ENDIF.

          DATA(lv_next_order_number) = COND i(
            WHEN lv_highest_orderid IS INITIAL THEN 0
            ELSE CONV i( lv_highest_orderid ) ).
          DATA lv_orderid TYPE n LENGTH 6.

          LOOP AT GROUP ls_order_group
               ASSIGNING FIELD-SYMBOL(<numbered_order>).
            IF lv_next_order_number >= 999999.
              MESSAGE i030(zcs03_implog) WITH ls_order_group-Customerid INTO DATA(lv_msg_030).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_030 ).
            ENDIF.

            lv_next_order_number += 1.
            lv_orderid = lv_next_order_number.
            <numbered_order>-%key-Orderid = lv_orderid.
          ENDLOOP.
        ENDLOOP.

        " 6. Neue Positionen der endgueltigen Bestellung zuordnen.
        LOOP AT mapped-zcs03r_orderitems
             ASSIGNING FIELD-SYMBOL(<item_mapping>).

          IF <item_mapping>-%tmp-Customerid IS NOT INITIAL
             AND <item_mapping>-%tmp-Orderid IS NOT INITIAL.
            " Neue Position zu einer bereits vorhandenen Bestellung.
            <item_mapping>-%key-Customerid = <item_mapping>-%tmp-Customerid.
            <item_mapping>-%key-Orderid = <item_mapping>-%tmp-Orderid.
          ELSE.
            " Die Elternbestellung ist ebenfalls neu. Deren finales Mapping
            " enthaelt jetzt sowohl Customerid als auch Orderid.
            READ TABLE lt_item_order_links
              ASSIGNING FIELD-SYMBOL(<item_parent_link>)
              WITH KEY pid COMPONENTS source-%pid = <item_mapping>-%pid.

            IF sy-subrc <> 0.
              MESSAGE i031(zcs03_implog) INTO DATA(lv_msg_031).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_031 ).
            ENDIF.

            READ TABLE mapped-zcs03r_custorders
              ASSIGNING FIELD-SYMBOL(<item_parent_mapping>)
              WITH KEY pid COMPONENTS %pid = <item_parent_link>-target-%pid.

            IF sy-subrc <> 0.
              MESSAGE i032(zcs03_implog) INTO DATA(lv_msg_032).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_032 ).
            ENDIF.

            IF <item_parent_mapping>-%key-Customerid IS INITIAL
               OR <item_parent_mapping>-%key-Orderid IS INITIAL.
              MESSAGE i033(zcs03_implog) INTO DATA(lv_msg_033).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_033 ).
            ENDIF.

            <item_mapping>-%key-Customerid =
              <item_parent_mapping>-%key-Customerid.
            <item_mapping>-%key-Orderid =
              <item_parent_mapping>-%key-Orderid.
          ENDIF.
        ENDLOOP.

        " 7. Positionen je vollstaendigem Bestellschluessel nummerieren.
        " Gleiche Orderid bei unterschiedlichen Kunden ist zulaessig.
        LOOP AT mapped-zcs03r_orderitems INTO DATA(ls_item_group)
             GROUP BY ( Customerid = ls_item_group-Customerid
                        Orderid    = ls_item_group-Orderid )
             INTO DATA(ls_item_order_key).

          SELECT SINGLE FROM zcs03_orderitems
            FIELDS MAX( orderitem )
            WHERE customerid = @ls_item_order_key-Customerid
              AND orderid = @ls_item_order_key-Orderid
            INTO @DATA(lv_highest_orderitem).

          IF lv_highest_orderitem IS NOT INITIAL
             AND lv_highest_orderitem CN '0123456789'.
            MESSAGE i034(zcs03_implog) WITH lv_highest_orderitem INTO DATA(lv_msg_034).
            RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_034 ).
          ENDIF.

          DATA(lv_next_item_number) = COND i(
            WHEN lv_highest_orderitem IS INITIAL THEN 0
            ELSE CONV i( lv_highest_orderitem ) ).
          DATA lv_orderitem TYPE n LENGTH 3.

          LOOP AT GROUP ls_item_order_key
               ASSIGNING FIELD-SYMBOL(<numbered_item>).
            IF lv_next_item_number >= 999.
              MESSAGE i035(zcs03_implog) WITH ls_item_order_key-Customerid ls_item_order_key-Orderid INTO DATA(lv_msg_035).
              RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text = lv_msg_035 ).
            ENDIF.

            lv_next_item_number += 1.
            lv_orderitem = lv_next_item_number.
            <numbered_item>-%key-Orderitem = lv_orderitem.
          ENDLOOP.
        ENDLOOP.

      CATCH zcx_cs03_import INTO DATA(lx_numbering).
        " Technischer Notabbruch nach dem Point-of-no-return.
        RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text  = lx_numbering->error_text
                                                    previous = lx_numbering ).
    ENDTRY.

    " %pre/%pid/%tmp bleiben erhalten; nur %key wird gesetzt.
    " Alle vier Entitaeten haben jetzt eine explizite Schluesselzuordnung.
    " Die Speicherung und den Commit uebernimmt das Managed RAP Framework.
  ENDMETHOD.

  METHOD cleanup_finalize.
    " Kein eigener statischer Puffer vorhanden, daher nichts zu bereinigen.
  ENDMETHOD.

ENDCLASS.

