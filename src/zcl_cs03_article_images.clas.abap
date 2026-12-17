CLASS zcl_cs03_article_images DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_article_images IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    TYPES tt_ids TYPE STANDARD TABLE OF zcs03_article-itemid WITH EMPTY KEY.
    DATA(lt_ids) = VALUE tt_ids(
      ( '4' ) ( '68' ) ( '69' ) ( '70' ) ( '136' ) ( '139' ) ( '140' ) ( '141' )
    ).

    TRY.
        LOOP AT lt_ids INTO DATA(lv_id).
          DATA(lv_url) = |https://jolly-monsoon-j2rf.here.now/{ CONV string( lv_id ) }.jpg|.

          UPDATE zcs03_article
            SET image_url = @lv_url
            WHERE itemid = @lv_id.

          IF sy-subrc <> 0.
            ROLLBACK WORK.
            out->write( |Artikel { lv_id } fehlt. Setup zuerst ausführen.| ).
            RETURN.
          ENDIF.
        ENDLOOP.

        COMMIT WORK.
        out->write( 'Alle acht Artikelbild-URLs wurden gespeichert.' ).

        SELECT FROM zcs03_article
          FIELDS itemid, image_url
          ORDER BY itemid
          INTO TABLE @DATA(lt_images).
        out->write( lt_images ).
      CATCH cx_sy_open_sql_db INTO DATA(lx_error).
        ROLLBACK WORK.
        out->write( lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.

