@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'Meine Bestellpositionen'
}
@Objectmodel: {
  Supportedcapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_CS03R_PRT_ITEM
  as projection on ZCS03R_PRT_ITEM
  association [1..1] to ZCS03R_PRT_ITEM as _BaseEntity on $projection.CUSTOMERID = _BaseEntity.CUSTOMERID and $projection.ORDERID = _BaseEntity.ORDERID and $projection.ORDERITEM = _BaseEntity.ORDERITEM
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
    Label: 'Positionsnummer'
  }
  key Orderitem,
  @Endusertext: {
    Label: 'Artikelnummer', 
    Quickinfo: 'item id'
  }
  Itemid,
  @Endusertext: {
    Label: 'Artikelbezeichnung', 
    Quickinfo: 'Discount on Item'
  }
  Itemdescription,
  @Endusertext: {
    Label: 'Menge', 
    Quickinfo: 'ITEM QUANTITY'
  }
  @Semantics: {
    Quantity.Unitofmeasure: 'Unit'
  }
  Quantity,
  @Endusertext: {
    Label: 'Mengeneinheit'
  }
  Unit,
  @Endusertext: {
    Label: 'Einzelpreis', 
    Quickinfo: 'PRICE'
  }
  @Semantics: {
    Amount.Currencycode: 'Currency'
  }
  Price,
  @Endusertext: {
    Label: 'Positionsbetrag', 
    Quickinfo: 'TOTAL ITEM'
  }
  @Semantics: {
    Amount.Currencycode: 'Currency'
  }
  ItemTotal,
  @Endusertext: {
    Label: 'Währung', 
    Quickinfo: 'CURRENCY'
  }
  Currency,
  @Endusertext: {
    Label: 'Postal Code', 
    Quickinfo: 'Flight Reference Scenario: Postal Code'
  }
  Postcode,
  _Order : redirected to parent ZC_CS03R_PRT_ORDER,
  _BaseEntity
}
