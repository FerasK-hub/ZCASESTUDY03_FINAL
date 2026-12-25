CLASS lhc_zcs03r_cust_doc DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS validateDocumentPdf FOR VALIDATE ON SAVE
      IMPORTING keys FOR zcs03r_cust_doc~validateDocumentPdf.
ENDCLASS.

CLASS lhc_zcs03r_cust_doc IMPLEMENTATION.
  METHOD validateDocumentPdf.
    CONSTANTS lc_pdf_header TYPE x LENGTH 5 VALUE '255044462D'.

    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_cust_doc
        FIELDS ( DocumentData MimeType FileName )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_documents)
      ENTITY zcs03r_cust_doc BY \_Customer
        FROM CORRESPONDING #( keys )
        LINK DATA(lt_customer_links).

    LOOP AT lt_documents INTO DATA(ls_document).
      READ TABLE lt_customer_links INTO DATA(ls_customer_link)
        WITH KEY source-%tky = ls_document-%tky.
      IF sy-subrc <> 0.
        APPEND VALUE #( %tky = ls_document-%tky ) TO failed-zcs03r_cust_doc.
        APPEND VALUE #(
          %tky = ls_document-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Kundenzuordnung des Dokuments konnte nicht ermittelt werden.' )
        ) TO reported-zcs03r_cust_doc.
        CONTINUE.
      ENDIF.

      " Frühere Fehlermeldung zu diesem Dokument zurücksetzen.
      APPEND VALUE #(
        %tky = ls_document-%tky
        %path-zcs03r_customers-%tky = ls_customer_link-target-%tky
        %state_area = 'PDF_CHECK'
      ) TO reported-zcs03r_cust_doc.

      DATA lv_error TYPE string.
      CLEAR lv_error.
      IF ls_document-DocumentData IS INITIAL OR ls_document-FileName IS INITIAL.
        lv_error = 'Bitte eine PDF-Datei hochladen.'.
      ELSEIF to_lower( ls_document-MimeType ) <> 'application/pdf'.
        lv_error = 'Es sind ausschließlich PDF-Dateien erlaubt.'.
      ELSEIF xstrlen( ls_document-DocumentData ) < 5.
        lv_error = 'Die Datei enthält keinen gültigen PDF-Header.'.
      ELSEIF ls_document-DocumentData(5) <> lc_pdf_header.
        lv_error = 'Die Datei enthält keinen gültigen PDF-Header.'.
      ENDIF.

      IF lv_error IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_document-%tky ) TO failed-zcs03r_cust_doc.
        APPEND VALUE #(
          %tky = ls_document-%tky
          %path-zcs03r_customers-%tky = ls_customer_link-target-%tky
          %state_area = 'PDF_CHECK'
          %element-DocumentData = if_abap_behv=>mk-on
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = lv_error )
        ) TO reported-zcs03r_cust_doc.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.



CLASS lcl_cs03_portal_pw_buffer DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-DATA gt_accounts TYPE HASHED TABLE OF zcs03_portal_usr
      WITH UNIQUE KEY customerid.
ENDCLASS.

CLASS lcl_cs03_portal_pw_buffer IMPLEMENTATION.
ENDCLASS.


CLASS lcl_cs03_invoice_buffer DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_request,
             customerid TYPE zcs03_customers-customerid,
             orderid    TYPE zcs03_custorders-orderid,
             document   TYPE REF TO zcl_cs03_order_pdf,
           END OF ty_request.
    CLASS-DATA gt_requests TYPE SORTED TABLE OF ty_request
                           WITH UNIQUE KEY customerid orderid.
ENDCLASS.

CLASS lcl_cs03_invoice_buffer IMPLEMENTATION.
ENDCLASS.

CLASS lcl_cs03_totals DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES tt_customer_keys TYPE TABLE FOR READ IMPORT zcs03r_customers.
    TYPES ts_customer_key TYPE STRUCTURE FOR READ IMPORT zcs03r_customers.
    TYPES ts_customer TYPE STRUCTURE FOR READ RESULT zcs03r_customers.
    TYPES tt_item_updates TYPE TABLE FOR UPDATE zcs03r_orderitems.
    TYPES tt_order_updates TYPE TABLE FOR UPDATE zcs03r_custorders.

    TYPES:
      BEGIN OF ty_plan,
        customer     TYPE ts_customer,
        sales        TYPE zcs03_customers-sales_volume,
        items        TYPE tt_item_updates,
        orders       TYPE tt_order_updates,
        error_number TYPE symsgno,
      END OF ty_plan.

    CLASS-METHODS build_plan
      IMPORTING is_key         TYPE ts_customer_key
      RETURNING VALUE(rs_plan) TYPE ty_plan.

    CLASS-METHODS recalculate
      IMPORTING it_keys TYPE tt_customer_keys.
ENDCLASS.

