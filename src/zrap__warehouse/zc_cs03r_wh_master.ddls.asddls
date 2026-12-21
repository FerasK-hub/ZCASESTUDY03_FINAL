@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Werkslager mit Artikelbeständen'
}
@ObjectModel: {
  supportedCapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS03R_WH_MASTER
  provider contract transactional_query
  as projection on ZCS03R_WH_MASTER
  association [1..1] to ZCS03R_WH_MASTER as _BaseEntity on $projection.FactoryWarehouse = _BaseEntity.FactoryWarehouse
{
  key     FactoryWarehouse,
          City,
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_WH_DISPLAY'
  virtual ArticleCount     : abap.int4,
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_WH_DISPLAY'
  virtual TotalPieces      : abap.int8,
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_WH_DISPLAY'
  virtual LowCount         : abap.int4,
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_WH_DISPLAY'
  virtual EmptyCount       : abap.int4,
          CreatedBy,
          CreatedAt,
          LocalLastChangedBy,
          LocalLastChangedAt,
          LastChangedAt,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ARTICLE_LINK'
  virtual ArticleAdminText : abap.char(30),
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_ARTICLE_LINK'
  virtual ArticleAdminUrl  : abap.char(1024),


          _Stock : redirected to composition child ZC_CS03R_WH_STOCK,
          _BaseEntity
}
