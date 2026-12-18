@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Werkslager mit Artikelbeständen'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.supportedCapabilities: [#UI_PROVIDER_PROJECTION_SOURCE]
define root view entity ZCS03R_WH_MASTER
  as select from zcs03_warehouse as Warehouse
  
  composition [0..*] of ZCS03R_WH_STOCK as _Stock
{
      @EndUserText.label: 'Werkslager'
  key Warehouse.factory_warehouse     as FactoryWarehouse,

      @EndUserText.label: 'Standort'
      Warehouse.city                  as City,

      @Semantics.user.createdBy: true
      Warehouse.created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      Warehouse.created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      Warehouse.local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Warehouse.local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      Warehouse.last_changed_at       as LastChangedAt,

      _Stock
}
