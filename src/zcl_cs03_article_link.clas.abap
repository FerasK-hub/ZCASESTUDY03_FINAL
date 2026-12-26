CLASS zcl_cs03_article_link DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
ENDCLASS.

CLASS zcl_cs03_article_link IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    IF iv_entity = 'ZC_CS03R_ORDERITEMS'.
      INSERT `ITEMID` INTO TABLE et_requested_orig_elements.
    ELSE.
      INSERT `FACTORYWAREHOUSE` INTO TABLE et_requested_orig_elements.
    ENDIF.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES: BEGIN OF ty_link,
             articleadmintext TYPE c LENGTH 30,
             articleadminurl  TYPE c LENGTH 1024,
           END OF ty_link.
    DATA lt_links TYPE STANDARD TABLE OF ty_link WITH EMPTY KEY.

    DATA(lv_url) =
      `https://7cb06a6b-1093-4d2c-8f9a-971908223a64.abap-web.eu10.hana.ondemand.com/sap/bc/adt/` &&
      `businessservices/odatav4/feap/C%C2%87u%C2%84C%C2%83%C2%84%C2%89C%C2%83xu%C2%88uHC%C2%87u` &&
      `%C2%84C%C2%8E%C2%89%7Ds%C2%8Ew%C2%87DG%C2%86s%C2%8B%7Cs%C2%81u%C2%87%C2%88y%C2%86s%C2%83` &&
      `HC%C2%87%C2%86%C2%8AxC%C2%87u%C2%84C%C2%8E%C2%89%7Ds%C2%8Ew%C2%87DG%C2%86s%C2%8B%7Cs%C2%` &&
      `81u%C2%87%C2%88y%C2%86s%C2%83HCDDDEC77U%C2%86%C2%88%7Dw%C2%80y%C2%8777s%5D%C2%81u%7By%C2` &&
      `%8777U%C2%86%C2%88%7Dw%C2%80y%5D%C2%81u%7Byi%C2%84%C2%80%C2%83ux%C2%8777ni%5DsnWgDGfsk%5` &&
      `CsaUghYfscH77DDDE77ni%5DsnWgDGfsk%5CsaUghYfscH/flp.html?sap-ui-xx-viewCache=false&sap-ui` &&
      `-language=DE&sap-client=100#app-preview&/`.

    LOOP AT it_original_data ASSIGNING FIELD-SYMBOL(<source>).
      APPEND INITIAL LINE TO lt_links ASSIGNING FIELD-SYMBOL(<link>).

      ASSIGN COMPONENT 'ITEMID' OF STRUCTURE <source> TO FIELD-SYMBOL(<itemid>).
      IF sy-subrc = 0.
        IF <itemid> IS INITIAL.
          CONTINUE.
        ENDIF.

        DATA(lv_itemid) = CONV string( <itemid> ).
        REPLACE ALL OCCURRENCES OF `'` IN lv_itemid WITH `''`.
        DATA(lv_url_itemid) = escape(
          val    = lv_itemid
          format = cl_abap_format=>e_url_full ).

        <link>-articleadminurl = lv_url &&
          |Articles(Itemid='{ lv_url_itemid }',IsActiveEntity=true)|.
      ELSE.
        <link>-articleadminurl = lv_url.
      ENDIF.
      <link>-articleadmintext = 'Artikelverwaltung öffnen'.
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_links ).
  ENDMETHOD.
ENDCLASS.

