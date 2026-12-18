CLASS zcl_cs03_article_setup DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_article_setup IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_articles TYPE STANDARD TABLE OF zcs03_article WITH EMPTY KEY.

    lt_articles = VALUE #(
      ( itemid = '67' itemdescription = 'Wasserdichte Controllerbox'
        image_url = 'https://jolly-monsoon-j2rf.here.now/box.jpg' )
      ( itemid = '72' itemdescription = 'Unterspannschutz 12–48V 40A'
        image_url = 'https://jolly-monsoon-j2rf.here.now/schutz.jpg' )
      ( itemid = '73' itemdescription = 'Zellhalter 38120/38140'
        image_url = 'https://jolly-monsoon-j2rf.here.now/zellhalter.jpg' )
      ( itemid = '74' itemdescription = 'Zellhalter 40160'
        image_url = 'https://jolly-monsoon-j2rf.here.now/zellhalter.jpg' )
      ( itemid = '75' itemdescription = 'Metallverbinder 2x 38120/38140'
        image_url = 'https://jolly-monsoon-j2rf.here.now/verbinder-2.jpg' )
      ( itemid = '76' itemdescription = 'Metallverbinder 2x 40160'
        image_url = 'https://jolly-monsoon-j2rf.here.now/verbinder-2.jpg' )
      ( itemid = '77' itemdescription = 'Metallverbinder 4x 38120/38140'
        image_url = 'https://jolly-monsoon-j2rf.here.now/verbinder-4.jpg' )
      ( itemid = '78' itemdescription = 'Metallverbinder 4x 40160'
        image_url = 'https://jolly-monsoon-j2rf.here.now/verbinder-4.jpg' )
      ( itemid = '79' itemdescription = 'Nickelband 10 x 0,15 mm, 1 m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/nickelband.jpg' )
      ( itemid = '80' itemdescription = 'Nickelband 50 Stk à 26 mm'
        image_url = 'https://jolly-monsoon-j2rf.here.now/nickelstreifen.jpg' )
      ( itemid = '81' itemdescription = 'Nickelband 50 Stk à 39 mm'
        image_url = 'https://jolly-monsoon-j2rf.here.now/nickelstreifen.jpg' )
      ( itemid = '83' itemdescription = 'Silikonkabel 1,5mm² rot 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-rot.jpg' )
      ( itemid = '84' itemdescription = 'Silikonkabel 1,5mm² schwarz 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-schwarz.jpg' )
      ( itemid = '85' itemdescription = 'Silikonkabel 2,5mm² rot 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-rot.jpg' )
      ( itemid = '86' itemdescription = 'Silikonkabel 2,5mm² schwarz 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-schwarz.jpg' )
      ( itemid = '87' itemdescription = 'Silikonkabel 4mm² rot 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-rot.jpg' )
      ( itemid = '88' itemdescription = 'Silikonkabel 4mm² schwarz 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-schwarz.jpg' )
      ( itemid = '89' itemdescription = 'Silikonkabel 6mm² rot 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-rot.jpg' )
      ( itemid = '90' itemdescription = 'Silikonkabel 6mm² schwarz 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-schwarz.jpg' )
      ( itemid = '91' itemdescription = 'Silikonkabel 8mm² rot 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-rot.jpg' )
      ( itemid = '92' itemdescription = 'Silikonkabel 8mm² schwarz 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-schwarz.jpg' )
      ( itemid = '93' itemdescription = 'Silikonkabel 10mm² rot 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-rot.jpg' )
      ( itemid = '94' itemdescription = 'Silikonkabel 10mm² schwarz 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/silikon-schwarz.jpg' )
      ( itemid = '95' itemdescription = 'PVC-Kabel 20mm² rot 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/pvc-rot.jpg' )
      ( itemid = '96' itemdescription = 'PVC-Kabel 20mm² schwarz 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/pvc-schwarz.jpg' )
      ( itemid = '97' itemdescription = 'PVC-Kabel 30mm² rot 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/pvc-rot.jpg' )
      ( itemid = '98' itemdescription = 'PVC-Kabel 30mm² schwarz 1m'
        image_url = 'https://jolly-monsoon-j2rf.here.now/pvc-schwarz.jpg' )
      ( itemid = '99' itemdescription = 'XHR-Balancerkabel 3-polig'
        image_url = 'https://jolly-monsoon-j2rf.here.now/xhr.jpg' )
      ( itemid = '100' itemdescription = 'XHR-Balancerkabel 4-polig'
        image_url = 'https://jolly-monsoon-j2rf.here.now/xhr.jpg' )
      ( itemid = '101' itemdescription = 'XHR-Balancerkabel 5-polig'
        image_url = 'https://jolly-monsoon-j2rf.here.now/xhr.jpg' )
      ( itemid = '102' itemdescription = 'XHR-Balancerkabel 6-polig'
        image_url = 'https://jolly-monsoon-j2rf.here.now/xhr.jpg' )
      ( itemid = '103' itemdescription = 'XHR-Balancerkabel 7-polig'
        image_url = 'https://jolly-monsoon-j2rf.here.now/xhr.jpg' )
      ( itemid = '104' itemdescription = 'XHR-Balancerkabel 8-polig'
        image_url = 'https://jolly-monsoon-j2rf.here.now/xhr.jpg' )
      ( itemid = '105' itemdescription = 'XHR-Balancerkabel 9-polig'
        image_url = 'https://jolly-monsoon-j2rf.here.now/xhr.jpg' )
      ( itemid = '106' itemdescription = 'XHR-Balancerkabel 10-polig'
        image_url = 'https://jolly-monsoon-j2rf.here.now/xhr.jpg' )
      ( itemid = '115' itemdescription = 'Crimpzange 15A/30A/45A'
        image_url = 'https://jolly-monsoon-j2rf.here.now/crimpzange.jpg' )
      ( itemid = '116' itemdescription = 'Crimpzange 50A/75A'
        image_url = 'https://jolly-monsoon-j2rf.here.now/crimpzange.jpg' )
      ( itemid = '117' itemdescription = 'Kontaktstift-Werkzeug'
        image_url = 'https://jolly-monsoon-j2rf.here.now/kontaktwerkzeug.jpg' )
      ( itemid = '118' itemdescription = 'VarioLine Umbausatz VR 20km/h'
        image_url = 'https://jolly-monsoon-j2rf.here.now/umbausatz.jpg' )
      ( itemid = '126' itemdescription = 'VarioLine Controller 14A Hall'
        image_url = 'https://jolly-monsoon-j2rf.here.now/controller.jpg' )
      ( itemid = '134' itemdescription = 'VarioLine Daumengas'
        image_url = 'https://jolly-monsoon-j2rf.here.now/daumengas.jpg' )
      ( itemid = '135' itemdescription = 'VarioLine Drehgasgriff'
        image_url = 'https://jolly-monsoon-j2rf.here.now/drehgas.jpg' )
    ).

    TRY.
        INSERT zcs03_article FROM TABLE @lt_articles
          ACCEPTING DUPLICATE KEYS.
        DATA(lv_inserted) = sy-dbcnt.
        COMMIT WORK.
        out->write( |Neue Artikel: { lv_inserted }| ).

        SELECT FROM zcs03_article
          FIELDS itemid, itemdescription, image_url
          ORDER BY itemid
          INTO TABLE @DATA(lt_actual).
        out->write( |Artikel insgesamt: { lines( lt_actual ) }| ).
        out->write( lt_actual ).
      CATCH cx_sy_open_sql_db INTO DATA(lx_error).
        ROLLBACK WORK.
        out->write( lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.

