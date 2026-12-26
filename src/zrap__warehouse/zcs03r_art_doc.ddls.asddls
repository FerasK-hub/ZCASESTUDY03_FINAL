@EndUserText.label: 'Artikeldokumente Team 03'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity ZCS03R_ART_DOC
  as select from zcs03_art_doc
 
  association to parent ZCS03R_ARTICLE as _Article
    on $projection.Itemid = _Article.Itemid
    
{
  key document_uuid as DocumentUuid,
      itemid        as Itemid,
      document_type as DocumentType,
      description   as Description,
      file_name     as FileName,

      @Semantics.mimeType: true
      mime_type as MimeType,

      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        acceptableMimeTypes: [ 'application/pdf' ],
        contentDispositionPreference: #ATTACHMENT
      }
      document_data as DocumentData,

      @Semantics.user.createdBy: true
      created_by as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      created_at as CreatedAt,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      _Article
}
