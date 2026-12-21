@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Artikelbilder'
@Metadata.allowExtensions: true
define view entity ZC_CS03R_ART_UPLOAD

  as projection on ZCS03R_ART_UPLOAD
{
  key ImageUuid,
      OwnerItemid,
      FileName,
      MimeType,
      ImageData,
      LocalLastChangedAt,
      _Article : redirected to parent ZC_CS03R_ARTICLE
}
