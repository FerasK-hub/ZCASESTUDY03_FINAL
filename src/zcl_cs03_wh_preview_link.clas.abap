CLASS zcl_cs03_wh_preview_link DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
ENDCLASS.

CLASS zcl_cs03_wh_preview_link IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    INSERT `FACTORYWAREHOUSE` INTO TABLE et_requested_orig_elements.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES: BEGIN OF ty_link,
             factorywarehouse TYPE zcs03_warehouse-factory_warehouse,
             warehouselinktext TYPE c LENGTH 30,
             warehousepreviewurl TYPE c LENGTH 1024,
           END OF ty_link.
    DATA lt_links TYPE STANDARD TABLE OF ty_link WITH EMPTY KEY.
    DATA(lv_url) =
      `https://7cb06a6b-1093-4d2c-8f9a-971908223a64.abap-web.eu10.hana.ondemand.com/s` &&
      `ap/bc/adt/businessservices/odatav4/feap/C%C2%87u%C2%84C%C2%83%C2%84%C2%89C%C2%` &&
      `83xu%C2%88uHC%C2%87u%C2%84C%C2%8E%C2%89%7Ds%C2%8Ew%C2%87DG%C2%86s%C2%8B%7Cs%C2` &&
      `%81u%C2%87%C2%88y%C2%86s%C2%83HC%C2%87%C2%86%C2%8AxC%C2%87u%C2%84C%C2%8E%C2%89` &&
      `%7Ds%C2%8Ew%C2%87DG%C2%86s%C2%8B%7Cs%C2%81u%C2%87%C2%88y%C2%86s%C2%83HCDDDEC77` &&
      `ku%C2%86y%7C%C2%83%C2%89%C2%87y77sg%C2%88%C2%83w%7F77g%C2%88%C2%83w%7F77ni%5Ds` &&
      `nWgDGfsk%5CsaUghYfscH77DDDE77ni%5DsnWgDGfsk%5CsaUghYfscH/flp.html?sap-ui-xx-vi` &&
      `ewCache=false&sap-ui-language=DE&sap-client=100#app-preview&/`.

    lt_links = CORRESPONDING #( it_original_data ).
    LOOP AT lt_links ASSIGNING FIELD-SYMBOL(<link>).
      <link>-warehouselinktext = 'Lagerübersicht öffnen'.
      <link>-warehousepreviewurl = lv_url.
      IF <link>-factorywarehouse = 'HB01' OR <link>-factorywarehouse = 'HH01'.
        <link>-warehouselinktext = |Lager { <link>-factorywarehouse } öffnen|.
        <link>-warehousepreviewurl = lv_url &&
          |Warehouse(FactoryWarehouse='{ <link>-factorywarehouse }',IsActiveEntity=true)|.
      ENDIF.
    ENDLOOP.
    ct_calculated_data = CORRESPONDING #( lt_links ).
  ENDMETHOD.
ENDCLASS.

