@EndUserText.label: 'Gespeicherte Musterrechnungen Team 03'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
define view entity ZCS03I_INVOICE
  as select from zcs03_invoice as Invoice
    inner join zcs03_customers as Customer
      on Invoice.customerid = Customer.customerid
{
  key Invoice.customerid     as Customerid,
  key Invoice.orderid        as Orderid,
      Invoice.invoice_no     as InvoiceNo,
      Invoice.invoice_date   as InvoiceDate,
      Customer.postcode      as Postcode,
      Invoice.currency       as Currency,

      @Semantics.amount.currencyCode: 'Currency'
      Invoice.net_amount     as NetAmount,
      @Semantics.amount.currencyCode: 'Currency'
      Invoice.vat_amount     as VatAmount,
      @Semantics.amount.currencyCode: 'Currency'
      Invoice.gross_amount   as GrossAmount,

      Invoice.created_by     as CreatedBy,
      Invoice.created_at     as CreatedAt,
      Invoice.file_name      as FileName,
      @Semantics.mimeType: true
      Invoice.mime_type      as MimeType,
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        contentDispositionPreference: #INLINE
      }
      Invoice.pdf_data       as PdfData
}
where Invoice.invoice_no <> '0000000000'
