CLASS zcl_cs03_customer_links DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
ENDCLASS.

CLASS zcl_cs03_customer_links IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    INSERT `CUSTOMERID` INTO TABLE et_requested_orig_elements.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES: BEGIN OF ty_links,
             importlogtext   TYPE c LENGTH 30,
             importlogurl    TYPE c LENGTH 1024,
             customizingtext TYPE c LENGTH 30,
             customizingurl  TYPE c LENGTH 1024,
             warehousetext    TYPE c LENGTH 60,
             warehouseurl     TYPE c LENGTH 1024,
             statisticstext   TYPE c LENGTH 30,
             statisticsurl    TYPE c LENGTH 1024,
             portaltext       TYPE c LENGTH 30,
             portalurl        TYPE c LENGTH 1024,
             invoiceapptext   TYPE c LENGTH 30,
             invoiceappurl    TYPE c LENGTH 1024,
           END OF ty_links.
    DATA ls_links TYPE ty_links.
    DATA lt_links TYPE STANDARD TABLE OF ty_links WITH EMPTY KEY.
    DATA(lv_prefix) =
      `https://7cb06a6b-1093-4d2c-8f9a-971908223a64.abap-web.eu10.hana.ondemand.com` &&
      `/sap/bc/adt/businessservices/odatav4/feap/`.
    DATA(lv_suffix) = `/flp.html?sap-ui-xx-viewCache=false&sap-ui-language=DE&sap-client=100#app-preview&/`.
    ls_links-importlogtext = 'Importprotokoll öffnen'.
    ls_links-customizingtext = 'Customizing öffnen'.
    ls_links-importlogurl = lv_prefix &&
      `C%C2%87u%C2%84C%C2%83%C2%84%C2%89C%C2%83xu%C2%88uHC%C2%87u%C2%84C%C2%8E%C2%89%` &&
      `7Ds%C2%8Ew%C2%87DGs%7D%C2%81%C2%84%C2%83%C2%86%C2%88%C2%80%C2%83%7Bs%C2%83HC%C` &&
      `2%87%C2%86%C2%8AxC%C2%87u%C2%84C%C2%8E%C2%89%7Ds%C2%8Ew%C2%87DGs%7D%C2%81%C2%8` &&
      `4%C2%83%C2%86%C2%88%C2%80%C2%83%7Bs%C2%83HCDDDEC77nWsWgDGs%5Dadcfh%60c%5B77777` &&
      `7ni%5DsnWgDGs%5Dadcfh%60c%5BscH77DDDE77ni%5DsnWgDGs%5Dadcfh%60c%5BscH` &&
      lv_suffix.
    ls_links-customizingurl = lv_prefix &&
      `C%C2%87u%C2%84C%C2%83%C2%84%C2%89C%C2%83xu%C2%88uHC%C2%87u%C2%84C%C2%8E%C2%89%` &&
      `7Ds%C2%8Ew%C2%87DGsw%C2%89%C2%87%C2%88%C2%83%C2%81%7D%C2%8Es%C2%83HC%C2%87%C2%` &&
      `86%C2%8AxC%C2%87u%C2%84C%C2%8E%C2%89%7Ds%C2%8Ew%C2%87DGsw%C2%89%C2%87%C2%88%C2` &&
      `%83%C2%81%7D%C2%8Es%C2%83HCDDDEC77nWsWgDGsWighca%5Dn777777ni%5DsnWgDGsWighca%5` &&
      `DnscH77DDDE77ni%5DsnWgDGsWighca%5DnscH` &&
      lv_suffix.

    ls_links-warehousetext = 'Lager- & Artikelverwaltung öffnen'.
    ls_links-warehouseurl =
      `https://7cb06a6b-1093-4d2c-8f9a-971908223a64.abap-web.eu10.hana.ondemand.com` &&
      `/sap/bc/adt/businessservices/odatav4/feap/C%C2%87u%C2%84C%C2%83%C2%84%C2%89C` &&
      `%C2%83xu%C2%88uHC%C2%87u%C2%84C%C2%8E%C2%89%7Ds%C2%8Ew%C2%87DG%C2%86s%C2%8B%` &&
      `7Cs%C2%81u%C2%87%C2%88y%C2%86s%C2%83HC%C2%87%C2%86%C2%8AxC%C2%87u%C2%84C%C2%` &&
      `8E%C2%89%7Ds%C2%8Ew%C2%87DG%C2%86s%C2%8B%7Cs%C2%81u%C2%87%C2%88y%C2%86s%C2%8` &&
      `3HCDDDEC77ku%C2%86y%7C%C2%83%C2%89%C2%87y77sg%C2%88%C2%83w%7F77g%C2%88%C2%83` &&
      `w%7F77ni%5DsnWgDGfsk%5CsaUghYfscH77DDDE77ni%5DsnWgDGfsk%5CsaUghYfscH/flp.htm` &&
      `l?sap-ui-xx-viewCache=false&sap-ui-language=DE&sap-client=100#app-preview&/`.

    ls_links-statisticstext = 'Statistik-Konfiguration öffnen'.
    ls_links-statisticsurl = lv_prefix &&
      `C%C2%87u%C2%84C%C2%83%C2%84%C2%89C%C2%83xu%C2%88uHC%C2%87u%C2%84C%C2%8E%C2%89%` &&
      `7Ds%C2%8Ew%C2%87DGs%C2%87%C2%88u%C2%88%7D%C2%87%C2%88%7Dws%C2%83HC%C2%87%C2%86` &&
      `%C2%8AxC%C2%87u%C2%84C%C2%8E%C2%89%7Ds%C2%8Ew%C2%87DGs%C2%87%C2%88u%C2%88%7D%C` &&
      `2%87%C2%88%7Dws%C2%83HCDDDEC77nWsWgDGsghUh%5Dgh%5DW777777ni%5DsnWgDGsghUh%5Dgh` &&
      `%5DWscH77DDDE77ni%5DsnWgDGsghUh%5Dgh%5DWscH` &&
      lv_suffix.

    ls_links-portaltext = 'Kundenportal öffnen'.
    ls_links-portalurl =
      `https://7cb06a6b-1093-4d2c-8f9a-971908223a64.abap-web.eu10.hana.ondemand.com` &&
      `/sap/bc/http/sap/ZS03_PORTAL?sap-client=100`.

    ls_links-invoiceapptext = 'Rechnungsverwaltung öffnen'.
    ls_links-invoiceappurl = lv_prefix &&
      `C%C2%87u%C2%84C%C2%83%C2%84%C2%89C%C2%83xu%C2%88uHC%C2%87u%C2%84C%C2%8E%C2%89%7Ds%` &&
      `C2%8Ew%C2%87DG%7Ds%7D%C2%82%C2%8A%C2%83%7Dwys%C2%83HC%C2%87%C2%86%C2%8AxC%C2%87u%C` &&
      `2%84C%C2%8E%C2%89%7Ds%C2%8Ew%C2%87DG%7Ds%7D%C2%82%C2%8A%C2%83%7Dwys%C2%83HCDDDEC77` &&
      `%5D%C2%82%C2%8A%C2%83%7Dwy777777ni%5DsnWgDG%5Ds%5Dbjc%5DWYscH77DDDE77ni%5DsnWgDG%5` &&
      `Ds%5Dbjc%5DWYscH` &&
      lv_suffix.

    DO lines( it_original_data ) TIMES.
      APPEND ls_links TO lt_links.
    ENDDO.
    ct_calculated_data = CORRESPONDING #( lt_links ).
  ENDMETHOD.
ENDCLASS.

