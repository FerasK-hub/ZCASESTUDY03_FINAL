@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Gespeicherte Musterrechnungen Team 03'
}
@ObjectModel: {
  supportedCapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@UI: {
  headerInfo.title.type: #STANDARD, 
  headerInfo.title.value: 'InvoiceNo', 
  headerInfo.typeName: 'Musterrechnung', 
  headerInfo.typeNamePlural: 'Musterrechnungen'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS03I_INVOICE
  provider contract transactional_query
  as projection on ZCS03I_INVOICE
  association [1..1] to ZCS03I_INVOICE as _BaseEntity on $projection.Customerid = _BaseEntity.Customerid and $projection.Orderid = _BaseEntity.Orderid
{
  key Customerid,
  key Orderid,
  InvoiceNo,
  InvoiceDate,
  @EndUserText: {
    label: 'Fällig am'
  }
  DueDate,
  @EndUserText: {
    label: 'Zahlung erfasst am'
  }
  PaidAt,
  @EndUserText: {
    label: 'Zahlung erfasst von', 
    quickInfo: 'Angelegt von Benutzer'
  }
  PaidBy,
  @EndUserText: {
    label: 'Zahlungsstatus'
  }
  PaymentStatus,
  @EndUserText: {
    label: 'Postal Code', 
    quickInfo: 'Flight Reference Scenario: Postal Code'
  }
  
  PaymentStatusCriticality,
  
  Postcode,
  Currency,
  @Semantics: {
    amount.currencyCode: 'Currency'
  }
  NetAmount,
  @Semantics: {
    amount.currencyCode: 'Currency'
  }
  VatAmount,
  @Semantics: {
    amount.currencyCode: 'Currency'
  }
  GrossAmount,
  @EndUserText: {
    label: 'Angelegt von', 
    quickInfo: 'Angelegt von Benutzer'
  }
  CreatedBy,
  @EndUserText: {
    label: 'Angelegt am', 
    quickInfo: 'Anlegedatum/-uhrzeit'
  }
  CreatedAt,
  FileName,
  @Semantics: {
    mimeType: true
  }
  MimeType,
  @Semantics: {
    largeObject.contentDispositionPreference: #INLINE, 
    largeObject.fileName: 'FileName', 
    largeObject.mimeType: 'MimeType'
  }
  PdfData,
  _BaseEntity
}
