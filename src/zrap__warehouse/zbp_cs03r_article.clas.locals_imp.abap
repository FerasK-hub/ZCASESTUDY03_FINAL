CLASS lhc_articledocument DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS validateDocumentPdf FOR VALIDATE ON SAVE
      keys FOR ArticleDocument~validateDocumentPdf.

ENDCLASS.

CLASS lhc_articledocument IMPLEMENTATION.


   METHOD validateDocumentPdf.
    CONSTANTS lc_pdf_header TYPE x LENGTH 5 VALUE '255044462D'.
    CONSTANTS lc_max_pdf_bytes TYPE i VALUE 10485760.

    READ ENTITIES OF zcs03r_article IN LOCAL MODE
      ENTITY ArticleDocument
        FIELDS ( Itemid DocumentData MimeType FileName )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_documents).

    LOOP AT lt_documents INTO DATA(ls_document).
      DATA ls_message LIKE LINE OF reported-ArticleDocument.
      CLEAR ls_message.
      ls_message-%tky = ls_document-%tky.
      ls_message-%path-Article-Itemid = ls_document-Itemid.
      ls_message-%path-Article-%is_draft = ls_document-%is_draft.
      ls_message-%state_area = 'PDF_CHECK'.
      APPEND ls_message TO reported-ArticleDocument.

      DATA(lv_size) = xstrlen( ls_document-DocumentData ).
      DATA lv_error TYPE string.
      CLEAR lv_error.

      IF lv_size = 0 OR ls_document-FileName IS INITIAL.
        lv_error = 'Bitte eine PDF-Datei hochladen.'.
      ELSEIF to_lower( ls_document-MimeType ) <> 'application/pdf'.
        lv_error = 'Es sind ausschließlich PDF-Dateien erlaubt.'.
      ELSEIF lv_size > lc_max_pdf_bytes.
        lv_error = 'Die PDF-Datei darf höchstens 10 MiB groß sein.'.
      ELSEIF lv_size < 5.
        lv_error = 'Die Datei enthält keinen gültigen PDF-Header.'.
      ELSEIF ls_document-DocumentData(5) <> lc_pdf_header.
        lv_error = 'Die Datei enthält keinen gültigen PDF-Header.'.
      ENDIF.

      IF lv_error IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_document-%tky )
          TO failed-ArticleDocument.

        ls_message-%element-DocumentData = if_abap_behv=>mk-on.
        ls_message-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = lv_error ).
        APPEND ls_message TO reported-ArticleDocument.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


ENDCLASS.


" Neue lokale Klasse im bestehenden Behavior Pool:
CLASS lhc_PriceScale DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS validatePriceScale FOR VALIDATE ON SAVE
      IMPORTING keys FOR PriceScale~validatePriceScale.
ENDCLASS.

CLASS lhc_PriceScale IMPLEMENTATION.

  METHOD validatePriceScale.
    READ ENTITIES OF zcs03r_article IN LOCAL MODE
      ENTITY PriceScale
        FIELDS ( Itemid Currency MinQuantity UnitPrice )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_scales).

    SELECT FROM zcs03vh_currency
      FIELDS Currency
      INTO TABLE @DATA(lt_currencies).

    LOOP AT lt_scales INTO DATA(ls_scale).
      DATA ls_message LIKE LINE OF reported-PriceScale.
      CLEAR ls_message.
      ls_message-%tky = ls_scale-%tky.
      ls_message-%path-Article-Itemid = ls_scale-Itemid.
      ls_message-%path-Article-%is_draft = ls_scale-%is_draft.
      ls_message-%state_area = 'PRICE_SCALE'.
      APPEND ls_message TO reported-PriceScale.

      IF ls_scale-MinQuantity < 1.
        ls_message-%element-MinQuantity = if_abap_behv=>mk-on.
        ls_message-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text = 'Die Mindestmenge muss mindestens 1 ST betragen.' ).
      ELSEIF ls_scale-UnitPrice <= 0.
        ls_message-%element-UnitPrice = if_abap_behv=>mk-on.
        ls_message-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text = 'Der Einzelpreis muss größer als null sein.' ).
      ELSEIF NOT line_exists( lt_currencies[ Currency = ls_scale-Currency ] ).
        ls_message-%element-Currency = if_abap_behv=>mk-on.
        ls_message-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text = 'Bitte eine Währung aus der Wertehilfe auswählen.' ).
      ELSE.
        CONTINUE.
      ENDIF.

      APPEND VALUE #( %tky = ls_scale-%tky ) TO failed-PriceScale.
      APPEND ls_message TO reported-PriceScale.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.



