CLASS zcl_cs03_wh_master_setup DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_wh_master_setup IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_warehouses TYPE STANDARD TABLE OF zcs03_warehouse WITH EMPTY KEY.
    DATA lv_now TYPE timestampl.
    GET TIME STAMP FIELD lv_now.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    lt_warehouses = VALUE #(
      created_by            = lv_user
      created_at            = lv_now
      local_last_changed_by = lv_user
      local_last_changed_at = lv_now
      last_changed_at       = lv_now
      ( factory_warehouse = 'HB01' city = 'Bremen' )
      ( factory_warehouse = 'HH01' city = 'Hamburg' )
    ).

    TRY.
        INSERT zcs03_warehouse FROM TABLE @lt_warehouses
          ACCEPTING DUPLICATE KEYS.
        DATA(lv_inserted) = sy-dbcnt.

        SELECT FROM zcs03_warehouse AS wh
          LEFT OUTER JOIN zexam03_acmat AS stock
            ON stock~factory_warehouse = wh~factory_warehouse
          FIELDS wh~factory_warehouse, wh~city,
                 COUNT( DISTINCT stock~matid ) AS artikelanzahl
          WHERE wh~factory_warehouse IN ( 'HB01', 'HH01' )
          GROUP BY wh~factory_warehouse, wh~city
          ORDER BY wh~factory_warehouse
          INTO TABLE @DATA(lt_overview).
        COMMIT WORK.
      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
        ROLLBACK WORK.
        out->write( lx_sql->get_text( ) ).
        RETURN.
    ENDTRY.

    out->write( |Neu angelegte Lager: { lv_inserted }| ).
    out->write( lt_overview ).
  ENDMETHOD.
ENDCLASS.

