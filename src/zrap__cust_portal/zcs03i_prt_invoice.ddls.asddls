@EndUserText.label: 'Meine Rechnungen Team 03'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZCS03I_PRT_INVOICE
  as select from ZCS03I_INVOICE as Invoice
    inner join ZCS03R_PRT_CUSTOMER as PortalCustomer
      on Invoice.Customerid = PortalCustomer.Customerid
{
  key Invoice.Customerid,
  key Invoice.Orderid,
      Invoice.InvoiceNo,
      Invoice.InvoiceDate,
      Invoice.DueDate,
      Invoice.Currency,

      @Semantics.amount.currencyCode: 'Currency'
      Invoice.GrossAmount,

      Invoice.PaymentStatus,
      Invoice.PaymentStatusCriticality,
      Invoice.FileName,

      @Semantics.mimeType: true
      Invoice.MimeType,

      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        contentDispositionPreference: #INLINE
      }
      Invoice.PdfData
}