CLASS lhc_Article DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS BuildImageUrl FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Article~BuildImageUrl.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Article RESULT result.
    METHODS AssignWarehouse FOR MODIFY
      IMPORTING keys FOR ACTION Article~AssignWarehouse RESULT result.
    METHODS GetDefaultsForPriceScales FOR READ
       keys FOR FUNCTION Article~GetDefaultsForPriceScales RESULT result.
ENDCLASS.

CLASS lhc_Article IMPLEMENTATION.
  METHOD BuildImageUrl.
    CONSTANTS c_service_root TYPE string VALUE
      '/sap/opu/odata4/sap/zui_cs03r_customers_o4/srvd/sap/zui_cs03r_customers_o4/0001/'.

    READ ENTITIES OF zcs03r_article IN LOCAL MODE
      ENTITY Article FIELDS ( ImageUuid ImageUrl )
      WITH CORRESPONDING #( keys )
      RESULT DATA(articles).

    LOOP AT articles INTO DATA(article).
      " Der Stream im Kundenservice liest die aktiven Bilddaten.
      IF article-%is_draft = if_abap_behv=>mk-on OR article-ImageUuid IS INITIAL.
        CONTINUE.
      ENDIF.

      TRY.
          cl_system_uuid=>convert_uuid_x16_static(
            EXPORTING uuid = article-ImageUuid
            IMPORTING uuid_c36 = DATA(guid) ).
        CATCH cx_uuid_error.
          APPEND VALUE #( %tky = article-%tky
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = 'Die Bildkennung ist ungueltig.' ) ) TO reported-article.
          CONTINUE.
      ENDTRY.

      DATA(image_url) = |{ c_service_root }ZCS03I_ART_IMG(ImageUuid={ to_lower( guid ) })/ImageData|.
      IF article-ImageUrl = image_url.
        CONTINUE.
      ENDIF.

      MODIFY ENTITIES OF zcs03r_article IN LOCAL MODE
        ENTITY Article UPDATE FIELDS ( ImageUrl )
        WITH VALUE #( ( %tky = article-%tky ImageUrl = image_url ) )
        REPORTED DATA(url_reported).

      reported-article = CORRESPONDING #( BASE ( reported-article ) url_reported-article ).
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_features.
    result = VALUE #( FOR key IN keys
      ( %tky = key-%tky
        %features-%action-AssignWarehouse = COND #(
          WHEN key-%is_draft = if_abap_behv=>mk-on
          THEN if_abap_behv=>fc-o-disabled
          ELSE if_abap_behv=>fc-o-enabled ) ) ).
  ENDMETHOD.

  METHOD AssignWarehouse.
    LOOP AT keys INTO DATA(key).
      DATA(error_text) = CONV string( '' ).

      IF key-%is_draft = if_abap_behv=>mk-on.
        error_text = 'Bitte zuerst den Artikel speichern.'.
      ELSEIF key-%param-FactoryWarehouse IS INITIAL.
        error_text = 'Bitte ein Werkslager auswählen.'.
      ELSEIF key-%param-InitialQuantity < 0.
        error_text = 'Der Anfangsbestand darf nicht negativ sein.'.
      ELSE.
        READ ENTITIES OF zcs03r_wh_master
          ENTITY Warehouse FIELDS ( FactoryWarehouse )
          WITH VALUE #( ( FactoryWarehouse = key-%param-FactoryWarehouse
                          %is_draft = if_abap_behv=>mk-off ) )
          RESULT DATA(warehouses).

        IF warehouses IS INITIAL.
          error_text = 'Werkslager nicht gefunden.'.
        ELSE.
          READ ENTITIES OF zcs03r_wh_master
            ENTITY Stock FIELDS ( Matid )
            WITH VALUE #( ( Matid = key-Itemid
                            FactoryWarehouse = key-%param-FactoryWarehouse
                            %is_draft = if_abap_behv=>mk-off ) )
            RESULT DATA(existing_stock).

          IF existing_stock IS NOT INITIAL.
            error_text = 'Der Artikel ist diesem Lager bereits zugeordnet.'.
          ELSE.
            MODIFY ENTITIES OF zcs03r_wh_master
              ENTITY Warehouse CREATE BY \_Stock
              FIELDS ( Matid QuantWarehouse UnitMeas )
              WITH VALUE #( ( FactoryWarehouse = key-%param-FactoryWarehouse
                              %is_draft = if_abap_behv=>mk-off
                              %target = VALUE #(
                                ( %cid = |STOCK-{ key-Itemid }-{ key-%param-FactoryWarehouse }|
                                  %is_draft = if_abap_behv=>mk-off
                                  Matid = key-Itemid
                                  QuantWarehouse = key-%param-InitialQuantity
                                  UnitMeas = 'ST' ) ) ) )
              MAPPED DATA(stock_mapped)
              FAILED DATA(stock_failed)
              REPORTED DATA(stock_reported).

            IF stock_failed-warehouse IS NOT INITIAL OR stock_failed-stock IS NOT INITIAL
                OR stock_mapped-stock IS INITIAL.
              error_text = 'Lagerbestand konnte nicht angelegt werden.'.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.

      IF error_text IS NOT INITIAL.
        APPEND VALUE #( %tky = key-%tky ) TO failed-article.
        APPEND VALUE #( %tky = key-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = error_text ) ) TO reported-article.
        CONTINUE.
      ENDIF.

      READ ENTITIES OF zcs03r_article IN LOCAL MODE
        ENTITY Article ALL FIELDS
        WITH VALUE #( ( %tky = key-%tky ) )
        RESULT DATA(articles).

      LOOP AT articles INTO DATA(article).
        APPEND VALUE #( %tky = article-%tky %param = article ) TO result.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.



  METHOD GetDefaultsForPriceScales.
    result = VALUE #( FOR key IN keys
      ( %tky = key-%tky %param-Currency = 'EUR' ) ).
  ENDMETHOD.



