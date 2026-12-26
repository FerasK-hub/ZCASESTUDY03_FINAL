@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'Gespeicherte Musterrechnungen Team 03'
}
@Objectmodel: {
  Supportedcapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@Ui: {
  Headerinfo.Title.Type: #STANDARD, 
  Headerinfo.Title.Value: 'InvoiceNo', 
  Headerinfo.Typename: 'Musterrechnung', 
  Headerinfo.Typenameplural: 'Musterrechnungen'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS03I_INVOICE
  provider contract TRANSACTIONAL_QUERY
  as projection on ZCS03I_INVOICE
  association [1..1] to ZCS03I_INVOICE as _BaseEntity on $projection.CUSTOMERID = _BaseEntity.CUSTOMERID and $projection.ORDERID = _BaseEntity.ORDERID
{
  key Customerid,
  key Orderid,
  InvoiceNo,
  InvoiceDate,
  @Endusertext: {
    Label: 'Fällig am'
  }
  DueDate,
  @Endusertext: {
    Label: 'Zahlung erfasst am'
  }
  PaidAt,
  @Endusertext: {
    Label: 'Zahlung erfasst von', 
    Quickinfo: 'Angelegt von Benutzer'
  }
  PaidBy,
  @Endusertext: {
    Label: 'Zahlungsstatus'
  }
  PaymentStatus,
  @Endusertext: {
    Label: 'Postal Code', 
    Quickinfo: 'Flight Reference Scenario: Postal Code'
  }
  Postcode,
  Currency,
  @Semantics: {
    Amount.Currencycode: 'Currency'
  }
  NetAmount,
  @Semantics: {
    Amount.Currencycode: 'Currency'
  }
  VatAmount,
  @Semantics: {
    Amount.Currencycode: 'Currency'
  }
  GrossAmount,
  @Endusertext: {
    Label: 'Angelegt von', 
    Quickinfo: 'Angelegt von Benutzer'
  }
  CreatedBy,
  @Endusertext: {
    Label: 'Angelegt am', 
    Quickinfo: 'Anlegedatum/-uhrzeit'
  }
  CreatedAt,
  FileName,
  @Semantics: {
    Mimetype: true
  }
  MimeType,
  @Semantics: {
    Largeobject.Contentdispositionpreference: #INLINE, 
    Largeobject.Filename: 'FileName', 
    Largeobject.Mimetype: 'MimeType'
  }
  PdfData,
  _BaseEntity
}
