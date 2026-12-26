@EndUserText.label: 'Gespeicherte Musterrechnungen Team 03'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.supportedCapabilities: [#UI_PROVIDER_PROJECTION_SOURCE]
define root view entity ZCS03I_INVOICE
  as select from zcs03_invoice   as Invoice
    inner join   zcs03_customers as Customer on Invoice.customerid = Customer.customerid
{
  key Invoice.customerid   as Customerid,
  key Invoice.orderid      as Orderid,
      Invoice.invoice_no   as InvoiceNo,
      Invoice.invoice_date as InvoiceDate,

      @EndUserText.label: 'Fällig am'
      Invoice.due_date     as DueDate,

      @EndUserText.label: 'Zahlung erfasst am'
      Invoice.paid_at      as PaidAt,

      @EndUserText.label: 'Zahlung erfasst von'
      Invoice.paid_by      as PaidBy,

      @EndUserText.label: 'Zahlungsstatus'
      case
        when Invoice.paid_at is not null and Invoice.paid_at is not initial
          then 'Bezahlt'
        when Invoice.due_date is null or Invoice.due_date is initial
          then 'Offen'
        when Invoice.due_date = $session.system_date
          then 'Heute fällig'
        when Invoice.due_date < $session.system_date
          then 'Überfällig'
        else 'Offen'
      end                  as PaymentStatus,

      case $projection.PaymentStatus
      when 'Bezahlt'      then 3
      when 'Überfällig'   then 1
      when 'Heute fällig' then 2
      else 0
      end                  as PaymentStatusCriticality,

      Customer.postcode    as Postcode,
      Invoice.currency     as Currency,

      @Semantics.amount.currencyCode: 'Currency'
      Invoice.net_amount   as NetAmount,
      @Semantics.amount.currencyCode: 'Currency'
      Invoice.vat_amount   as VatAmount,
      @Semantics.amount.currencyCode: 'Currency'
      Invoice.gross_amount as GrossAmount,

      Invoice.created_by   as CreatedBy,
      Invoice.created_at   as CreatedAt,
      Invoice.file_name    as FileName,
      @Semantics.mimeType: true
      Invoice.mime_type    as MimeType,
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        contentDispositionPreference: #INLINE
      }
      Invoice.pdf_data     as PdfData
}
where
  Invoice.invoice_no <> '0000000000'
