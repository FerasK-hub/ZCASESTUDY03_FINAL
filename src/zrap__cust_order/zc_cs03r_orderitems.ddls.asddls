@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Positionen einer Kundenbestellung'
}
@ObjectModel: {
  supportedCapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_CS03R_ORDERITEMS
  as projection on ZCS03R_ORDERITEMS
  association [1..1] to ZCS03R_ORDERITEMS as _BaseEntity on  $projection.Customerid = _BaseEntity.Customerid
                                                         and $projection.Orderid    = _BaseEntity.Orderid
                                                         and $projection.Orderitem  = _BaseEntity.Orderitem
{
          @EndUserText: {
            label: 'Kunde',
            quickInfo: 'Datenelement Kunde'
          }
  key     Customerid,
          @EndUserText: {
            label: 'Order',
            quickInfo: 'Order'
          }
  key     Orderid,
  key     Orderitem,
          @EndUserText: {
            label: 'Item Id',
            quickInfo: 'item id'
          }
          Itemid,
          @EndUserText: {
            label: 'DISCOUNT',
            quickInfo: 'Discount on Item'
          }
          Itemdescription,
          @EndUserText: {
            label: 'QUANTITY',
            quickInfo: 'ITEM QUANTITY'
          }
          @Semantics: {
            quantity.unitOfMeasure: 'Unit'
          }
          Quantity,
          @Semantics.unitOfMeasure: true
          Unit,
          @EndUserText: {
            label: 'PRICE OF ITEM',
            quickInfo: 'PRICE'
          }
          @Semantics: {
            amount.currencyCode: 'Currency'
          }
          Price,
          @EndUserText: {
            label: 'total item',
            quickInfo: 'TOTAL ITEM'
          }
          @Semantics: {
            amount.currencyCode: 'Currency'
          }
          ItemTotal,
          @EndUserText: {
            label: 'CURRENCY',
            quickInfo: 'CURRENCY'
          }
          Currency,
          @EndUserText: {
            label: 'Information',
            quickInfo: 'information'
          }
          Info,
          @EndUserText: {
            label: 'Angelegt von',
            quickInfo: 'Angelegt von Benutzer'
          }
          @Semantics: {
            user.createdBy: true
          }
          CreatedBy,
          @EndUserText: {
            label: 'Angelegt am',
            quickInfo: 'Anlegedatum/-uhrzeit'
          }
          @Semantics: {
            systemDateTime.createdAt: true
          }
          CreatedAt,
          @EndUserText: {
            label: 'Geändert von (lokal)',
            quickInfo: 'Letzte Änderung der lokalen Instanz durch Benutzer'
          }
          @Semantics: {
            user.localInstanceLastChangedBy: true
          }
          LocalLastChangedBy,
          @EndUserText: {
            label: 'Geändert am (lokal)',
            quickInfo: 'Datum und Uhrzeit der letzten Änderung der lokalen Instanz'
          }
          @Semantics: {
            systemDateTime.localInstanceLastChangedAt: true
          }
          LocalLastChangedAt,
          @EndUserText: {
            label: 'Geändert am',
            quickInfo: 'Datum und Uhrzeit der letzten Änderung'
          }
          @Semantics: {
            systemDateTime.lastChangedAt: true
          }
          LastChangedAt,

          @EndUserText.label: 'Produktbild'
          @Semantics.imageUrl: true
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ARTICLE_IMAGE'
  virtual ImageUrl            : abap.char(255),

          @EndUserText.label: 'Werkslager'
          @Consumption.valueHelpDefinition: [ {
            entity: { name: 'ZCS03VH_WAREHOUSE', element: 'FactoryWarehouse' },
            additionalBinding: [ {
              localElement: 'Itemid', element: 'Itemid', usage: #FILTER
            } ]
          } ]
          FactoryWarehouse,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_WH_PREVIEW_LINK'
  virtual WarehouseLinkText   : abap.char(30),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_WH_PREVIEW_LINK'
  virtual WarehousePreviewUrl : abap.char(1024),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ARTICLE_LINK'
  virtual ArticleAdminText    : abap.char(30),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ARTICLE_LINK'
  virtual ArticleAdminUrl     : abap.char(1024),

          _Customer : redirected to ZC_CS03R_CUSTOMERS,
          _Order    : redirected to parent ZC_CS03R_CUSTORDERS,
          _BaseEntity
}
