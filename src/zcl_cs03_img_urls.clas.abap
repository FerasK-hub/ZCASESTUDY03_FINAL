CLASS zcl_cs03_img_urls DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CONSTANTS c_service_root TYPE string VALUE
      '/sap/opu/odata4/sap/zui_cs03r_customers_o4/srvd/sap/zui_cs03r_customers_o4/0001/'.
ENDCLASS.

CLASS zcl_cs03_img_urls IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    SELECT FROM zcs03_article AS article
      INNER JOIN zcs03_art_img AS image
        ON article~image_uuid = image~image_uuid
      FIELDS article~itemid, article~image_uuid, article~image_url
      INTO TABLE @DATA(lt_articles).

    DATA lv_updated TYPE i.
    DATA lv_url TYPE zcs03_article-image_url.

    LOOP AT lt_articles INTO DATA(ls_article).
      TRY.
          cl_system_uuid=>convert_uuid_x16_static(
            EXPORTING uuid = ls_article-image_uuid
            IMPORTING uuid_c36 = DATA(lv_guid) ).
        CATCH cx_uuid_error.
          out->write( |Ungueltige Bild-UUID fuer Artikel { ls_article-itemid }| ).
          CONTINUE.
      ENDTRY.

      lv_url = |{ c_service_root }ZCS03I_ART_IMG(ImageUuid={ to_lower( lv_guid ) })/ImageData|.
      IF ls_article-image_url = lv_url.
        CONTINUE.
      ENDIF.

      UPDATE zcs03_article
        SET image_url = @lv_url
        WHERE itemid = @ls_article-itemid
          AND image_uuid = @ls_article-image_uuid
          AND image_url = @ls_article-image_url.
      lv_updated = lv_updated + sy-dbcnt.
    ENDLOOP.

    COMMIT WORK.
    out->write( |Verknuepfte Artikel: { lines( lt_articles ) }| ).
    out->write( |Bild-URLs aktualisiert: { lv_updated }| ).
  ENDMETHOD.
ENDCLASS.

