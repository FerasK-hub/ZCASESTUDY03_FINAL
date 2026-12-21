CLASS zcl_cs03_img_import_helper DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES tt_images TYPE STANDARD TABLE OF zcs03_art_img WITH EMPTY KEY.
    TYPES tt_chunks TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    CLASS-METHODS create_image
      IMPORTING
        uuid_b64      TYPE string
        file_name     TYPE string
        mime_type     TYPE string
        chunks        TYPE tt_chunks
        expected_size TYPE i
      EXPORTING
        image         TYPE zcs03_art_img
        valid         TYPE abap_bool.
    CLASS-METHODS save_images
      IMPORTING images TYPE tt_images
                out    TYPE REF TO if_oo_adt_classrun_out.
ENDCLASS.

CLASS zcl_cs03_img_import_helper IMPLEMENTATION.
  METHOD create_image.
    CLEAR: image, valid.
    DATA(uuid_bytes) = cl_web_http_utility=>decode_x_base64(
      encoded = uuid_b64 ).
    DATA(content) = cl_web_http_utility=>decode_x_base64(
      encoded = concat_lines_of( table = chunks sep = `` ) ).

    IF xstrlen( uuid_bytes ) <> 16 OR
       xstrlen( content ) <> expected_size OR expected_size <= 0.
      RETURN.
    ENDIF.

    image-image_uuid = uuid_bytes.
    image-file_name  = file_name.
    image-mime_type  = mime_type.
    image-image_data = content.
    valid = abap_true.
  ENDMETHOD.

  METHOD save_images.
    DATA pending TYPE tt_images.
    TRY.
        SELECT FROM zcs03_art_img
          FIELDS image_uuid, image_data
          INTO TABLE @DATA(existing_images).

        LOOP AT images INTO DATA(image).
          READ TABLE existing_images INTO DATA(existing)
            WITH KEY image_uuid = image-image_uuid.

          IF sy-subrc = 0.
            IF existing-image_data <> image-image_data.
              out->write( |Konflikt bei UUID von { image-file_name }.| ).
              RETURN.
            ENDIF.
            CONTINUE.
          ENDIF.

          APPEND image TO pending.
        ENDLOOP.

        IF pending IS NOT INITIAL.
          INSERT zcs03_art_img FROM TABLE @pending.
          IF sy-subrc <> 0 OR sy-dbcnt <> lines( pending ).
            ROLLBACK WORK.
            out->write( 'Abbruch: INSERT war nicht vollstaendig.' ).
            RETURN.
          ENDIF.
          COMMIT WORK.
        ENDIF.

        out->write( |Bilder in diesem Paket: { lines( images ) }| ).
        out->write( |Neu gespeichert: { lines( pending ) }| ).
        out->write( |Bereits vorhanden: { lines( images ) - lines( pending ) }| ).
      CATCH cx_sy_open_sql_db INTO DATA(error).
        ROLLBACK WORK.
        out->write( error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.

