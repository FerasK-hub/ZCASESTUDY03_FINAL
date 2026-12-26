@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Artikelverwaltung Team 03'
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZC_CS03R_ARTICLE
  provider contract transactional_query
  as projection on ZCS03R_ARTICLE
{
          @Search.defaultSearchElement: true
  key     Itemid,
          @Search.defaultSearchElement: true
          Itemdescription,
          ImageUuid,
          @Semantics.imageUrl: true
          ImageUrl,
          LocalLastChangedAt,
          LastChangedAt,
          @Semantics.quantity.unitOfMeasure: 'StockUnit'
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ART_STOCK'
  virtual TotalStock         : abap.quan(15,0),

          @Semantics.unitOfMeasure: true
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ART_STOCK'
  virtual StockUnit          : abap.unit(3),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ART_STOCK'
  virtual StockCriticality   : abap.int1,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ART_STOCK'
  virtual StockWarehouses    : abap.char(150),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ART_STOCK'
  virtual StockByWarehouse   : abap.char(255),

          @Semantics.quantity.unitOfMeasure: 'StockUnit'
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ART_STOCK'
  virtual BremenStock        : abap.quan(15,0),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ART_STOCK'
  virtual BremenCriticality  : abap.int1,

          @Semantics.quantity.unitOfMeasure: 'StockUnit'
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ART_STOCK'
  virtual HamburgStock       : abap.quan(15,0),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ART_STOCK'
  virtual HamburgCriticality : abap.int1,


          _Images      : redirected to composition child ZC_CS03R_ART_UPLOAD,
          _PriceScales : redirected to composition child ZC_CS03R_ART_PRICE,
          _Documents   : redirected to composition child ZC_CS03R_ART_DOC
}
