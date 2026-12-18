CLASS lhc_Stock DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS ValidateQuantity FOR VALIDATE ON SAVE
       keys FOR Stock~ValidateQuantity.

ENDCLASS.

CLASS lhc_Stock IMPLEMENTATION.

METHOD ValidateQuantity.
    READ ENTITIES OF ZCS03R_WH_MASTER IN LOCAL MODE
      ENTITY Stock
        FIELDS ( FactoryWarehouse QuantWarehouse )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_stock).

    LOOP AT lt_stock INTO DATA(ls_stock).
      APPEND VALUE #( %tky = ls_stock-%tky
                      %state_area = 'QUANTITY' ) TO reported-Stock.

      CHECK ls_stock-QuantWarehouse < 0.
      APPEND VALUE #( %tky = ls_stock-%tky ) TO failed-Stock.
      APPEND VALUE #(
        %tky = ls_stock-%tky
        %state_area = 'QUANTITY'
        %path-Warehouse-FactoryWarehouse = ls_stock-FactoryWarehouse
        %path-Warehouse-%is_draft = ls_stock-%is_draft
        %element-QuantWarehouse = if_abap_behv=>mk-on
        %msg = new_message(
          id = 'ZCS03_WAREHOUSE'
          number = '001'
          severity = if_abap_behv_message=>severity-error )
      ) TO reported-Stock.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