CLASS lcl_cs03_totals IMPLEMENTATION.
  METHOD build_plan.
    CONSTANTS lc_order_max TYPE decfloat34 VALUE '9999999999.99'.
    CONSTANTS lc_sales_max TYPE decfloat34 VALUE '99999999.99'.

    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_customers
        FIELDS ( Currency CurrencyTarget ChangeRateDate SalesVolume SalesVolumeTarget )
        WITH VALUE #( ( %tky = is_key-%tky ) )
        RESULT DATA(lt_customers)
        FAILED DATA(ls_customer_failed).

    IF ls_customer_failed IS NOT INITIAL OR lt_customers IS INITIAL.
      rs_plan-error_number = '049'.
      RETURN.
    ENDIF.
    rs_plan-customer = lt_customers[ 1 ].

    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_customers BY \_Orders
        FIELDS ( OrderTotal Discount Currency )
        WITH VALUE #( ( %tky = is_key-%tky ) )
        RESULT DATA(lt_orders)
        FAILED DATA(ls_order_failed).

    IF ls_order_failed IS NOT INITIAL.
      rs_plan-error_number = '049'.
      RETURN.
    ENDIF.

    DATA lv_sales TYPE decfloat34.

    LOOP AT lt_orders INTO DATA(ls_order).
      IF rs_plan-customer-Currency IS INITIAL OR ls_order-Currency IS INITIAL.
        rs_plan-error_number = '045'.
        RETURN.
      ENDIF.
      IF ls_order-Currency <> rs_plan-customer-Currency.
        rs_plan-error_number = '050'.
        RETURN.
      ENDIF.
      IF ls_order-Discount < 0 OR ls_order-Discount > 100.
        rs_plan-error_number = '046'.
        RETURN.
      ENDIF.

      READ ENTITIES OF zcs03r_customers IN LOCAL MODE
        ENTITY zcs03r_custorders BY \_Items
          FIELDS ( Quantity Price ItemTotal Currency )
          WITH VALUE #( ( %tky = ls_order-%tky ) )
          RESULT DATA(lt_items)
          FAILED DATA(ls_item_failed).

      IF ls_item_failed IS NOT INITIAL.
        rs_plan-error_number = '049'.
        RETURN.
      ENDIF.

      DATA lv_subtotal TYPE decfloat34.
      CLEAR lv_subtotal.

      LOOP AT lt_items INTO DATA(ls_item).
        IF ls_item-Currency IS INITIAL.
          rs_plan-error_number = '045'.
          RETURN.
        ENDIF.
        IF ls_item-Currency <> ls_order-Currency.
          rs_plan-error_number = '050'.
          RETURN.
        ENDIF.
        IF ls_item-Quantity < 0 OR ls_item-Price < 0.
          rs_plan-error_number = '047'.
          RETURN.
        ENDIF.

        DATA(lv_item_total) = round(
          val = CONV decfloat34( ls_item-Quantity )
                * CONV decfloat34( ls_item-Price )
          dec = 2 mode = cl_abap_math=>round_half_up ).

        IF abs( lv_item_total ) > lc_order_max.
          rs_plan-error_number = '048'.
          RETURN.
        ENDIF.

        lv_subtotal += lv_item_total.

        IF ls_item-ItemTotal <> lv_item_total.
          APPEND VALUE #(
            %tky = ls_item-%tky
            ItemTotal = EXACT #( lv_item_total )
          ) TO rs_plan-items.
        ENDIF.
      ENDLOOP.

      " Rabatt ist ein Prozentsatz (0 bis 100).
      DATA(lv_order_total) = round(
        val = lv_subtotal * ( 1 - CONV decfloat34( ls_order-Discount ) / 100 )
        dec = 2 mode = cl_abap_math=>round_half_up ).

      IF abs( lv_order_total ) > lc_order_max.
        rs_plan-error_number = '048'.
        RETURN.
      ENDIF.

      IF ls_order-OrderTotal <> lv_order_total.
        APPEND VALUE #(
          %tky = ls_order-%tky
          OrderTotal = EXACT #( lv_order_total )
        ) TO rs_plan-orders.
      ENDIF.

      lv_sales += lv_order_total.
    ENDLOOP.

    IF abs( lv_sales ) > lc_sales_max.
      rs_plan-error_number = '048'.
      RETURN.
    ENDIF.

    rs_plan-sales = EXACT #( lv_sales ).
  ENDMETHOD.

  METHOD recalculate.
    DATA(lt_keys) = it_keys.
    SORT lt_keys BY %tky.
    DELETE ADJACENT DUPLICATES FROM lt_keys COMPARING %tky.

    LOOP AT lt_keys INTO DATA(ls_key).
      DATA(ls_plan) = build_plan( ls_key ).
      IF ls_plan-error_number IS NOT INITIAL.
        CONTINUE.
      ENDIF.

      IF ls_plan-items IS NOT INITIAL.
        MODIFY ENTITIES OF zcs03r_customers IN LOCAL MODE
          ENTITY zcs03r_orderitems
            UPDATE FIELDS ( ItemTotal )
            WITH ls_plan-items
          FAILED DATA(ls_item_failed).
        IF ls_item_failed IS NOT INITIAL.
          CONTINUE.
        ENDIF.
      ENDIF.

      IF ls_plan-orders IS NOT INITIAL.
        MODIFY ENTITIES OF zcs03r_customers IN LOCAL MODE
          ENTITY zcs03r_custorders
            UPDATE FIELDS ( OrderTotal )
            WITH ls_plan-orders
          FAILED DATA(ls_order_failed).
        IF ls_order_failed IS NOT INITIAL.
          CONTINUE.
        ENDIF.
      ENDIF.

      IF ls_plan-sales <> ls_plan-customer-SalesVolume.
        " Quell- und Zielumsatz im selben Schritt aktualisieren,
        " unabhaengig von der Reihenfolge der Save-Determinations.
        DATA(ls_conversion) = zcl_cs03_currency=>convert(
          iv_amount = ls_plan-sales
          iv_source = ls_plan-customer-Currency
          iv_target = ls_plan-customer-CurrencyTarget
          iv_date   = ls_plan-customer-ChangeRateDate ).

        MODIFY ENTITIES OF zcs03r_customers IN LOCAL MODE
          ENTITY zcs03r_customers
            UPDATE FIELDS ( SalesVolume SalesVolumeTarget ChangeRateDate )
            WITH VALUE #(
              ( %tky = ls_plan-customer-%tky
                SalesVolume       = ls_plan-sales
                SalesVolumeTarget = ls_conversion-amount
                ChangeRateDate    = ls_conversion-rate_date ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


CLASS lhc_zcs03r_orderitems DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS recalcItemOnModify FOR DETERMINE ON MODIFY
       keys FOR zcs03r_orderitems~recalcItemOnModify.
    METHODS setItemUnit FOR DETERMINE ON MODIFY
       keys FOR zcs03r_orderitems~setItemUnit.
    METHODS validateStock FOR VALIDATE ON SAVE
       keys FOR zcs03r_orderitems~validateStock.
    METHODS validateItemPrice FOR VALIDATE ON SAVE
       keys FOR zcs03r_orderitems~validateItemPrice.

ENDCLASS.

CLASS lhc_zcs03r_orderitems IMPLEMENTATION.



  METHOD recalcItemOnModify.

    " Preis und Positionsbetrag im selben Schritt für den Entwurf ermitteln.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_orderitems
        FIELDS ( Customerid Orderid Orderitem Itemid Quantity Unit Currency Price ItemTotal )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_items).

    DATA lt_updates TYPE TABLE FOR UPDATE zcs03r_orderitems.
    LOOP AT lt_items INTO DATA(ls_item).
      DATA(ls_price) = zcl_cs03_item_price=>determine( CORRESPONDING #( ls_item ) ).
      DATA lv_total TYPE zcs03_orderitems-item_total.
      CLEAR lv_total.
      IF ls_price-found = abap_true AND ls_item-Quantity >= 0 AND ls_price-price >= 0.
        DATA(lv_amount) = round(
          val = CONV decfloat34( ls_item-Quantity ) * CONV decfloat34( ls_price-price )
          dec = 2 mode = cl_abap_math=>round_half_up ).
        IF abs( lv_amount ) <= CONV decfloat34( '9999999999.99' ).
          lv_total = EXACT #( lv_amount ).
        ENDIF.
      ENDIF.
      IF ls_item-Price <> ls_price-price OR ls_item-ItemTotal <> lv_total.
        APPEND VALUE #( %tky = ls_item-%tky
                        Price = ls_price-price
                        ItemTotal = lv_total ) TO lt_updates.
      ENDIF.
    ENDLOOP.

    IF lt_updates IS NOT INITIAL.
      MODIFY ENTITIES OF zcs03r_customers IN LOCAL MODE
        ENTITY zcs03r_orderitems
          UPDATE FIELDS ( Price ItemTotal )
          WITH lt_updates.
    ENDIF.

    " Bei neuen Entwuerfen die tatsaechliche Kompositionskette verwenden.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_orderitems BY \_Order
        FIELDS ( Customerid Orderid )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_orders).

    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_custorders BY \_Customer
        FIELDS ( Customerid )
        WITH CORRESPONDING #( lt_orders )
        RESULT DATA(lt_customers).

    lcl_cs03_totals=>recalculate( CORRESPONDING #( lt_customers ) ).

  ENDMETHOD.





  METHOD setItemUnit.
    MODIFY ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_orderitems
        UPDATE FIELDS ( Unit )
        WITH VALUE #( FOR key IN keys
          ( %tky = key-%tky Unit = 'ST' ) ).
  ENDMETHOD.

  METHOD validateStock.

    TYPES:
      BEGIN OF ty_demand,
        itemid    TYPE zcs03_orderitems-itemid,
        warehouse TYPE zexam03_acmat-factory_warehouse,
        quantity  TYPE decfloat34,
      END OF ty_demand.
    DATA lt_demand TYPE HASHED TABLE OF ty_demand WITH UNIQUE KEY itemid warehouse.
    DATA ls_demand TYPE ty_demand.

    " Die vorläufigen Schlüssel neuer Drafts über die Komposition auflösen.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_orderitems
        FIELDS ( Itemid FactoryWarehouse Quantity Unit )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_checked)
      ENTITY zcs03r_orderitems BY \_Order
        FIELDS ( Status ) WITH CORRESPONDING #( keys )
        RESULT DATA(lt_parents)
        LINK DATA(lt_order_links)
      FAILED DATA(ls_items_failed).

    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_custorders BY \_Customer
        FIELDS ( Customerid ) WITH CORRESPONDING #( lt_parents )
        RESULT DATA(lt_customers)
        LINK DATA(lt_customer_links)
      FAILED DATA(ls_parents_failed).

    " Alle offenen Bestellungen der betroffenen Kunden aus dem RAP-Puffer.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_customers BY \_Orders
        FIELDS ( Status ) WITH CORRESPONDING #( lt_customers )
        RESULT DATA(lt_orders)
      FAILED DATA(ls_orders_failed).
    DELETE lt_orders WHERE Status = 'BA' OR Status = 'BS'.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_custorders BY \_Items
        FIELDS ( Itemid FactoryWarehouse Quantity Unit )
        WITH CORRESPONDING #( lt_orders )
        RESULT DATA(lt_open_items)
      FAILED DATA(ls_open_failed).

    IF ls_items_failed IS NOT INITIAL OR ls_parents_failed IS NOT INITIAL
       OR ls_orders_failed IS NOT INITIAL OR ls_open_failed IS NOT INITIAL
       OR lines( lt_checked ) <> lines( keys )
       OR lines( lt_order_links ) <> lines( lt_checked )
       OR lines( lt_customer_links ) <> lines( lt_parents ).
      LOOP AT keys INTO DATA(ls_key).
        APPEND VALUE #( %tky = ls_key-%tky ) TO failed-zcs03r_orderitems.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %msg = new_message( id = 'ZCS03_WAREHOUSE' number = '007'
                              severity = if_abap_behv_message=>severity-error )
        ) TO reported-zcs03r_orderitems.
      ENDLOOP.
      RETURN.
    ENDIF.

    DATA lt_articles TYPE RANGE OF zcs03_orderitems-itemid.
    lt_articles = VALUE #( FOR item IN lt_checked
      ( sign = 'I' option = 'EQ' low = item-Itemid ) ).
    IF lt_articles IS INITIAL.
      RETURN.
    ENDIF.
    SORT lt_articles BY low.
    DELETE ADJACENT DUPLICATES FROM lt_articles COMPARING low.

    SELECT FROM zcs03vh_warehouse
      FIELDS Itemid, FactoryWarehouse, QuantWarehouse, UnitMeas
      WHERE Itemid IN @lt_articles
      INTO TABLE @DATA(lt_stock).

    " Der Entwurf ersetzt den gesamten aktiven Stand desselben Kunden.
    DATA lt_customer_ids TYPE RANGE OF zcs03_customers-customerid.
    lt_customer_ids = VALUE #( FOR customer IN lt_customers
      ( sign = 'I' option = 'EQ' low = customer-Customerid ) ).

    SELECT FROM zcs03_orderitems AS pos
      INNER JOIN zcs03_custorders AS ord
        ON  ord~customerid = pos~customerid
        AND ord~orderid    = pos~orderid
      FIELDS pos~itemid, pos~factory_warehouse, pos~quantity
      WHERE pos~customerid NOT IN @lt_customer_ids
        AND pos~itemid IN @lt_articles
        AND pos~factory_warehouse <> @space
        AND pos~unit = 'ST' AND pos~quantity > 0
        AND ord~status NOT IN ( 'BA', 'BS' )
      INTO TABLE @DATA(lt_other_items).

    LOOP AT lt_other_items INTO DATA(ls_other).
      ls_demand = VALUE #( itemid    = ls_other-itemid
                           warehouse = ls_other-factory_warehouse
                           quantity  = ls_other-quantity ).
      COLLECT ls_demand INTO lt_demand.
    ENDLOOP.

    LOOP AT lt_open_items INTO DATA(ls_open).
      CHECK ls_open-Quantity > 0 AND ls_open-Unit = 'ST'
        AND ls_open-FactoryWarehouse IS NOT INITIAL.
      ls_demand = VALUE #( itemid    = ls_open-Itemid
                           warehouse = ls_open-FactoryWarehouse
                           quantity  = ls_open-Quantity ).
      COLLECT ls_demand INTO lt_demand.
    ENDLOOP.

    LOOP AT lt_checked INTO DATA(ls_item).
      APPEND VALUE #( %tky = ls_item-%tky
                      %state_area = 'STOCK' ) TO reported-zcs03r_orderitems.

      DATA(ls_order_key) = lt_order_links[ source-%tky = ls_item-%tky ]-target.
      DATA(ls_customer_key) = lt_customer_links[ source-%tky = ls_order_key-%tky ]-target.
      DATA(ls_parent) = lt_parents[ %tky = ls_order_key-%tky ].
      CHECK ls_parent-Status <> 'BA' AND ls_parent-Status <> 'BS'.

      DATA lv_number TYPE symsgno.
      DATA lv_total TYPE decfloat34.
      DATA lv_stock TYPE zexam03_acmat-quant_warehouse.
      CLEAR: lv_number, lv_total, lv_stock.

      IF ls_item-Itemid IS INITIAL.
        lv_number = '002'.
      ELSEIF ls_item-FactoryWarehouse IS INITIAL.
        lv_number = '003'.
      ELSEIF ls_item-Quantity <= 0 OR frac( ls_item-Quantity ) <> 0
          OR ls_item-Unit <> 'ST'.
        lv_number = '004'.
      ELSE.
        READ TABLE lt_stock INTO DATA(ls_stock)
          WITH KEY Itemid = ls_item-Itemid FactoryWarehouse = ls_item-FactoryWarehouse.
        IF sy-subrc <> 0 OR ls_stock-UnitMeas <> ls_item-Unit.
          lv_number = '005'.
        ELSE.
          lv_stock = ls_stock-QuantWarehouse.
          lv_total = VALUE #( lt_demand[ itemid = ls_item-Itemid
                                         warehouse = ls_item-FactoryWarehouse ]-quantity OPTIONAL ).
          IF lv_total < ls_item-Quantity.
            lv_number = '007'.
          ELSEIF lv_total > lv_stock.
            lv_number = '006'.
          ENDIF.
        ENDIF.
      ENDIF.

      CHECK lv_number IS NOT INITIAL.
      APPEND VALUE #( %tky = ls_item-%tky ) TO failed-zcs03r_orderitems.
      APPEND VALUE #(
        %tky = ls_item-%tky
        %state_area = 'STOCK'
        %path = VALUE #( zcs03r_customers-%tky = ls_customer_key-%tky
                         zcs03r_custorders-%tky = ls_order_key-%tky )
        %element-Itemid = COND #( WHEN lv_number = '002' THEN if_abap_behv=>mk-on )
        %element-FactoryWarehouse = COND #(
          WHEN lv_number = '003' OR lv_number = '005' THEN if_abap_behv=>mk-on )
        %element-Quantity = COND #(
          WHEN lv_number = '004' OR lv_number = '006' THEN if_abap_behv=>mk-on )
        %msg = new_message(
          id = 'ZCS03_WAREHOUSE'
          number = lv_number
          severity = if_abap_behv_message=>severity-error
          v1 = CONV #( ls_item-Itemid )
          v2 = CONV #( ls_item-FactoryWarehouse )
          v3 = CONV #( |{ lv_total NUMBER = USER }| )
          v4 = CONV #( |{ lv_stock NUMBER = USER }| ) )
      ) TO reported-zcs03r_orderitems.
    ENDLOOP.
  ENDMETHOD.

  METHOD validateItemPrice.

    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_orderitems
        FIELDS ( Customerid Orderid Orderitem Itemid Quantity Unit Currency Price )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_items)
      ENTITY zcs03r_orderitems BY \_Order
        FIELDS ( Customerid Orderid )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_orders)
        LINK DATA(lt_order_links).

    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_custorders BY \_Customer
        FROM CORRESPONDING #( lt_orders )
        LINK DATA(lt_customer_links).

    LOOP AT lt_items INTO DATA(ls_item).
      DATA ls_message LIKE LINE OF reported-zcs03r_orderitems.
      CLEAR ls_message.
      ls_message-%tky = ls_item-%tky.

      READ TABLE lt_order_links ASSIGNING FIELD-SYMBOL(<order_link>)
        WITH KEY source-%tky = ls_item-%tky.
      IF sy-subrc = 0.
        READ TABLE lt_customer_links ASSIGNING FIELD-SYMBOL(<customer_link>)
          WITH KEY source-%tky = <order_link>-target-%tky.
        IF sy-subrc = 0.
          ls_message-%path-zcs03r_customers-%tky = <customer_link>-target-%tky.
          ls_message-%path-zcs03r_custorders-%tky = <order_link>-target-%tky.
          ls_message-%state_area = 'ITEM_PRICE'.
          APPEND ls_message TO reported-zcs03r_orderitems.
        ENDIF.
      ENDIF.

      " Fehlende Stammdaten und ungültige Mengen prüft die bestehende Logik.
      CHECK ls_item-Itemid IS NOT INITIAL AND ls_item-Currency IS NOT INITIAL
        AND ls_item-Quantity > 0 AND frac( ls_item-Quantity ) = 0 AND ls_item-Unit = 'ST'.

      DATA(ls_price) = zcl_cs03_item_price=>determine( CORRESPONDING #( ls_item ) ).
      IF ls_price-found = abap_true AND ls_item-Price = ls_price-price.
        CONTINUE.
      ENDIF.

      DATA(lv_message) = COND string(
        WHEN ls_price-found = abap_false
        THEN |Keine passende Preisstaffel für Artikel { ls_item-Itemid } in { ls_item-Currency }.|
        ELSE 'Der Staffelpreis hat sich geändert. Bitte die Menge erneut eingeben.' ).

      APPEND VALUE #( %tky = ls_item-%tky ) TO failed-zcs03r_orderitems.
      ls_message-%element-Itemid = if_abap_behv=>mk-on.
      ls_message-%element-Quantity = if_abap_behv=>mk-on.
      ls_message-%msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-error
        text = lv_message ).
      APPEND ls_message TO reported-zcs03r_orderitems.
    ENDLOOP.
  ENDMETHOD.



