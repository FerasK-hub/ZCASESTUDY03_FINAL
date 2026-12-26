@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Meine Bestellungen'
}
@ObjectModel: {
  supportedCapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_CS03R_PRT_ORDER
  as projection on ZCS03R_PRT_ORDER
  association [1..1] to ZCS03R_PRT_ORDER as _BaseEntity on $projection.Customerid = _BaseEntity.Customerid and $projection.Orderid = _BaseEntity.Orderid
{
  @EndUserText: {
    label: 'Kundennummer', 
    quickInfo: 'Datenelement Kunde'
  }
  key Customerid,
  @EndUserText: {
    label: 'Bestellnummer', 
    quickInfo: 'Order'
  }
  key Orderid,
  @EndUserText: {
    label: 'Bestelldatum', 
    quickInfo: 'order date'
  }
  OrderDate,
  @EndUserText: {
    label: 'Bestellbetrag', 
    quickInfo: 'Order total'
  }
  @Semantics: {
    amount.currencyCode: 'Currency'
  }
  OrderTotal,
  @EndUserText: {
    label: 'Währung', 
    quickInfo: 'CURRENCY'
  }
  Currency,
  @EndUserText: {
    label: 'Bestellstatus', 
    quickInfo: 'order status'
  }
  Status,
  @EndUserText: {
    label: 'Postal Code', 
    quickInfo: 'Flight Reference Scenario: Postal Code'
  }
  Postcode,
  
  StatusText,
  
  _Customer : redirected to parent ZC_CS03R_PRT_CUSTOMER,
  _Items : redirected to composition child ZC_CS03R_PRT_ITEM,
  _BaseEntity
}
