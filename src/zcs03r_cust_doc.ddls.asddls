@EndUserText.label: 'Kundendokumente Team 03'
@AccessControl.authorizationCheck: #CHECK
define view entity ZCS03R_CUST_DOC
  as select from zcs03_cust_doc
  association to parent ZCS03R_CUSTOMERS as _Customer
    on $projection.Customerid = _Customer.Customerid
{
  key document_uuid as DocumentUuid,
      customerid as Customerid,
      document_type as DocumentType,
      description as Description,
      file_name as FileName,

      @Semantics.mimeType: true
      mime_type as MimeType,

      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        acceptableMimeTypes: [ 'application/pdf' ],
        contentDispositionPreference: #INLINE
      }
      document_data as DocumentData,

      @Semantics.user.createdBy: true
      created_by as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at as CreatedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      _Customer
}
