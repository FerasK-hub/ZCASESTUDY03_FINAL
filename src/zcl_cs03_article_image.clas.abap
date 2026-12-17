CLASS zcl_cs03_article_image DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
ENDCLASS.

CLASS zcl_cs03_article_image IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    IF iv_entity = 'ZC_CS03R_ORDERITEMS'
       AND line_exists( it_requested_calc_elements[ table_line = 'IMAGEURL' ] ).
     INSERT `ITEMID` INTO TABLE et_requested_orig_elements.
    ENDIF.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES:
      BEGIN OF ty_item,
        itemid   TYPE zcs03_article-itemid,
        imageurl TYPE zcs03_article-image_url,
      END OF ty_item.

    DATA lt_items TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.
    lt_items = CORRESPONDING #( it_original_data ).

    IF lt_items IS NOT INITIAL.
      DATA lr_itemids TYPE RANGE OF zcs03_article-itemid.
      lr_itemids = VALUE #( FOR ls_item IN lt_items
        WHERE ( itemid IS NOT INITIAL )
        ( sign = 'I' option = 'EQ' low = ls_item-itemid ) ).

      IF lr_itemids IS NOT INITIAL.
        SELECT FROM zcs03_article
          FIELDS itemid, image_url
          WHERE itemid IN @lr_itemids
          INTO TABLE @DATA(lt_images).

        LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<item>).
          CLEAR <item>-imageurl.
          READ TABLE lt_images INTO DATA(ls_image)
            WITH KEY itemid = <item>-itemid.
          IF sy-subrc = 0.
            <item>-imageurl = ls_image-image_url.
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDIF.

    ct_calculated_data = CORRESPONDING #( lt_items ).
  ENDMETHOD.
ENDCLASS.

