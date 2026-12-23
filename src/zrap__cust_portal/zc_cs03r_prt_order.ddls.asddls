@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'Meine Bestellungen'
}
@Objectmodel: {
  Supportedcapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_CS03R_PRT_ORDER
  as projection on ZCS03R_PRT_ORDER
  association [1..1] to ZCS03R_PRT_ORDER as _BaseEntity on $projection.CUSTOMERID = _BaseEntity.CUSTOMERID and $projection.ORDERID = _BaseEntity.ORDERID
{
  @Endusertext: {
    Label: 'Kundennummer', 
    Quickinfo: 'Datenelement Kunde'
  }
  key Customerid,
  @Endusertext: {
    Label: 'Bestellnummer', 
    Quickinfo: 'Order'
  }
  key Orderid,
  @Endusertext: {
    Label: 'Bestelldatum', 
    Quickinfo: 'order date'
  }
  OrderDate,
  @Endusertext: {
    Label: 'Bestellbetrag', 
    Quickinfo: 'Order total'
  }
  @Semantics: {
    Amount.Currencycode: 'Currency'
  }
  OrderTotal,
  @Endusertext: {
    Label: 'Währung', 
    Quickinfo: 'CURRENCY'
  }
  Currency,
  @Endusertext: {
    Label: 'Bestellstatus', 
    Quickinfo: 'order status'
  }
  Status,
  @Endusertext: {
    Label: 'Postal Code', 
    Quickinfo: 'Flight Reference Scenario: Postal Code'
  }
  Postcode,
  _Customer : redirected to parent ZC_CS03R_PRT_CUSTOMER,
  _Items : redirected to composition child ZC_CS03R_PRT_ITEM,
  _BaseEntity
}
