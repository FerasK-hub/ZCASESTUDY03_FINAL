@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Artikelbestände eines Werkslagers'
}
@ObjectModel: {
  supportedCapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
@Search.searchable: true
define view entity ZC_CS03R_WH_STOCK
  as projection on ZCS03R_WH_STOCK
  association [1..1] to ZCS03R_WH_STOCK as _BaseEntity on  $projection.Matid            = _BaseEntity.Matid
                                                       and $projection.FactoryWarehouse = _BaseEntity.FactoryWarehouse
{
          @Search.defaultSearchElement: true
  key     Matid,
  key     FactoryWarehouse,
          @EndUserText.label: 'Artikelbezeichnung'
          @Semantics.text: true
          _Article.Itemdescription as Itemdescription,
          @EndUserText.label: 'Produktbild'
          @Semantics.imageUrl: true
          _Article.ImageUrl        as ImageUrl,
          @Semantics.quantity.unitOfMeasure: 'UnitMeas'
          QuantWarehouse,
          UnitMeas,
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_WH_DISPLAY'
  virtual StockCriticality : abap.int1,
          CreatedBy,
          CreatedAt,
          LocalLastChangedBy,
          LocalLastChangedAt,
          LastChangedAt,
          _Article,
          _Warehouse : redirected to parent ZC_CS03R_WH_MASTER,
          _BaseEntity
}
