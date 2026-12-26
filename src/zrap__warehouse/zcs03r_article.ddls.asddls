@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Artikelstamm Team 03'
define root view entity ZCS03R_ARTICLE
  as select from zcs03_article

  composition [0..*] of ZCS03R_ART_UPLOAD as _Images

  composition [0..*] of ZCS03R_ART_PRICE  as _PriceScales

  composition [0..*] of ZCS03R_ART_DOC    as _Documents

{
  key itemid                as Itemid,
      itemdescription       as Itemdescription,
      image_uuid            as ImageUuid,
      @Semantics.imageUrl: true
      image_url             as ImageUrl,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      _Images,
      _PriceScales,
      _Documents
}
