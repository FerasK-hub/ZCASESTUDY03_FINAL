@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Werkslager zum Artikel'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZCS03VH_WAREHOUSE
  as select from zexam03_acmat as Stock
    inner join zcs03_article as Article on Article.itemid = Stock.matid
{
      @EndUserText.label: 'Werkslager'
      @UI.lineItem: [ { position: 10 } ]
  key Stock.factory_warehouse as FactoryWarehouse,

      @EndUserText.label: 'Artikelnummer'
      @UI.lineItem: [ { position: 20 } ]
  key Article.itemid          as Itemid,

      @EndUserText.label: 'Lagerbestand'
      @Semantics.quantity.unitOfMeasure: 'UnitMeas'
      @UI.lineItem: [ { position: 30 } ]
      Stock.quant_warehouse   as QuantWarehouse,

      @EndUserText.label: 'Einheit'
      Stock.unit_meas         as UnitMeas
}
