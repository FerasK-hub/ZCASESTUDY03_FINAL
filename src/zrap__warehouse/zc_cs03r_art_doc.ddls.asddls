@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Artikeldokumente'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
define view entity ZC_CS03R_ART_DOC
  as projection on ZCS03R_ART_DOC
{
  key DocumentUuid,
      Itemid,
      @Consumption.valueHelpDefinition: [{
      entity: {
      name: 'ZCS03VH_ART_DOCTYP',
      element: 'DocumentType'
      },
      useForValidation: true
      }]
      DocumentType,
      Description,
      FileName,
      MimeType,
      DocumentData,
      CreatedBy,
      CreatedAt,
      LocalLastChangedAt,
      /* Associations */
      _Article : redirected to parent ZC_CS03R_ARTICLE
}