ENDCLASS.


CLASS lhc_zcs03r_custorders DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS setOrderDefaults FOR DETERMINE ON MODIFY
       keys FOR zcs03r_custorders~setOrderDefaults.
    METHODS recalcOrderOnModify FOR DETERMINE ON MODIFY
       keys FOR zcs03r_custorders~recalcOrderOnModify.

    METHODS recalcOrderOnSave FOR DETERMINE ON SAVE
       keys FOR zcs03r_custorders~recalcOrderOnSave.
    METHODS GetDefaultsForItems FOR READ
       keys FOR FUNCTION zcs03r_custorders~GetDefaultsForItems RESULT result.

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

  METHOD recalcOrderOnModify.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_custorders BY \_Customer
        FIELDS ( Customerid )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_customers).

    lcl_cs03_totals=>recalculate( CORRESPONDING #( lt_customers ) ).
  ENDMETHOD.

  METHOD recalcOrderOnSave.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_custorders BY \_Customer
        FIELDS ( Customerid )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_customers).

    lcl_cs03_totals=>recalculate( CORRESPONDING #( lt_customers ) ).
  ENDMETHOD.

  METHOD GetDefaultsForItems.
    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
  ENTITY zcs03r_custorders
    FIELDS ( Currency )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_orders).

    result = VALUE #(
      FOR ls_order IN lt_orders
      ( %tky = ls_order-%tky
        %param-Unit = 'ST'
        %param-Currency = COND #(
          WHEN ls_order-Currency IS NOT INITIAL
          THEN ls_order-Currency
          ELSE zcl_cs03_customiz=>get_value( 'DEFAULT_CURRENCY' ) )
      )
    ).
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
    METHODS recalcHierarchyOnSave FOR DETERMINE ON SAVE
       keys FOR zcs03r_customers~recalcHierarchyOnSave.

    METHODS validateHierarchy FOR VALIDATE ON SAVE
       keys FOR zcs03r_customers~validateHierarchy.
    METHODS GetDefaultsForOrders FOR READ
       keys FOR FUNCTION zcs03r_customers~GetDefaultsForOrders RESULT result.
    METHODS cancelOrders FOR MODIFY
       keys FOR ACTION zcs03r_customers~cancelOrders RESULT result.
    METHODS showStatistics FOR MODIFY
       keys FOR ACTION zcs03r_customers~showStatistics.
    METHODS GetDefaultsForShowStatistics FOR READ
       keys FOR FUNCTION zcs03r_customers~GetDefaultsForShowStatistics RESULT result.

    METHODS completeSales
      IMPORTING it_keys TYPE tt_sales_keys.

    METHODS createInvoices FOR MODIFY
      IMPORTING keys FOR ACTION zcs03r_customers~createInvoices.
    METHODS setPortalPassword FOR MODIFY
       keys FOR ACTION zcs03r_customers~setPortalPassword.
    METHODS sendInvoiceMail FOR MODIFY
       keys FOR ACTION zcs03r_customers~sendInvoiceMail.

