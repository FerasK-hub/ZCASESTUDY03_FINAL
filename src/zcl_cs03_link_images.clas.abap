CLASS zcl_cs03_link_images DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_mapping,
             itemid     TYPE zcs03_article-itemid,
             file_name  TYPE string,
             image_uuid TYPE sysuuid_x16,
           END OF ty_mapping.
    TYPES tt_mapping TYPE HASHED TABLE OF ty_mapping WITH UNIQUE KEY itemid.
    METHODS get_mapping RETURNING VALUE(mapping) TYPE tt_mapping.
ENDCLASS.

CLASS zcl_cs03_link_images IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " Preview first. Set abap_true after checking the 49 exact matches.
    CONSTANTS c_apply TYPE abap_bool VALUE abap_true.
    DATA initial_uuid TYPE sysuuid_x16.
    DATA matched TYPE i.
    DATA saved TYPE i.
    DATA unmatched TYPE i.
    DATA already_linked TYPE i.
    DATA missing_image TYPE i.
    DATA(mapping) = get_mapping( ).

    TRY.
        SELECT FROM zcs03_article
          FIELDS itemid, itemdescription, image_url, image_uuid
          INTO TABLE @DATA(articles).
        SELECT FROM zcs03_art_img
          FIELDS image_uuid, file_name
          INTO TABLE @DATA(stored_images).

        LOOP AT articles INTO DATA(article).
          IF article-image_uuid IS NOT INITIAL.
            already_linked += 1.
            CONTINUE.
          ENDIF.

          " Exact item ID from original artikelexport.csv
          READ TABLE mapping INTO DATA(entry)
            WITH TABLE KEY itemid = article-itemid.
          IF sy-subrc <> 0.
            unmatched += 1.
            out->write( |Kein Originalbild: { article-itemid } - { article-itemdescription }| ).
            CONTINUE.
          ENDIF.

          IF NOT line_exists( stored_images[ image_uuid = entry-image_uuid ] ).
            missing_image += 1.
            out->write( |Bild fehlt in ZCS03_ART_IMG: { entry-file_name }| ).
            CONTINUE.
          ENDIF.

          matched += 1.
          out->write( |Treffer: { article-itemid } -> { entry-file_name }| ).

          IF c_apply = abap_true.
            UPDATE zcs03_article
              SET image_uuid = @entry-image_uuid
              WHERE itemid = @article-itemid
                AND image_uuid = @initial_uuid
                AND image_url = @article-image_url.
            IF sy-subrc <> 0 OR sy-dbcnt <> 1.
              ROLLBACK WORK.
              out->write( |Abbruch: Artikel wurde nicht gespeichert: { article-itemid }| ).
              RETURN.
            ENDIF.
            saved += 1.
          ENDIF.
        ENDLOOP.

        IF c_apply = abap_true.
          COMMIT WORK.
        ELSE.
          out->write( 'Vorschau: Keine Datenbankaenderungen.' ).
        ENDIF.
        out->write( |Artikel gesamt: { lines( articles ) }| ).
        out->write( |Bereits verknuepft: { already_linked }| ).
        out->write( |Exakte neue Treffer: { matched }| ).
        out->write( |Neu gespeichert: { saved }| ).
        out->write( |Ohne Originalbild: { unmatched }| ).
        out->write( |Bild-UUID nicht gefunden: { missing_image }| ).
      CATCH cx_sy_open_sql_db INTO DATA(error).
        ROLLBACK WORK.
        out->write( error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD get_mapping.
    mapping = VALUE #(
      ( itemid = '68'
        file_name = `flaschenhalter.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `+sdL9aaqXHS5O9a9fpnYzw==` ) ) )
      ( itemid = '69'
        file_name = `aktive_vorladeschaltung.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `3D8Ns7XZWXyeW8aCsag5aw==` ) ) )
      ( itemid = '70'
        file_name = `wattsup.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `k2QOo6A0VnO1Vkbx92sQoA==` ) ) )
      ( itemid = '136'
        file_name = `st2_136_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `WlJmnwwMXfuyslOyi+EXUw==` ) ) )
      ( itemid = '139'
        file_name = `schraubkranz_7fach.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `dwXyJZZfWja1J0PwQEiKUQ==` ) ) )
      ( itemid = '140'
        file_name = `schraubkranz_8fach.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `ioItUJCNVNO+dbvzjuSXfA==` ) ) )
      ( itemid = '141'
        file_name = `schraubkranz_9fach.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `fhyXroW7WZaDsrfjismdpA==` ) ) )
      ( itemid = '67'
        file_name = `cager1.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `0h9LIAmBW5WSJYXU1N31VA==` ) ) )
      ( itemid = '72'
        file_name = `unterspannungsschutz.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `5ciAIpTjXhKrNaSGkhlLLQ==` ) ) )
      ( itemid = '73'
        file_name = `halter_orange.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `k142DTYMUKKClI4mutCoHw==` ) ) )
      ( itemid = '74'
        file_name = `kunststofhalter_headway.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `215KDeEPVa6GG/83rGZMew==` ) ) )
      ( itemid = '75'
        file_name = `verbinder_2-fach_75_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `8xhiden4XieecavjXmYcHQ==` ) ) )
      ( itemid = '76'
        file_name = `verbinder_2-fach.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `8xhiden4XieecavjXmYcHQ==` ) ) )
      ( itemid = '77'
        file_name = `verbinder_4_fach.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `4ZFJyjbTUFSpr+DHaDll7Q==` ) ) )
      ( itemid = '78'
        file_name = `verbinder_4_fach_78_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `4ZFJyjbTUFSpr+DHaDll7Q==` ) ) )
      ( itemid = '79'
        file_name = `hiluminband_auf_rolle.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `cwUYc9BsXoqFyc3+1zbaVw==` ) ) )
      ( itemid = '80'
        file_name = `hiluminband_80_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `grwO2JlAVReny2lwFVi+Lw==` ) ) )
      ( itemid = '81'
        file_name = `hiluminband.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `grwO2JlAVReny2lwFVi+Lw==` ) ) )
      ( itemid = '83'
        file_name = `silikonlitze_rot.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `F1J53gIGXqK6y/3KvkBw+A==` ) ) )
      ( itemid = '84'
        file_name = `silikonlitze_schwarz.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `HLRbcO0DVXSepC5kE+YW7A==` ) ) )
      ( itemid = '85'
        file_name = `silikonlitze_rot_85_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `F1J53gIGXqK6y/3KvkBw+A==` ) ) )
      ( itemid = '86'
        file_name = `silikonlitze_schwarz_86_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `HLRbcO0DVXSepC5kE+YW7A==` ) ) )
      ( itemid = '87'
        file_name = `silikonlitze_rot_87_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `F1J53gIGXqK6y/3KvkBw+A==` ) ) )
      ( itemid = '88'
        file_name = `silikonlitze_schwarz_88_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `HLRbcO0DVXSepC5kE+YW7A==` ) ) )
      ( itemid = '89'
        file_name = `silikonlitze_rot_89_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `F1J53gIGXqK6y/3KvkBw+A==` ) ) )
      ( itemid = '90'
        file_name = `silikonlitze_schwarz_90_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `HLRbcO0DVXSepC5kE+YW7A==` ) ) )
      ( itemid = '91'
        file_name = `silikonlitze_rot_91_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `F1J53gIGXqK6y/3KvkBw+A==` ) ) )
      ( itemid = '92'
        file_name = `silikonlitze_schwarz_92_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `HLRbcO0DVXSepC5kE+YW7A==` ) ) )
      ( itemid = '93'
        file_name = `silikonlitze_rot_91_0_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `F1J53gIGXqK6y/3KvkBw+A==` ) ) )
      ( itemid = '94'
        file_name = `silikonlitze_schwarz_92_0_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `HLRbcO0DVXSepC5kE+YW7A==` ) ) )
      ( itemid = '95'
        file_name = `silikonlitze_dick_rot_95_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `KtmNIrxUX0u5SJSd5D+2iw==` ) ) )
      ( itemid = '96'
        file_name = `silikonlitze_dick_schwarz_96_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `etQHB/s0WTqzoVYZpIAR6w==` ) ) )
      ( itemid = '97'
        file_name = `silikonlitze_dick_rot_97_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `KtmNIrxUX0u5SJSd5D+2iw==` ) ) )
      ( itemid = '98'
        file_name = `silikonlitze_dick_schwarz_98_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `etQHB/s0WTqzoVYZpIAR6w==` ) ) )
      ( itemid = '99'
        file_name = `balancer_kabel.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `6EY/tz8UU/mv6CmE2yLn3Q==` ) ) )
      ( itemid = '100'
        file_name = `balancer_kabel_100_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `6EY/tz8UU/mv6CmE2yLn3Q==` ) ) )
      ( itemid = '101'
        file_name = `balancer_kabel_101_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `6EY/tz8UU/mv6CmE2yLn3Q==` ) ) )
      ( itemid = '102'
        file_name = `balancer_kabel_102_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `6EY/tz8UU/mv6CmE2yLn3Q==` ) ) )
      ( itemid = '103'
        file_name = `balancer_kabel_103_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `6EY/tz8UU/mv6CmE2yLn3Q==` ) ) )
      ( itemid = '104'
        file_name = `balancer_kabel_104_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `6EY/tz8UU/mv6CmE2yLn3Q==` ) ) )
      ( itemid = '105'
        file_name = `balancer_kabel_105_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `6EY/tz8UU/mv6CmE2yLn3Q==` ) ) )
      ( itemid = '106'
        file_name = `balancer_kabel_106_0.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `6EY/tz8UU/mv6CmE2yLn3Q==` ) ) )
      ( itemid = '115'
        file_name = `crimpzange_fuer_anderson_powerpoles_15a_30a_und_45a.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `uZ6KmGH2VjG12wlxNeouAA==` ) ) )
      ( itemid = '116'
        file_name = `crimpzange_fuer_anderson_powerpoles_50a_und_75a.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `rmAsnU5XXUeqsv6N8Eh/yQ==` ) ) )
      ( itemid = '117'
        file_name = `metallpin_und_kontakt_einschieber_entferner.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `FpbJFfqCWxCYYDhY+te5EA==` ) ) )
      ( itemid = '118'
        file_name = `umbausatz_acs.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `oHbqxxgxWwmqsBimw7eUHg==` ) ) )
      ( itemid = '126'
        file_name = `varioline_14a.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `rX9ld72TWqeN1hpixMeqXQ==` ) ) )
      ( itemid = '134'
        file_name = `st1.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `hRqqZ0dtVreDSLs99e7mOA==` ) ) )
      ( itemid = '135'
        file_name = `thrt.jpg`
        image_uuid = CONV sysuuid_x16( cl_web_http_utility=>decode_x_base64(
          encoded = `WwYcRWGmWUa/hx82QVbUAg==` ) ) )
    ).
  ENDMETHOD.
ENDCLASS.

