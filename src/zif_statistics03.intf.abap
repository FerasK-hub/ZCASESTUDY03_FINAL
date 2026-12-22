INTERFACE zif_statistics03 PUBLIC.

  METHODS averageSales
    IMPORTING
      iv_customerid TYPE zcs03_customers-customerid
      iv_year       TYPE i
      iv_currency   TYPE zcs03_custorders-currency
      iv_key_date   TYPE d OPTIONAL
    RETURNING VALUE(rv_average) TYPE decfloat34
    RAISING zcx_cs03_statistics.

  METHODS maxSales
    IMPORTING
      iv_customerid TYPE zcs03_customers-customerid
      iv_currency   TYPE zcs03_custorders-currency
      iv_key_date   TYPE d OPTIONAL
    RETURNING VALUE(rv_maximum) TYPE decfloat34
    RAISING zcx_cs03_statistics.

  METHODS daySales
    IMPORTING
      iv_year     TYPE i
      iv_currency TYPE zcs03_custorders-currency
      iv_key_date TYPE d OPTIONAL
    RETURNING VALUE(rv_daily_average) TYPE decfloat34
    RAISING zcx_cs03_statistics.

ENDINTERFACE.