ENDCLASS.

CLASS lhc_Image DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS SelectUploadedImage FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Image~SelectUploadedImage.
    METHODS SetProductImage FOR MODIFY
      IMPORTING keys FOR ACTION Image~SetProductImage RESULT result.
ENDCLASS.

CLASS lhc_Image IMPLEMENTATION.
  METHOD SelectUploadedImage.
    READ ENTITIES OF zcs03r_article IN LOCAL MODE
      ENTITY Image FIELDS ( ImageData )
      WITH CORRESPONDING #( keys )
      RESULT DATA(images).

    " Nur Uploads im Fiori-Entwurf automatisch zuordnen.
    " Bei der Aktivierung soll die zuvor gewählte Bild-UUID erhalten bleiben.
    DELETE images WHERE %is_draft = if_abap_behv=>mk-off OR ImageData IS INITIAL.
    IF images IS INITIAL.
      RETURN.
    ENDIF.

    MODIFY ENTITIES OF zcs03r_article IN LOCAL MODE
      ENTITY Image EXECUTE SetProductImage
      FROM VALUE #( FOR image IN images ( %tky = image-%tky ) )
      RESULT DATA(action_result)
      REPORTED DATA(action_reported).

    reported = CORRESPONDING #( DEEP action_reported ).
  ENDMETHOD.

  METHOD SetProductImage.

    READ ENTITIES OF zcs03r_article IN LOCAL MODE
      ENTITY Image ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(images)
      FAILED DATA(read_failed)
      REPORTED DATA(read_reported).

    failed-image = CORRESPONDING #( read_failed-image ).
    reported-image = CORRESPONDING #( read_reported-image ).

    LOOP AT images INTO DATA(image).
      IF image-ImageData IS INITIAL.
        APPEND VALUE #( %tky = image-%tky ) TO failed-image.
        APPEND VALUE #(
          %tky = image-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Bitte zuerst eine Bilddatei hochladen.' )
        ) TO reported-image.
        CONTINUE.
      ENDIF.

      " Die URL wird erst beim Aktivieren des Artikels aufgebaut.
      " Dadurch versucht Fiori nicht, den aktiven Stream zu früh zu laden.
      MODIFY ENTITIES OF zcs03r_article IN LOCAL MODE
        ENTITY Article UPDATE FIELDS ( ImageUuid ImageUrl )
        WITH VALUE #( ( Itemid = image-OwnerItemid
                        %is_draft = image-%is_draft
                        ImageUuid = image-ImageUuid
                        ImageUrl = space ) )
        FAILED DATA(update_failed)
        REPORTED DATA(update_reported).

      reported-article = CORRESPONDING #( BASE ( reported-article ) update_reported-article ).
      IF update_failed-article IS NOT INITIAL.
        APPEND VALUE #( %tky = image-%tky ) TO failed-image.
        APPEND VALUE #(
          %tky = image-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Das Produktbild konnte nicht zugeordnet werden.' )
        ) TO reported-image.
        CONTINUE.
      ENDIF.

      APPEND VALUE #( %tky = image-%tky %param = image ) TO result.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