ENDCLASS.

CLASS lhc_zcs03r_customers IMPLEMENTATION.


  METHOD createInvoices.
    LOOP AT keys INTO DATA(ls_key).
      IF ls_key-%is_draft = if_abap_behv=>mk-on OR ls_key-Customerid IS INITIAL.
        APPEND VALUE #( %tky = ls_key-%tky ) TO failed-zcs03r_customers.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Bitte den Kunden und seine Bestellungen zuerst speichern.' )
        ) TO reported-zcs03r_customers.
        CONTINUE.
      ENDIF.

      " PLZ-DCL der Kunden-CDS beruecksichtigen.
      SELECT SINGLE FROM zcs03r_customers
        FIELDS Customerid
        WHERE Customerid = @ls_key-Customerid
        INTO @DATA(lv_customerid).
      IF sy-subrc <> 0.
        APPEND VALUE #( %tky = ls_key-%tky %fail-cause = if_abap_behv=>cause-unauthorized )
          TO failed-zcs03r_customers.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Kunde nicht gefunden oder keine Berechtigung.' )
        ) TO reported-zcs03r_customers.
        CONTINUE.
      ENDIF.

      DATA lt_orderids TYPE STANDARD TABLE OF zcs03_custorders-orderid WITH EMPTY KEY.
      SELECT FROM zcs03r_custorders
        FIELDS Orderid
        WHERE Customerid = @lv_customerid AND Status <> 'BS'
        INTO TABLE @lt_orderids.

      DATA lv_requested TYPE i.
      DATA lv_invalid TYPE i.
      CLEAR: lv_requested, lv_invalid.

      LOOP AT lt_orderids INTO DATA(lv_orderid).
        SELECT SINGLE FROM zcs03_invoice
          FIELDS invoice_no
          WHERE customerid = @lv_customerid AND orderid = @lv_orderid
          INTO @DATA(lv_existing_invoice).
        IF sy-subrc = 0.
          CONTINUE.
        ENDIF.

        DATA(lo_prepared_invoice) = zcl_cs03_order_pdf=>prepare_invoice(
          iv_customerid = lv_customerid iv_orderid = lv_orderid ).
        IF lo_prepared_invoice IS NOT BOUND.
          lv_invalid += 1.
          CONTINUE.
        ENDIF.

        INSERT VALUE #( customerid = lv_customerid orderid = lv_orderid
                        document = lo_prepared_invoice )
          INTO TABLE lcl_cs03_invoice_buffer=>gt_requests.
        IF sy-subrc = 0.
          lv_requested += 1.
        ENDIF.
      ENDLOOP.

      IF lv_requested = 0.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-information
            text = |Keine neuen abrechenbaren Bestellungen. Zu prüfen: { lv_invalid }.| )
        ) TO reported-zcs03r_customers.
      ELSEIF lv_invalid > 0.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-warning
            text = |{ lv_invalid } Bestellungen sind nicht abrechenbar und wurden übersprungen.| )
        ) TO reported-zcs03r_customers.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.





  METHOD GetDefaultsForOrders.

    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_customers
        FIELDS ( Currency )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_customers).

    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    result = VALUE #(
      FOR ls_customer IN lt_customers
      ( %tky             = ls_customer-%tky
        %param-OrderDate = lv_today
        %param-Currency  = ls_customer-Currency
        %param-Status = zcl_cs03_customiz=>get_value(
  'DEFAULT_ORDER_STATUS' )
  )
    ).



  ENDMETHOD.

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

    IF requested_authorizations-%action-showStatistics = if_abap_behv=>mk-on.
      result-%action-showStatistics = COND #(
        WHEN zcl_cs03_stat_auth=>is_allowed( ) = abap_true
        THEN if_abap_behv=>auth-allowed
        ELSE if_abap_behv=>auth-unauthorized ).
    ENDIF.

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


  METHOD recalcHierarchyOnSave.
    lcl_cs03_totals=>recalculate( CORRESPONDING #( keys ) ).
  ENDMETHOD.

  METHOD validateHierarchy.
    LOOP AT keys INTO DATA(ls_key).
      APPEND VALUE #(
        %tky = ls_key-%tky
        %state_area = 'ORDER_TOTALS'
      ) TO reported-zcs03r_customers.

      DATA(ls_plan) = lcl_cs03_totals=>build_plan(
        CORRESPONDING #( ls_key ) ).

      IF ls_plan-error_number IS INITIAL
         AND ( ls_plan-items IS NOT INITIAL
               OR ls_plan-orders IS NOT INITIAL
               OR ls_plan-customer-SalesVolume <> ls_plan-sales ).
        ls_plan-error_number = '051'.
      ENDIF.

      IF ls_plan-error_number IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_key-%tky ) TO failed-zcs03r_customers.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %state_area = 'ORDER_TOTALS'
          %msg = new_message(
            id = 'ZCS03_IMPLOG'
            number = ls_plan-error_number
            severity = if_abap_behv_message=>severity-error )
        ) TO reported-zcs03r_customers.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.



  METHOD cancelOrders.
    DATA lt_updates TYPE TABLE FOR UPDATE zcs03r_custorders.

    LOOP AT keys INTO DATA(ls_key).
      READ ENTITIES OF zcs03r_customers IN LOCAL MODE
        ENTITY zcs03r_customers BY \_Orders
          FIELDS ( Status )
          WITH VALUE #( ( %tky = ls_key-%tky ) )
          RESULT DATA(lt_orders)
          FAILED DATA(ls_read_failed).

      IF ls_read_failed IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_key-%tky ) TO failed-zcs03r_customers.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %msg = new_message(
            id = 'ZCS03_IMPLOG'
            number = '052'
            severity = if_abap_behv_message=>severity-error )
        ) TO reported-zcs03r_customers.
        CONTINUE.
      ENDIF.

      lt_updates = VALUE #( FOR ls_order IN lt_orders
        WHERE ( Status <> 'BS' )
        ( %tky = ls_order-%tky Status = 'BS' ) ).

      IF lt_updates IS NOT INITIAL.
        MODIFY ENTITIES OF zcs03r_customers IN LOCAL MODE
          ENTITY zcs03r_custorders
            UPDATE FIELDS ( Status ) WITH lt_updates
          FAILED DATA(ls_update_failed)
          REPORTED DATA(ls_update_reported).

        APPEND LINES OF ls_update_reported-zcs03r_custorders
          TO reported-zcs03r_custorders.
        APPEND LINES OF ls_update_reported-zcs03r_customers
          TO reported-zcs03r_customers.

        IF ls_update_failed IS NOT INITIAL.
          APPEND VALUE #( %tky = ls_key-%tky ) TO failed-zcs03r_customers.
          APPEND VALUE #(
            %tky = ls_key-%tky
            %msg = new_message(
              id = 'ZCS03_IMPLOG'
              number = '053'
              severity = if_abap_behv_message=>severity-error )
          ) TO reported-zcs03r_customers.
          CONTINUE.
        ENDIF.
      ENDIF.

      READ ENTITIES OF zcs03r_customers IN LOCAL MODE
        ENTITY zcs03r_customers
          ALL FIELDS WITH VALUE #( ( %tky = ls_key-%tky ) )
          RESULT DATA(lt_customers)
          FAILED DATA(ls_customer_failed).

      IF ls_customer_failed IS NOT INITIAL OR lt_customers IS INITIAL.
        APPEND VALUE #( %tky = ls_key-%tky ) TO failed-zcs03r_customers.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %msg = new_message(
            id = 'ZCS03_IMPLOG'
            number = '052'
            severity = if_abap_behv_message=>severity-error )
        ) TO reported-zcs03r_customers.
        CONTINUE.
      ENDIF.

      LOOP AT lt_customers INTO DATA(ls_customer).
        APPEND VALUE #(
          %tky = ls_customer-%tky
          %param = ls_customer
        ) TO result.
      ENDLOOP.

      APPEND VALUE #(
        %tky = ls_key-%tky
        %msg = new_message(
          id = 'ZCS03_IMPLOG'
          number = COND #( WHEN ls_key-%is_draft = if_abap_behv=>mk-on
                           THEN '055' ELSE '054' )
          severity = if_abap_behv_message=>severity-success
         v1 = CONV symsgv( lines( lt_updates ) ) )
      ) TO reported-zcs03r_customers.
    ENDLOOP.
  ENDMETHOD.





  METHOD showStatistics.

    IF zcl_cs03_stat_auth=>is_allowed( ) = abap_false.
      LOOP AT keys INTO DATA(ls_denied_key).
        APPEND VALUE #( %tky = ls_denied_key-%tky )
          TO failed-zcs03r_customers.
        APPEND VALUE #(
          %tky = ls_denied_key-%tky
          %op-%action-showStatistics = if_abap_behv=>mk-on
          %msg = new_message(
            id = 'ZCS03_STAT'
            number = '004'
            severity = if_abap_behv_message=>severity-error )
        ) TO reported-zcs03r_customers.
      ENDLOOP.
      RETURN.
    ENDIF.

    DATA lo_statistics TYPE REF TO zif_statistics03.

    TRY.
        lo_statistics = zcl_cs03_statistics_factory=>get_instance( ).
      CATCH zcx_cs03_statistics INTO DATA(lx_statistics).
        LOOP AT keys INTO DATA(ls_failed_key).
          APPEND VALUE #( %tky = ls_failed_key-%tky )
            TO failed-zcs03r_customers.
          APPEND VALUE #(
            %tky = ls_failed_key-%tky
            %op-%action-showStatistics = if_abap_behv=>mk-on
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = lx_statistics->get_text( ) )
          ) TO reported-zcs03r_customers.
        ENDLOOP.
        RETURN.
    ENDTRY.

    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).
    LOOP AT keys INTO DATA(ls_key).

      IF ls_key-Customerid IS INITIAL.
        APPEND VALUE #( %tky = ls_key-%tky )
          TO failed-zcs03r_customers.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %op-%action-showStatistics = if_abap_behv=>mk-on
            %msg = new_message(
              id = 'ZCS03_STAT'
              number = '002'
              severity = if_abap_behv_message=>severity-error )
        ) TO reported-zcs03r_customers.
        CONTINUE.
      ENDIF.

      IF ls_key-%param-FiscalYear CN '0123456789'
         OR ls_key-%param-FiscalYear = '0000'
         OR ls_key-%param-FiscalYear > lv_today(4)
         OR ls_key-%param-Currency IS INITIAL
         OR ls_key-%param-KeyDate IS INITIAL
         OR ls_key-%param-KeyDate > lv_today
         OR ( ls_key-%param-Currency <> 'EUR' AND ls_key-%param-Currency <> 'USD'
              AND ls_key-%param-Currency <> 'GBP' AND ls_key-%param-Currency <> 'CHF'
              AND ls_key-%param-Currency <> 'JPY' ).
        APPEND VALUE #( %tky = ls_key-%tky )
          TO failed-zcs03r_customers.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %op-%action-showStatistics = if_abap_behv=>mk-on
          %msg = new_message(
            id = 'ZCS03_STAT'
            number = '003'
            severity = if_abap_behv_message=>severity-error )
        ) TO reported-zcs03r_customers.
        CONTINUE.
      ENDIF.

      TRY.
          DATA(lv_average) = lo_statistics->averageSales(
            iv_customerid = ls_key-Customerid
            iv_year = CONV i( ls_key-%param-FiscalYear )
            iv_currency = ls_key-%param-Currency
            iv_key_date = ls_key-%param-KeyDate ).

          DATA(lv_maximum) = lo_statistics->maxSales(
            iv_customerid = ls_key-Customerid
            iv_currency = ls_key-%param-Currency
            iv_key_date = ls_key-%param-KeyDate ).

          DATA(lv_daily) = lo_statistics->daySales(
            iv_year = CONV i( ls_key-%param-FiscalYear )
            iv_currency = ls_key-%param-Currency
            iv_key_date = ls_key-%param-KeyDate ).
        CATCH zcx_cs03_statistics INTO DATA(lx_conversion).
          APPEND VALUE #( %tky = ls_key-%tky )
            TO failed-zcs03r_customers.
          APPEND VALUE #(
            %tky = ls_key-%tky
            %op-%action-showStatistics = if_abap_behv=>mk-on
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = lx_conversion->get_text( ) )
          ) TO reported-zcs03r_customers.
          CONTINUE.
      ENDTRY.

      DATA(lv_newline) = cl_abap_char_utilities=>newline.
      DATA(lv_decimals) = COND i( WHEN ls_key-%param-Currency = 'JPY' THEN 0 ELSE 2 ).

      APPEND VALUE #(
        %tky = ls_key-%tky
        %op-%action-showStatistics = if_abap_behv=>mk-on
        %msg = new_message(
          id = 'ZCS03_STAT'
          number = '001'
          severity = if_abap_behv_message=>severity-information
          v1 = |Kunde { ls_key-Customerid } – GJ { ls_key-%param-FiscalYear } – { ls_key-%param-Currency }|
          v2 = |{ lv_newline }Durchschnitt: { lv_average DECIMALS = lv_decimals NUMBER = USER }|
          v3 = |{ lv_newline }Max. Bestellbetrag: { lv_maximum DECIMALS = lv_decimals NUMBER = USER }|
          v4 = |{ lv_newline }Pro Tag (alle Kunden): { lv_daily DECIMALS = lv_decimals NUMBER = USER }| )
      ) TO reported-zcs03r_customers.

    ENDLOOP.

  ENDMETHOD.








  METHOD GetDefaultsForShowStatistics.
    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    READ ENTITIES OF zcs03r_customers IN LOCAL MODE
      ENTITY zcs03r_customers
        FIELDS ( Currency CurrencyTarget )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_customers).

    LOOP AT lt_customers INTO DATA(ls_customer).
      DATA(lv_currency) = ls_customer-CurrencyTarget.

      IF lv_currency <> 'EUR' AND lv_currency <> 'USD'
         AND lv_currency <> 'GBP' AND lv_currency <> 'CHF'
         AND lv_currency <> 'JPY'.
        lv_currency = ls_customer-Currency.
      ENDIF.

      IF lv_currency <> 'EUR' AND lv_currency <> 'USD'
         AND lv_currency <> 'GBP' AND lv_currency <> 'CHF'
         AND lv_currency <> 'JPY'.
        lv_currency = 'EUR'.
      ENDIF.

      APPEND VALUE #(
        %tky             = ls_customer-%tky
        %param-FiscalYear = lv_today(4)
        %param-Currency   = lv_currency
        %param-KeyDate    = lv_today
      ) TO result.
    ENDLOOP.
  ENDMETHOD.






  METHOD setPortalPassword.
    LOOP AT keys INTO DATA(ls_key).
      DATA lv_error TYPE string.
      CLEAR lv_error.

      IF lines( keys ) <> 1.
        lv_error = 'Bitte genau einen Kunden auswählen.'.
      ELSEIF ls_key-%is_draft = if_abap_behv=>mk-on OR ls_key-Customerid IS INITIAL.
        lv_error = 'Bitte den Kunden zuerst speichern.'.
      ELSEIF ls_key-%param-NewPassword <> ls_key-%param-ConfirmPassword.
        lv_error = 'Die beiden Passwörter stimmen nicht überein.'.
      ELSEIF strlen( ls_key-%param-NewPassword ) < 12
          OR strlen( ls_key-%param-NewPassword ) > 128.
        lv_error = 'Das Passwort muss 12 bis 128 Zeichen enthalten.'.
      ELSE.
        TRY.
            DATA(ls_account) = zcl_cs03_portal_auth=>prepare_password(
              iv_customerid = CONV zcs03_portal_usr-customerid( ls_key-Customerid )
              iv_password   = CONV string( ls_key-%param-NewPassword ) ).

            IF ls_account-customerid IS INITIAL.
              lv_error = 'Keine Berechtigung oder Kunde nicht vorhanden.'.
            ELSE.
              DELETE TABLE lcl_cs03_portal_pw_buffer=>gt_accounts
                WITH TABLE KEY customerid = ls_account-customerid.
              INSERT ls_account INTO TABLE lcl_cs03_portal_pw_buffer=>gt_accounts.
            ENDIF.
          CATCH cx_root.
            lv_error = 'Das Passwort konnte nicht verarbeitet werden.'.
        ENDTRY.
      ENDIF.

      IF lv_error IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_key-%tky ) TO failed-zcs03r_customers.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = lv_error ) ) TO reported-zcs03r_customers.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.



  METHOD sendInvoiceMail.
    LOOP AT keys INTO DATA(ls_key).
      DATA lv_error TYPE string.
      CLEAR lv_error.

      IF lines( keys ) <> 1.
        lv_error = 'Bitte genau einen Kunden auswaehlen.'.
      ELSEIF ls_key-%is_draft = if_abap_behv=>mk-on OR ls_key-Customerid IS INITIAL.
        lv_error = 'Bitte den Kunden zuerst speichern.'.
      ELSE.
        DATA(ls_result) = zcl_cs03_invoice_email=>send_for_customer(
          iv_customerid = ls_key-Customerid ).
        IF ls_result-ok = abap_true.
          APPEND VALUE #(
            %tky = ls_key-%tky
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-success
              text     = ls_result-message )
          ) TO reported-zcs03r_customers.
        ELSE.
          lv_error = ls_result-message.
        ENDIF.
      ENDIF.

      IF lv_error IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_key-%tky ) TO failed-zcs03r_customers.
        APPEND VALUE #(
          %tky = ls_key-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = lv_error )
        ) TO reported-zcs03r_customers.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.



