@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Zusaetzliche Kundenkontakte'
}
@ObjectModel: {
  supportedCapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_CS03R_CONTACTS
  as projection on ZCS03R_CONTACTS
  association [1..1] to ZCS03R_CONTACTS as _BaseEntity on  $projection.Customerid = _BaseEntity.Customerid
                                                       and $projection.Contactid  = _BaseEntity.Contactid
{
      @EndUserText: {
        label: 'Kunde',
        quickInfo: 'Datenelement Kunde'
      }
  key Customerid,
  key Contactid,
      @EndUserText.label: 'Kontaktart'
      @Consumption.valueHelpDefinition: [{
        entity: { name: 'ZCS03VH_CONTACTTYPE', element: 'ContactType' },
        useForValidation: true
      }]
      @ObjectModel.text.element: [ 'ContactTypeText' ]
      @UI.textArrangement: #TEXT_ONLY
      ContactType,

      @Semantics.text: true
      _ContactTypeVH.ContactTypeText as ContactTypeText,
      ContactValue,
      _Customer : redirected to parent ZC_CS03R_CUSTOMERS,
      _BaseEntity,
      _ContactTypeVH
}
