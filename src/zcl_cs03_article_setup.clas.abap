CLASS zcl_cs03_article_setup DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

ENDCLASS.

CLASS zcl_cs03_article_setup IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_articles TYPE STANDARD TABLE OF zcs03_article WITH EMPTY KEY.

    lt_articles = VALUE #(
      ( itemid = '4'   itemdescription = 'akku' )
      ( itemid = '68'  itemdescription = 'Flaschenhalter aus Aluminium' )
      ( itemid = '69'  itemdescription = 'Aktive Vorladeschaltung' )
      ( itemid = '70'  itemdescription = 'Watts Up (Wattmeter)' )
      ( itemid = '136' itemdescription = 'VarioLine 3-Stufenschalter' )
      ( itemid = '139' itemdescription = 'Schraubkranz 7-fach' )
      ( itemid = '140' itemdescription = 'Schraubkranz 8-fach' )
      ( itemid = '141' itemdescription = 'Schraubkranz 9-fach' )
    ).

    INSERT zcs03_article FROM TABLE @lt_articles
      ACCEPTING DUPLICATE KEYS.
    DATA(lv_inserted) = sy-dbcnt.
    COMMIT WORK.
    out->write( |Neue Artikel: { lv_inserted }| ).

    SELECT FROM zcs03_article
      FIELDS itemid, itemdescription
      ORDER BY itemid
      INTO TABLE @DATA(lt_actual).
    out->write( lt_actual ).
  ENDMETHOD.
ENDCLASS.