ENDCLASS.


CLASS lsc_zcs03r_customers DEFINITION
  INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.
    METHODS adjust_numbers REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.

    METHODS save_modified REDEFINITION.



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

    LOOP AT mapped-zcs03r_cust_doc ASSIGNING FIELD-SYMBOL(<document_mapping>).
      TRY.
          IF <document_mapping>-%tmp-DocumentUuid IS INITIAL.
            <document_mapping>-%key-DocumentUuid = cl_system_uuid=>create_uuid_x16_static( ).
          ELSE.
            <document_mapping>-%key-DocumentUuid = <document_mapping>-%tmp-DocumentUuid.
          ENDIF.
        CATCH cx_uuid_error INTO DATA(lx_document_uuid).
          RAISE EXCEPTION NEW lcx_cs03_rap_numbering( iv_text  = 'Dokument-UUID konnte nicht vergeben werden.'
                                                      previous = lx_document_uuid ).
      ENDTRY.
    ENDLOOP.

    " %pre/%pid/%tmp bleiben erhalten; nur %key wird gesetzt.
    " Alle vier Entitaeten haben jetzt eine explizite Schluesselzuordnung.
    " Die Speicherung und den Commit uebernimmt das Managed RAP Framework.
  ENDMETHOD.

  METHOD cleanup_finalize.
    " Kein eigener statischer Puffer vorhanden, daher nichts zu bereinigen.
    CLEAR lcl_cs03_invoice_buffer=>gt_requests.

    CLEAR lcl_cs03_portal_pw_buffer=>gt_accounts.
  ENDMETHOD.



  METHOD save_modified.
    LOOP AT lcl_cs03_invoice_buffer=>gt_requests INTO DATA(ls_invoice_request)
      GROUP BY ( customerid = ls_invoice_request-customerid ) INTO DATA(ls_invoice_group).

      DATA lv_invoices_saved TYPE i.
      DATA lv_invoices_failed TYPE i.
      CLEAR: lv_invoices_saved, lv_invoices_failed.

      LOOP AT GROUP ls_invoice_group INTO DATA(ls_invoice_order).
        TRY.
            DATA(ls_saved_invoice) = ls_invoice_order-document->persist_prepared_invoice( ).
            IF ls_saved_invoice-invoice_no IS NOT INITIAL.
              lv_invoices_saved += 1.
            ELSE.
              lv_invoices_failed += 1.
            ENDIF.
          CATCH cx_root.
            lv_invoices_failed += 1.
        ENDTRY.
      ENDLOOP.

      IF lv_invoices_failed = 0.
        APPEND VALUE #(
          %key-Customerid = ls_invoice_group-customerid
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-success
            text = |{ lv_invoices_saved } Rechnungen gespeichert. PDF-Download verfügbar.| )
        ) TO reported-zcs03r_customers.
      ELSE.
        APPEND VALUE #(
          %key-Customerid = ls_invoice_group-customerid
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-warning
            text = |{ lv_invoices_saved } Rechnungen gespeichert, { lv_invoices_failed } konnten nicht erstellt werden.| )
        ) TO reported-zcs03r_customers.
      ENDIF.
    ENDLOOP.

    CLEAR lcl_cs03_invoice_buffer=>gt_requests.

    LOOP AT lcl_cs03_portal_pw_buffer=>gt_accounts INTO DATA(ls_portal_account).
      IF zcl_cs03_portal_auth=>persist_prepared_password( ls_portal_account ) = abap_true.
        APPEND VALUE #(
          %key-Customerid = ls_portal_account-customerid
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-success
            text = 'Portal-Passwort gespeichert.' ) ) TO reported-zcs03r_customers.
      ELSE.
        APPEND VALUE #(
          %key-Customerid = ls_portal_account-customerid
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-warning
            text = 'Portal-Passwort konnte nicht gespeichert werden.' ) ) TO reported-zcs03r_customers.
      ENDIF.
    ENDLOOP.

    CLEAR lcl_cs03_portal_pw_buffer=>gt_accounts.

  ENDMETHOD.





ENDCLASS.

