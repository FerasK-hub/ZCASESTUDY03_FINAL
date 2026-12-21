@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Artikelbilder zum Upload'
define view entity ZCS03R_ART_UPLOAD
  as select from zcs03_art_img
  association to parent ZCS03R_ARTICLE as _Article
    on $projection.OwnerItemid = _Article.Itemid
{
  key image_uuid as ImageUuid,
      owner_itemid as OwnerItemid,
      file_name as FileName,
      @Semantics.mimeType: true
      mime_type as MimeType,
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        acceptableMimeTypes: [ 'image/jpeg', 'image/png' ],
        contentDispositionPreference: #INLINE
      }
      image_data as ImageData,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      _Article
}
