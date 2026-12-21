@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Artikelverwaltung Team 03'
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZC_CS03R_ARTICLE
  provider contract transactional_query
  as projection on ZCS03R_ARTICLE
{
      @Search.defaultSearchElement: true
  key Itemid,
      @Search.defaultSearchElement: true
      Itemdescription,
      ImageUuid,
      @Semantics.imageUrl: true
      ImageUrl,
      LocalLastChangedAt,
      LastChangedAt,
      _Images : redirected to composition child ZC_CS03R_ART_UPLOAD
}
