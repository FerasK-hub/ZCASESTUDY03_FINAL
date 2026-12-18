@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Artikelbestände eines Werkslagers'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.supportedCapabilities: [#UI_PROVIDER_PROJECTION_SOURCE]
define view entity ZCS03R_WH_STOCK
  as select from zexam03_acmat as Stock
 
  association to parent ZCS03R_WH_MASTER as _Warehouse
    on $projection.FactoryWarehouse = _Warehouse.FactoryWarehouse
 
  association [0..1] to ZCS03VH_ARTICLE as _Article
    on $projection.Matid = _Article.Itemid

{
      @EndUserText.label: 'Artikelnummer'
  key Stock.matid                 as Matid,

      @EndUserText.label: 'Werkslager'
  key Stock.factory_warehouse     as FactoryWarehouse,

      @EndUserText.label: 'Lagerbestand'
      @Semantics.quantity.unitOfMeasure: 'UnitMeas'
      Stock.quant_warehouse       as QuantWarehouse,
      @EndUserText.label: 'Mengeneinheit'
      Stock.unit_meas             as UnitMeas,

      @Semantics.user.createdBy: true
      Stock.created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      Stock.created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      Stock.local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Stock.local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      Stock.last_changed_at       as LastChangedAt,

      _Warehouse,
      _Article
}
