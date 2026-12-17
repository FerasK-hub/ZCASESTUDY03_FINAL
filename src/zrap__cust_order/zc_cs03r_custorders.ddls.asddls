@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'Kundenbestellungen'
}
@Objectmodel: {
  Supportedcapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_CS03R_CUSTORDERS
  as projection on ZCS03R_CUSTORDERS
  association [1..1] to ZCS03R_CUSTORDERS as _BaseEntity on $projection.CUSTOMERID = _BaseEntity.CUSTOMERID and $projection.ORDERID = _BaseEntity.ORDERID
{
  @Endusertext: {
    Label: 'Kunde', 
    Quickinfo: 'Datenelement Kunde'
  }
  key Customerid,
  @Endusertext: {
    Label: 'Order', 
    Quickinfo: 'Order'
  }
  key Orderid,
  @Endusertext: {
    Label: 'order date', 
    Quickinfo: 'order date'
  }
  OrderDate,
  @Endusertext: {
    Label: 'total order', 
    Quickinfo: 'Order total'
  }
  @Semantics: {
    Amount.Currencycode: 'Currency'
  }
  OrderTotal,
  @Endusertext: {
    Label: 'DISCOUNT', 
    Quickinfo: 'Discount'
  }
  Discount,
  @Endusertext: {
    Label: 'Information', 
    Quickinfo: 'information'
  }
  Info,
  @Endusertext: {
    Label: 'order status', 
    Quickinfo: 'order status'
  }
  Status,
  @Endusertext: {
    Label: 'CURRENCY', 
    Quickinfo: 'CURRENCY'
  }
  Currency,
  @Endusertext: {
    Label: 'Angelegt von', 
    Quickinfo: 'Angelegt von Benutzer'
  }
  @Semantics: {
    User.Createdby: true
  }
  CreatedBy,
  @Endusertext: {
    Label: 'Angelegt am', 
    Quickinfo: 'Anlegedatum/-uhrzeit'
  }
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  CreatedAt,
  @Endusertext: {
    Label: 'Geändert von (lokal)', 
    Quickinfo: 'Letzte Änderung der lokalen Instanz durch Benutzer'
  }
  @Semantics: {
    User.Localinstancelastchangedby: true
  }
  LocalLastChangedBy,
  @Endusertext: {
    Label: 'Geändert am (lokal)', 
    Quickinfo: 'Datum und Uhrzeit der letzten Änderung der lokalen Instanz'
  }
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  LocalLastChangedAt,
  @Endusertext: {
    Label: 'Geändert am', 
    Quickinfo: 'Datum und Uhrzeit der letzten Änderung'
  }
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  LastChangedAt,
  _Customer : redirected to parent ZC_CS03R_CUSTOMERS,
  _Items : redirected to composition child ZC_CS03R_ORDERITEMS,
  _BaseEntity
}
