@EndUserText.label: 'Kundendokumente'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity ZC_CS03R_CUST_DOC
  as projection on ZCS03R_CUST_DOC
{
  key DocumentUuid,
      Customerid,
      DocumentType,
      Description,
      FileName,
      MimeType,
      DocumentData,
      CreatedBy,
      CreatedAt,
      LocalLastChangedAt,
      _Customer : redirected to parent ZC_CS03R_CUSTOMERS
}
