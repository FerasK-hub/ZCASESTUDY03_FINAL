@EndUserText.label: 'Artikelbilder Team 03'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity ZCS03I_ART_IMG
  as select from zcs03_art_img
{
  key image_uuid as ImageUuid,
      file_name  as FileName,

      @Semantics.mimeType: true
      mime_type  as MimeType,

      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        contentDispositionPreference: #INLINE
      }
      image_data as ImageData
}
